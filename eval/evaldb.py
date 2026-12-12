"""
SQLite backend for HKF evaluation pipeline.

Thread-safe, supports concurrent writes via WAL mode.
Each design is keyed by (csv_source, task_id).
Already-completed designs are automatically skipped on re-runs.

Usage:
    db = EvalDB("eval.db")
    db.upsert_result("model_verilog.csv", "VE_gatesv", {...})
    results = db.get_results("model_verilog.csv")
    pending = db.get_pending("model_verilog.csv", all_task_ids)
"""

import json
import os
import sqlite3
import threading
from contextlib import contextmanager

_SCHEMA = """
CREATE TABLE IF NOT EXISTS results (
    csv_source TEXT NOT NULL,
    task_id TEXT NOT NULL,
    row_index INTEGER,
    category TEXT,
    is_sequential BOOLEAN,
    top_module TEXT,

    -- Conversion
    convert_ok BOOLEAN,
    convert_sec REAL DEFAULT 0,
    convert_error TEXT,

    -- Simulation
    sim_pass BOOLEAN,
    sim_detail TEXT,
    sim_sec REAL DEFAULT 0,

    -- FPGA
    fpga_pass BOOLEAN,
    fpga_sec REAL DEFAULT 0,
    fpga_error TEXT,
    last_ok_step TEXT,

    -- Timing
    total_sec REAL DEFAULT 0,

    -- NextPNR metrics (stored as JSON for flexibility)
    nextpnr_metrics TEXT,

    -- Repair tracking
    sim_repair_rounds INTEGER DEFAULT 0,
    fpga_repair_rounds INTEGER DEFAULT 0,

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (csv_source, task_id)
);

CREATE TABLE IF NOT EXISTS repairs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    csv_source TEXT NOT NULL,
    task_id TEXT NOT NULL,
    round INTEGER,
    repair_type TEXT,
    api_sec REAL,
    prompt_tokens INTEGER,
    completion_tokens INTEGER,
    success BOOLEAN,
    detail TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_results_csv ON results(csv_source);
CREATE INDEX IF NOT EXISTS idx_results_fpga ON results(csv_source, fpga_pass);
CREATE INDEX IF NOT EXISTS idx_repairs_csv ON repairs(csv_source, task_id);
"""


# Columns added after the first round of experiments. Applied via ALTER TABLE so
# existing databases keep their data.
_MIGRATIONS = [
    ("fpga_target",          "TEXT"),
    ("fpga_fail_kind",       "TEXT"),     # see test_synth.classify_fpga_error
    ("fpga_fail_msg",        "TEXT"),
    ("harness_applied",      "BOOLEAN"),
    ("harness_skipped",      "TEXT"),
    ("orig_pin_count",       "INTEGER"),  # top-level port bits before wrapping
    ("harness_ff",           "INTEGER"),
    ("dut_lut",              "INTEGER"),  # DUT-only, harness excluded
    ("dut_ff",               "INTEGER"),
    ("dut_carry",            "INTEGER"),
    ("dut_bram",             "INTEGER"),
    ("dut_dsp",              "INTEGER"),
    ("dut_spram",            "INTEGER"),
    ("target_freq_mhz",      "REAL"),
    ("timing_closed",        "BOOLEAN"),
    ("fmax_constrained_mhz", "REAL"),        # achieved, continuous
    ("fmax_closing_constraint_mhz", "REAL"), # search leaf, quantized
]


class EvalDB:
    def __init__(self, db_path: str):
        self.db_path = db_path
        self._local = threading.local()
        # Initialize schema
        with self._connect() as conn:
            conn.executescript(_SCHEMA)
            have = {r[1] for r in conn.execute("PRAGMA table_info(results)")}
            for col, typ in _MIGRATIONS:
                if col not in have:
                    conn.execute(f"ALTER TABLE results ADD COLUMN {col} {typ}")
            conn.commit()

    @contextmanager
    def _connect(self):
        """Get a thread-local connection with WAL mode."""
        if not hasattr(self._local, "conn") or self._local.conn is None:
            conn = sqlite3.connect(self.db_path, timeout=30)
            conn.execute("PRAGMA journal_mode=WAL")
            conn.execute("PRAGMA busy_timeout=10000")
            conn.row_factory = sqlite3.Row
            self._local.conn = conn
        yield self._local.conn

    def upsert_result(self, csv_source: str, task_id: str, data: dict):
        """Insert or update a design result.

        Only updates fields that are explicitly present in data.
        Will NOT overwrite existing non-NULL values with NULL.
        """
        npnr_keys = [k for k in data
                     if k.startswith(("ice_", "res_", "lc_", "timing_", "nextpnr_"))]
        npnr = {k: data[k] for k in npnr_keys} if npnr_keys else {}

        # Map from data dict keys to DB columns
        field_map = {
            **{col: data.get(col) for col, _ in _MIGRATIONS},
            "row_index":     data.get("row_index"),
            "category":      data.get("category"),
            "is_sequential": data.get("is_sequential"),
            "top_module":    data.get("top_module"),
            "convert_ok":    data.get("convert_ok"),
            "convert_sec":   data.get("convert_sec"),
            "convert_error": data.get("convert_error") or data.get("error_msg"),
            "sim_pass":      data.get("sim_pass"),
            "sim_detail":    data.get("sim_detail"),
            "sim_sec":       data.get("sim_sec"),
            "fpga_pass":     data.get("flow_ok") if "flow_ok" in data else data.get("fpga_pass"),
            "fpga_sec":      data.get("fpga_sec"),
            "fpga_error":    data.get("fpga_error"),
            "last_ok_step":  data.get("last_ok_step"),
            "total_sec":     data.get("total_sec"),
            "nextpnr_metrics": json.dumps(npnr) if npnr else None,
        }

        # Only include fields that are explicitly present (not None from missing keys)
        present = {k: v for k, v in field_map.items() if v is not None}

        with self._connect() as conn:
            # Check if row exists
            existing = conn.execute(
                "SELECT 1 FROM results WHERE csv_source=? AND task_id=?",
                (csv_source, task_id)).fetchone()

            if existing:
                # Update only non-None fields; use COALESCE to keep existing values
                sets = ", ".join(f"{k}=?" for k in present)
                if sets:
                    conn.execute(
                        f"UPDATE results SET {sets}, updated_at=CURRENT_TIMESTAMP "
                        f"WHERE csv_source=? AND task_id=?",
                        (*present.values(), csv_source, task_id))
            else:
                # Insert new row
                cols = ["csv_source", "task_id"] + list(present.keys())
                placeholders = ", ".join(["?"] * len(cols))
                conn.execute(
                    f"INSERT INTO results ({', '.join(cols)}, updated_at) "
                    f"VALUES ({placeholders}, CURRENT_TIMESTAMP)",
                    (csv_source, task_id, *present.values()))
            conn.commit()

    def log_repair(self, csv_source: str, task_id: str, round_num: int,
                   repair_type: str, timing: dict, success: bool, detail: str):
        """Log a repair attempt."""
        with self._connect() as conn:
            conn.execute("""
                INSERT INTO repairs (csv_source, task_id, round, repair_type,
                                     api_sec, prompt_tokens, completion_tokens,
                                     success, detail)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """, (
                csv_source, task_id, round_num, repair_type,
                timing.get("api_sec"), timing.get("prompt_tokens"),
                timing.get("completion_tokens"),
                success, detail,
            ))
            # Update repair round count
            col = "sim_repair_rounds" if repair_type == "sim" else "fpga_repair_rounds"
            conn.execute(f"""
                UPDATE results SET {col} = MAX(COALESCE({col}, 0), ?)
                WHERE csv_source = ? AND task_id = ?
            """, (round_num, csv_source, task_id))
            conn.commit()

    def get_completed_ids(self, csv_source: str, phase: str = "fpga") -> set[str]:
        """Get task_ids that have completed a specific phase."""
        with self._connect() as conn:
            if phase == "fpga":
                rows = conn.execute(
                    "SELECT task_id FROM results WHERE csv_source = ? AND fpga_pass IS NOT NULL",
                    (csv_source,)).fetchall()
            elif phase == "sim":
                # Phase 1 complete = convert attempted (sim may be NULL for skip/no-TB)
                rows = conn.execute(
                    "SELECT task_id FROM results WHERE csv_source = ? "
                    "AND (convert_ok IS NOT NULL OR convert_error IS NOT NULL)",
                    (csv_source,)).fetchall()
            else:
                rows = conn.execute(
                    "SELECT task_id FROM results WHERE csv_source = ?",
                    (csv_source,)).fetchall()
            return {r["task_id"] for r in rows}

    def get_pending(self, csv_source: str, all_ids: list[str],
                    phase: str = "fpga") -> list[str]:
        """Get task_ids that haven't completed a phase yet."""
        done = self.get_completed_ids(csv_source, phase)
        return [tid for tid in all_ids if tid not in done]

    def get_results(self, csv_source: str) -> list[dict]:
        """Get all results for a CSV source."""
        with self._connect() as conn:
            rows = conn.execute(
                "SELECT * FROM results WHERE csv_source = ? ORDER BY row_index",
                (csv_source,)).fetchall()
            results = []
            for r in rows:
                d = dict(r)
                # Expand NextPNR metrics from JSON
                if d.get("nextpnr_metrics"):
                    try:
                        npnr = json.loads(d["nextpnr_metrics"])
                        d.update(npnr)
                    except (json.JSONDecodeError, TypeError):
                        pass
                results.append(d)
            return results

    def get_summary(self, csv_source: str = None) -> dict:
        """Get summary statistics."""
        with self._connect() as conn:
            where = "WHERE csv_source = ?" if csv_source else ""
            params = (csv_source,) if csv_source else ()

            total = conn.execute(
                f"SELECT COUNT(*) FROM results {where}", params).fetchone()[0]
            sim_pass = conn.execute(
                f"SELECT COUNT(*) FROM results {where} {'AND' if where else 'WHERE'} sim_pass = 1",
                params).fetchone()[0]
            sim_fail = conn.execute(
                f"SELECT COUNT(*) FROM results {where} {'AND' if where else 'WHERE'} sim_pass = 0",
                params).fetchone()[0]
            fpga_pass = conn.execute(
                f"SELECT COUNT(*) FROM results {where} {'AND' if where else 'WHERE'} fpga_pass = 1",
                params).fetchone()[0]
            fpga_fail = conn.execute(
                f"SELECT COUNT(*) FROM results {where} {'AND' if where else 'WHERE'} fpga_pass = 0",
                params).fetchone()[0]
            fpga_pending = conn.execute(
                f"SELECT COUNT(*) FROM results {where} {'AND' if where else 'WHERE'} fpga_pass IS NULL",
                params).fetchone()[0]

            return {
                "total": total,
                "sim_pass": sim_pass,
                "sim_fail": sim_fail,
                "sim_skip": total - sim_pass - sim_fail,
                "fpga_pass": fpga_pass,
                "fpga_fail": fpga_fail,
                "fpga_pending": fpga_pending,
            }

    def get_all_csv_sources(self) -> list[str]:
        """List all CSV sources in the database."""
        with self._connect() as conn:
            rows = conn.execute(
                "SELECT DISTINCT csv_source FROM results ORDER BY csv_source"
            ).fetchall()
            return [r[0] for r in rows]

    def export_csv(self, csv_source: str, output_path: str):
        """Export results for a CSV source to a CSV file."""
        import csv
        results = self.get_results(csv_source)
        if not results:
            return

        # Build fieldnames
        skip = {"nextpnr_metrics"}
        fieldnames = [k for k in results[0].keys() if k not in skip]
        # Add any NextPNR metric keys
        npnr_keys = set()
        for r in results:
            npnr_keys.update(k for k in r if k.startswith(("ice_", "lc_", "timing_", "nextpnr_")))
        fieldnames.extend(sorted(npnr_keys - set(fieldnames)))

        os.makedirs(os.path.dirname(os.path.abspath(output_path)) or ".", exist_ok=True)
        with open(output_path, "w", newline="", encoding="utf-8") as f:
            writer = csv.DictWriter(f, fieldnames=fieldnames, extrasaction="ignore")
            writer.writeheader()
            writer.writerows(results)

    def print_summary(self):
        """Print a formatted summary of all results."""
        sources = self.get_all_csv_sources()
        if not sources:
            print("  (empty database)")
            return

        print(f"  {'CSV':<55} {'Sim':>10} {'FPGA':>12}")
        print(f"  {'-'*55} {'-'*10} {'-'*12}")
        for src in sources:
            s = self.get_summary(src)
            sim_str = f"{s['sim_pass']}/{s['sim_pass']+s['sim_fail']}" if s['sim_pass']+s['sim_fail'] > 0 else "skip"
            fpga_str = f"{s['fpga_pass']}/{s['fpga_pass']+s['fpga_fail']}" if s['fpga_pass']+s['fpga_fail'] > 0 else "pending"
            # Shorten source name
            name = os.path.splitext(os.path.basename(src))[0]
            if len(name) > 53:
                name = name[:50] + "..."
            print(f"  {name:<55} {sim_str:>10} {fpga_str:>12}")

        total = self.get_summary()
        print(f"  {'-'*55} {'-'*10} {'-'*12}")
        sim_total = f"{total['sim_pass']}/{total['sim_pass']+total['sim_fail']}"
        fpga_total = f"{total['fpga_pass']}/{total['fpga_pass']+total['fpga_fail']}"
        print(f"  {'TOTAL':<55} {sim_total:>10} {fpga_total:>12}")
