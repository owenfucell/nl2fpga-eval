#!/usr/bin/env python3
"""
FPGA evaluation pipeline with iterative LLM repair.

Phase 1: Convert + Adapt TB + Simulate (parallel, all local)
Phase 2: Repair sim failures — fix Verilog, reuse adapted TB (2 rounds)
Phase 3: FPGA synthesis + PnR — Yosys + NextPNR local (parallel)
Phase 4: Repair FPGA failures — fix Verilog, re-synth (1 round)

All results stored in SQLite (eval.db) for resume + parallel safety.

Usage:
    python eval_and_repair.py data/raw/inference_results/*.csv --jobs 50
    python eval_and_repair.py data/raw/inference_results/*.csv --no-repair
    python eval_and_repair.py --status  # show current progress
"""

import argparse
import csv
import glob
import json
import os
import re
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, SCRIPT_DIR)

from evaldb import EvalDB
from test_synth import (
    _LOCAL_TOOL_ENV, _preprocess, _vhdl_to_verilog, _run_fpga_local,
    run_simulation, extract_top_module, _get_testbenches,
    _IDX2CAT, SEQUENTIAL_CATEGORIES,
)

KNOWN_FORMATS = {"verilog", "vhdl", "pymtl3", "chisel", "bambu_c", "bluespec"}

# ── Config ────────────────────────────────────────────────────────────────────

WORK_DIR = os.path.join(SCRIPT_DIR, "sc_cts_work_all")

MODEL_MAP = {
    "anthropic_claude-sonnet-4.6":       "anthropic/claude-sonnet-4-6",
    "google_gemini-3-flash-preview":     "google/gemini-3-flash-preview",
    "openai_gpt-5.4":                    "openai/gpt-5.4",
    "claudesonnet46_iter1_verilog":      "anthropic/claude-sonnet-4-6",
    "gemini3flashpreview_iter1_verilog":  "google/gemini-3-flash-preview",
    "gpt54_iter1_verilog":               "openai/gpt-5.4",
}

LANGUAGE_FENCE = {
    "verilog": "verilog", "vhdl": "vhdl", "chisel": "scala",
    "pymtl3": "python", "bambu_c": "c", "bluespec": "bsv",
}

# Formats needing LLM TB adaptation (converted Verilog has different ports)
NEEDS_TB_ADAPT = {"chisel", "bluespec", "vhdl", "bambu_c"}

# ── Prompts ───────────────────────────────────────────────────────────────────

TB_ADAPT_PROMPT = """\
A hardware design was converted from {language} to Verilog. The port names differ from the original testbench.

## Converted Design (module header)
```verilog
{module_header}
```

## Original Testbench
```verilog
{testbench}
```

Rewrite the testbench to correctly instantiate the converted design with its actual port names. Keep ALL test logic, stimulus, and checking unchanged — only fix the module instantiation and port connections. Output ONLY the complete modified testbench in a single ```verilog code block."""

SIM_REPAIR_PROMPT = """\
The following Verilog code has a simulation error. Fix it with MINIMAL changes.
Do NOT rewrite the module or change its structure/style.
Keep all existing signal names, module hierarchy, and coding patterns.
Only fix the specific error.

## Verilog Code
```verilog
{verilog_code}
```

## Error
```
{error_msg}
```

Output ONLY the corrected Verilog in a single ```verilog code block."""

FPGA_REPAIR_PROMPT = """\
The following Verilog code failed during FPGA {fail_stage}. Fix it with MINIMAL changes.
Do NOT rewrite the module or change its structure/style.
Keep all existing signal names, module hierarchy, and coding patterns.
Only fix the specific synthesis/routing error.

## Verilog Code
```verilog
{verilog_code}
```

## Error
```
{error_msg}
```

Output ONLY the corrected Verilog in a single ```verilog code block."""


# ── Helpers ───────────────────────────────────────────────────────────────────

def detect_format(csv_path: str) -> str:
    try:
        with open(csv_path, newline="", encoding="utf-8") as f:
            row = next(csv.DictReader(f), None)
            if row and "language" in row:
                lang = row["language"].strip().lower()
                if lang in KNOWN_FORMATS:
                    return lang
    except Exception:
        pass
    stem = os.path.splitext(os.path.basename(csv_path))[0].lower()
    for fmt in KNOWN_FORMATS:
        if f"_{fmt}_" in stem or stem.endswith(f"_{fmt}"):
            return fmt
    return "verilog"


def guess_model(csv_path: str) -> str | None:
    stem = os.path.splitext(os.path.basename(csv_path))[0]
    for tag, model in MODEL_MAP.items():
        if tag in stem:
            return model
    if "__" in stem:
        tag = stem.split("__")[-1]
        if tag in MODEL_MAP:
            return MODEL_MAP[tag]
    return None


def extract_code(text: str, language: str = "verilog") -> str:
    if not isinstance(text, str):
        return ""
    fence = LANGUAGE_FENCE.get(language, language)
    m = re.search(rf"```(?:{fence}|{language})\s*(.*?)```", text, re.DOTALL | re.IGNORECASE)
    if m:
        return m.group(1).strip()
    m = re.search(r"```\s*(.*?)```", text, re.DOTALL)
    if m:
        return m.group(1).strip()
    return text.strip()


def extract_module_header(verilog: str) -> str:
    m = re.search(r'(module\s+\w+\s*(?:#\s*\([^)]*\))?\s*\([^)]*\)\s*;)', verilog, re.DOTALL)
    return m.group(1) if m else ""


def call_model(client, model: str, prompt: str, retries: int = 3) -> tuple[str, dict]:
    for attempt in range(retries):
        try:
            t0 = time.time()
            r = client.chat.completions.create(
                model=model, messages=[{"role": "user", "content": prompt}],
            )
            elapsed = round(time.time() - t0, 2)
            text = r.choices[0].message.content or ""
            usage = r.usage
            return text, {
                "api_sec": elapsed,
                "prompt_tokens": getattr(usage, "prompt_tokens", None),
                "completion_tokens": getattr(usage, "completion_tokens", None),
            }
        except Exception as e:
            print(f"      [Attempt {attempt+1}] {e}", flush=True)
            if attempt < retries - 1:
                time.sleep(5)
    return "", {"api_sec": 0, "prompt_tokens": None, "completion_tokens": None}


def load_inference(csv_path: str) -> list[dict]:
    with open(csv_path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


# ── Phase 1: Convert + Adapt TB + Simulate ───────────────────────────────────

def phase1_one_design(task_id: str, code: str, fmt: str, row_idx: int,
                      workdir: str, tb_map: dict,
                      model: str = None, client=None) -> dict:
    """Convert → (adapt TB) → simulate one design. Returns result dict."""
    os.environ.update(_LOCAL_TOOL_ENV)

    category = _IDX2CAT.get(row_idx, "Unknown")
    result = {
        "task_id": task_id, "row_index": row_idx + 1,
        "category": category,
        "is_sequential": category in SEQUENTIAL_CATEGORIES,
    }

    if not code:
        result["convert_error"] = "no code"
        return result

    t_start = time.time()
    task_wd = os.path.join(workdir, task_id)
    os.makedirs(task_wd, exist_ok=True)

    # ── Convert to Verilog ────────────────────────────────────────────
    t_conv = time.time()
    if fmt == "verilog":
        verilog = code
        top = extract_top_module(code)
        convert_err = None
    elif fmt == "vhdl":
        top, verilog, convert_err = _vhdl_to_verilog(code, task_wd)
    else:
        verilog_out, top, ext, convert_err = _preprocess(code, fmt, task_wd)
        verilog = verilog_out if ext == ".v" else None

    result["convert_sec"] = round(time.time() - t_conv, 2)
    result["top_module"] = top

    if convert_err or not verilog:
        result["convert_error"] = convert_err or "conversion produced no Verilog"
        result["total_sec"] = round(time.time() - t_start, 2)
        print(f"    [{task_id}] CONVERT FAIL  {result['convert_sec']}s", flush=True)
        return result

    result["convert_ok"] = True

    # Save converted Verilog for later phases
    v_path = os.path.join(task_wd, f"{top}.v")
    with open(v_path, "w") as f:
        f.write(verilog)
    result["verilog_path"] = v_path

    # ── Simulate ──────────────────────────────────────────────────────
    t_sim = time.time()

    if fmt in NEEDS_TB_ADAPT:
        # Need LLM to adapt testbench
        if task_id not in tb_map:
            result["sim_pass"] = None
            result["sim_detail"] = "no testbench"
        elif not model or not client:
            result["sim_pass"] = None
            result["sim_detail"] = "no API (skip TB adapt)"
        else:
            tb_code, _ = tb_map[task_id]
            header = extract_module_header(verilog)
            if not header:
                result["sim_pass"] = False
                result["sim_detail"] = "cannot extract module header"
            else:
                prompt = TB_ADAPT_PROMPT.format(
                    language=fmt, module_header=header, testbench=tb_code[:4000])
                adapted, timing = call_model(client, model, prompt)
                adapted_code = extract_code(adapted, "verilog")
                if adapted_code:
                    # Save adapted TB for reuse in repair rounds
                    tb_path = os.path.join(task_wd, "adapted_tb.v")
                    with open(tb_path, "w") as f:
                        f.write(adapted_code)
                    sim_pass, sim_detail = _run_sim_with_tb(verilog, adapted_code)
                    result["sim_pass"] = sim_pass
                    result["sim_detail"] = sim_detail
                else:
                    result["sim_pass"] = False
                    result["sim_detail"] = "TB adapt empty"
    else:
        # Verilog/PyMTL3: direct simulation (testbench matches)
        sim_pass, sim_detail = run_simulation(verilog, task_id, top)
        result["sim_pass"] = sim_pass
        result["sim_detail"] = sim_detail

    result["sim_sec"] = round(time.time() - t_sim, 2)
    result["total_sec"] = round(time.time() - t_start, 2)

    sp = result.get("sim_pass")
    tag = "PASS" if sp is True else ("FAIL" if sp is False else "SKIP")
    print(f"    [{task_id}] sim={tag}  {result['total_sec']}s", flush=True)
    return result


def _run_sim_with_tb(verilog: str, tb_code: str) -> tuple[bool, str]:
    """Run iverilog simulation with provided testbench code."""
    import tempfile
    with tempfile.TemporaryDirectory() as tmp:
        dv = os.path.join(tmp, "design.v")
        tv = os.path.join(tmp, "tb.v")
        vvp = os.path.join(tmp, "sim.vvp")
        with open(dv, "w") as f:
            f.write(verilog)
        with open(tv, "w") as f:
            f.write(tb_code)

        comp = subprocess.run(["iverilog", "-g2012", "-o", vvp, dv, tv],
                              capture_output=True, text=True)
        if comp.returncode != 0:
            return False, f"compile error: {comp.stderr[:300]}"
        try:
            run = subprocess.run(["vvp", vvp], capture_output=True, text=True, timeout=10)
            out = (run.stdout + run.stderr).lower()
            if "fail" in out:
                return False, "simulation failed"
            if any(k in out for k in ("mismatched samples is 0", "no mismatches",
                                       "your design passed", "pass")):
                return True, "simulation passed"
            return False, f"inconclusive: {out[:150]}"
        except subprocess.TimeoutExpired:
            return False, "timeout"


# ── Phase 2: Repair sim failures (fix Verilog, reuse adapted TB) ─────────────

def phase2_repair_one(task_id: str, db: EvalDB, csv_source: str,
                      fmt: str, workdir: str, tb_map: dict,
                      model: str, client, round_num: int) -> bool:
    """Repair one sim failure. Returns True if fixed."""
    os.environ.update(_LOCAL_TOOL_ENV)
    task_wd = os.path.join(workdir, task_id)

    # Read current Verilog
    v_files = glob.glob(os.path.join(task_wd, "*.v"))
    v_files = [f for f in v_files if "adapted_tb" not in f]
    if not v_files:
        return False
    with open(v_files[0]) as f:
        verilog = f.read()

    # Get error info from DB
    rows = db.get_results(csv_source)
    row = next((r for r in rows if r["task_id"] == task_id), None)
    if not row:
        return False
    error_msg = row.get("sim_detail") or row.get("convert_error") or "unknown error"

    # Ask LLM to fix Verilog (minimal changes)
    prompt = SIM_REPAIR_PROMPT.format(
        verilog_code=verilog[:6000],
        error_msg=error_msg[:1500],
    )
    print(f"      [{task_id}] sim repair r{round_num}...", end=" ", flush=True)
    gen, timing = call_model(client, model, prompt)
    new_verilog = extract_code(gen, "verilog")

    if not new_verilog or new_verilog == verilog:
        print(f"no change ({timing['api_sec']}s)", flush=True)
        db.log_repair(csv_source, task_id, round_num, "sim", timing, False, "no change")
        return False

    # Save repaired Verilog
    top = extract_top_module(new_verilog) or extract_top_module(verilog)
    v_path = os.path.join(task_wd, f"{top}.v")
    with open(v_path, "w") as f:
        f.write(new_verilog)

    # Re-simulate
    if fmt in NEEDS_TB_ADAPT:
        # Reuse adapted TB
        tb_path = os.path.join(task_wd, "adapted_tb.v")
        if os.path.exists(tb_path):
            with open(tb_path) as f:
                adapted_tb = f.read()
            sim_pass, sim_detail = _run_sim_with_tb(new_verilog, adapted_tb)
        else:
            sim_pass, sim_detail = False, "no adapted TB"
    else:
        sim_pass, sim_detail = run_simulation(new_verilog, task_id, top)

    if sim_pass:
        print(f"FIXED! ({timing['api_sec']}s)", flush=True)
        db.upsert_result(csv_source, task_id, {
            "sim_pass": True, "sim_detail": sim_detail,
            "top_module": top, "convert_ok": True,
        })
        db.log_repair(csv_source, task_id, round_num, "sim", timing, True, "fixed")
        return True
    else:
        print(f"still fails ({timing['api_sec']}s)", flush=True)
        db.upsert_result(csv_source, task_id, {
            "sim_pass": False, "sim_detail": sim_detail,
        })
        db.log_repair(csv_source, task_id, round_num, "sim", timing, False, sim_detail[:200])
        return False


# ── Phase 3: FPGA evaluation (Yosys + NextPNR, local) ────────────────────────

def phase3_fpga_one(task_id: str, db: EvalDB, csv_source: str,
                    workdir: str, fpga_target: str = "ice40",
                    io_harness: bool = False, target_freq: float = None,
                    fmax_search: bool = False) -> dict:
    """Run FPGA on one design. Returns result dict."""
    os.environ.update(_LOCAL_TOOL_ENV)
    task_wd = os.path.join(workdir, task_id)

    # Find Verilog file
    v_files = glob.glob(os.path.join(task_wd, "*.v"))
    v_files = [f for f in v_files if "adapted_tb" not in f]
    if not v_files:
        return {"task_id": task_id, "fpga_pass": False, "fpga_error": "no Verilog file"}

    v_path = v_files[0]
    with open(v_path) as f:
        verilog = f.read()
    top = extract_top_module(verilog)
    if not top:
        return {"task_id": task_id, "fpga_pass": False, "fpga_error": "no top module"}

    t0 = time.time()
    fpga = _run_fpga_local(v_path, top, task_wd, fpga_target=fpga_target,
                           io_harness=io_harness, target_freq=target_freq,
                           fmax_search=fmax_search)
    fpga_sec = round(time.time() - t0, 2)

    result = {
        "task_id": task_id,
        "fpga_pass": fpga["flow_ok"],
        "fpga_sec": fpga_sec,
        "fpga_error": fpga.get("error_msg", ""),
        "last_ok_step": fpga.get("last_ok_step"),
    }
    # NextPNR metrics + harness / failure-taxonomy / timing columns
    for k, v in fpga.items():
        if k.startswith(("ice_", "res_", "lc_", "timing_", "nextpnr_")):
            result[k] = v
    for k in ("fpga_target", "fpga_fail_kind", "fpga_fail_msg",
              "harness_applied", "harness_skipped", "orig_pin_count",
              "harness_ff", "dut_lut", "dut_ff", "dut_carry", "dut_bram",
              "dut_dsp", "dut_spram", "target_freq_mhz", "timing_closed",
              "fmax_constrained_mhz", "fmax_closing_constraint_mhz"):
        if k in fpga:
            result[k] = fpga[k]

    tag = "OK" if fpga["flow_ok"] else f"FAIL({fpga.get('fpga_fail_kind','?')})"
    print(f"    [{task_id}] FPGA {tag}  {fpga_sec}s", flush=True)
    return result


# ── Phase 4: Repair FPGA failures (fix Verilog, re-synth) ────────────────────

def phase4_repair_one(task_id: str, db: EvalDB, csv_source: str,
                      workdir: str, model: str, client,
                      round_num: int, fpga_target: str = "ice40") -> bool:
    """Repair one FPGA failure. Returns True if fixed."""
    os.environ.update(_LOCAL_TOOL_ENV)
    task_wd = os.path.join(workdir, task_id)

    v_files = glob.glob(os.path.join(task_wd, "*.v"))
    v_files = [f for f in v_files if "adapted_tb" not in f]
    if not v_files:
        return False
    with open(v_files[0]) as f:
        verilog = f.read()

    rows = db.get_results(csv_source)
    row = next((r for r in rows if r["task_id"] == task_id), None)
    if not row:
        return False

    error_msg = row.get("fpga_error") or row.get("convert_error") or "unknown"
    last_ok = row.get("last_ok_step") or "none"
    fail_stage = "synthesis (Yosys)" if "syn" in str(last_ok) else "place-and-route (NextPNR)"

    prompt = FPGA_REPAIR_PROMPT.format(
        fail_stage=fail_stage,
        verilog_code=verilog[:6000],
        error_msg=error_msg[:1500],
    )
    print(f"      [{task_id}] fpga repair r{round_num}...", end=" ", flush=True)
    gen, timing = call_model(client, model, prompt)
    new_verilog = extract_code(gen, "verilog")

    if not new_verilog or new_verilog == verilog:
        print(f"no change ({timing['api_sec']}s)", flush=True)
        db.log_repair(csv_source, task_id, round_num, "fpga", timing, False, "no change")
        return False

    top = extract_top_module(new_verilog) or extract_top_module(verilog)
    v_path = os.path.join(task_wd, f"{top}.v")
    with open(v_path, "w") as f:
        f.write(new_verilog)

    fpga = _run_fpga_local(v_path, top, task_wd, fpga_target=fpga_target)

    if fpga["flow_ok"]:
        print(f"FIXED! ({timing['api_sec']}s)", flush=True)
        update = {"fpga_pass": True, "fpga_sec": 0, "fpga_error": "",
                  "last_ok_step": fpga.get("last_ok_step")}
        for k, v in fpga.items():
            if k.startswith(("ice_", "lc_", "timing_", "nextpnr_")):
                update[k] = v
        db.upsert_result(csv_source, task_id, update)
        db.log_repair(csv_source, task_id, round_num, "fpga", timing, True, "fixed")
        return True
    else:
        print(f"still fails ({timing['api_sec']}s)", flush=True)
        db.upsert_result(csv_source, task_id, {
            "fpga_pass": False, "fpga_error": fpga.get("error_msg", ""),
            "last_ok_step": fpga.get("last_ok_step"),
        })
        db.log_repair(csv_source, task_id, round_num, "fpga", timing, False,
                       fpga.get("error_msg", "")[:200])
        return False


# ── Main ──────────────────────────────────────────────────────────────────────

def process_csv(csv_path: str, db: EvalDB, jobs: int,
                sim_rounds: int, fpga_rounds: int,
                client=None, no_repair: bool = False,
                fpga_target: str = "ice40", io_harness: bool = False,
                target_freq: float = None, fmax_search: bool = False,
                fpga_only: bool = False):
    """Process one inference CSV through all 4 phases.

    fpga_only re-runs phase 3 alone against the simulation verdicts and repaired
    Verilog already in the DB, so an FPGA-side configuration (harness, timing
    constraint) can be swept without paying for conversion and repair again.
    Point it at a copy of the base DB, one copy per configuration.
    """
    if fpga_only:
        sim_rounds = 0
        fpga_rounds = 0
    csv_source = os.path.basename(csv_path)
    stem = os.path.splitext(csv_source)[0]
    fmt = detect_format(csv_path)
    model = guess_model(csv_path)
    workdir = os.path.join(WORK_DIR, f"{stem}_fpga")
    os.makedirs(workdir, exist_ok=True)

    rows = load_inference(csv_path)
    all_ids = [r.get("task_id") for r in rows]
    tb_map = _get_testbenches()

    print(f"\n{'='*60}", flush=True)
    print(f"  {stem}", flush=True)
    print(f"  format={fmt}  model={model or '?'}  designs={len(rows)}", flush=True)
    print(f"{'='*60}", flush=True)

    # ══ Phase 1: Convert + Simulate ══════════════════════════════════
    # Skip designs already in DB with sim results
    done_sim = db.get_completed_ids(csv_source, phase="sim")
    phase1_rows = [] if fpga_only else [(i, r) for i, r in enumerate(rows)
                                        if r.get("task_id") not in done_sim]

    if phase1_rows:
        # Limit parallelism for heavy formats (SBT/BSC each launch JVM)
        HEAVY_FORMATS = {"chisel", "bluespec", "bambu_c"}
        p1_jobs = min(jobs, 10) if fmt in HEAVY_FORMATS else jobs

        print(f"\n  Phase 1: Convert + Simulate "
              f"({len(phase1_rows)} pending, {len(done_sim)} done, "
              f"jobs={p1_jobs})", flush=True)

        def _p1_worker(item):
            idx, row = item
            tid = row.get("task_id", "unknown")
            code = row.get("extracted_code") or row.get("extracted_design") or ""
            return phase1_one_design(tid, code, fmt, idx, workdir, tb_map,
                                     model=model, client=client)

        with ThreadPoolExecutor(max_workers=p1_jobs) as ex:
            futs = {ex.submit(_p1_worker, item): item for item in phase1_rows}
            for fut in as_completed(futs):
                result = fut.result()
                db.upsert_result(csv_source, result["task_id"], result)
    else:
        print(f"\n  Phase 1: SKIP (all {len(done_sim)} already done)", flush=True)

    # Summary
    s = db.get_summary(csv_source)
    print(f"  Sim: {s['sim_pass']} pass, {s['sim_fail']} fail, "
          f"{s['sim_skip']} skip", flush=True)

    # ══ Phase 2: Repair sim failures ═════════════════════════════════
    if not no_repair and client and model and sim_rounds > 0:
        for rnd in range(1, sim_rounds + 1):
            # Get current sim failures from DB
            results = db.get_results(csv_source)
            sim_fails = [r["task_id"] for r in results if r.get("sim_pass") == 0]
            if not sim_fails:
                break
            print(f"\n  Phase 2 round {rnd}/{sim_rounds}: "
                  f"{len(sim_fails)} sim failures", flush=True)

            fixed = 0
            with ThreadPoolExecutor(max_workers=min(jobs, 30)) as ex:
                futs = {ex.submit(phase2_repair_one, tid, db, csv_source,
                                  fmt, workdir, tb_map, model, client, rnd): tid
                        for tid in sim_fails}
                for fut in as_completed(futs):
                    if fut.result():
                        fixed += 1
            print(f"  Fixed {fixed}/{len(sim_fails)}", flush=True)
            if fixed == 0:
                break

    # ══ Phase 3: FPGA evaluation ═════════════════════════════════════
    # Run FPGA on: sim_pass=True OR sim_pass=NULL (no testbench/skip)
    done_fpga = set() if fpga_only else db.get_completed_ids(csv_source, phase="fpga")
    results = db.get_results(csv_source)
    fpga_candidates = [r["task_id"] for r in results
                       if r.get("sim_pass") in (True, 1, None)
                       and r.get("convert_ok") in (True, 1)
                       and r["task_id"] not in done_fpga]

    if fpga_candidates:
        print(f"\n  Phase 3: FPGA eval ({len(fpga_candidates)} pending, "
              f"{len(done_fpga)} done)", flush=True)

        with ThreadPoolExecutor(max_workers=jobs) as ex:
            futs = {ex.submit(phase3_fpga_one, tid, db, csv_source, workdir,
                              fpga_target, io_harness, target_freq, fmax_search): tid
                    for tid in fpga_candidates}
            for fut in as_completed(futs):
                result = fut.result()
                db.upsert_result(csv_source, result["task_id"], result)
    else:
        print(f"\n  Phase 3: SKIP ({len(done_fpga)} already done, "
              f"{len(results) - len(done_fpga)} not eligible)", flush=True)

    s = db.get_summary(csv_source)
    print(f"  FPGA: {s['fpga_pass']} pass, {s['fpga_fail']} fail", flush=True)

    # ══ Phase 4: Repair FPGA failures ════════════════════════════════
    if not no_repair and client and model and fpga_rounds > 0:
        for rnd in range(1, fpga_rounds + 1):
            results = db.get_results(csv_source)
            fpga_fails = [r["task_id"] for r in results if r.get("fpga_pass") == 0]
            if not fpga_fails:
                break
            print(f"\n  Phase 4 round {rnd}/{fpga_rounds}: "
                  f"{len(fpga_fails)} FPGA failures", flush=True)

            fixed = 0
            with ThreadPoolExecutor(max_workers=min(jobs, 30)) as ex:
                futs = {ex.submit(phase4_repair_one, tid, db, csv_source,
                                  workdir, model, client, rnd, fpga_target): tid
                        for tid in fpga_fails}
                for fut in as_completed(futs):
                    if fut.result():
                        fixed += 1
            print(f"  Fixed {fixed}/{len(fpga_fails)}", flush=True)
            if fixed == 0:
                break

    # Final
    s = db.get_summary(csv_source)
    print(f"\n  Final: Sim {s['sim_pass']} pass | "
          f"FPGA {s['fpga_pass']}/{s['fpga_pass']+s['fpga_fail']}", flush=True)


def main():
    parser = argparse.ArgumentParser(
        description="FPGA eval pipeline: sim → repair → FPGA → repair (SQLite backend)")
    parser.add_argument("inference_csvs", nargs="*",
                        help="Inference CSV(s) to evaluate")
    parser.add_argument("--jobs", type=int, default=50)
    parser.add_argument("--sim-rounds", type=int, default=2)
    parser.add_argument("--fpga-rounds", type=int, default=1)
    parser.add_argument("--api-key", default=None)
    parser.add_argument("--no-repair", action="store_true")
    parser.add_argument("--db", default="eval.db")
    parser.add_argument("--fpga-target", default="ice40",
                        choices=["ice40", "ecp5"],
                        help="FPGA target: ice40 (UP5K) or ecp5 (85K)")
    parser.add_argument("--status", action="store_true",
                        help="Show current progress and exit")
    parser.add_argument("--io-harness", action="store_true",
                        help="Wrap each DUT in a fixed 5-pin scan harness so "
                             "place-and-route measures synthesizability rather "
                             "than whether the benchmark's top-level ports fit "
                             "the package (see io_harness.py)")
    parser.add_argument("--target-freq", type=float, default=None,
                        help="Constrain place-and-route to this MHz; a design "
                             "that misses timing counts as a failure")
    parser.add_argument("--fmax-search", action="store_true",
                        help="Binary-search the highest closing frequency for "
                             "each passing design")
    parser.add_argument("--fpga-only", action="store_true",
                        help="Re-run phase 3 only, reusing simulation verdicts "
                             "already in the DB")
    args = parser.parse_args()

    db = EvalDB(args.db)

    if args.status:
        db.print_summary()
        return

    if not args.inference_csvs:
        print("No CSV files specified. Use --status to see progress.")
        return

    # Expand globs
    files = []
    for pattern in args.inference_csvs:
        matched = glob.glob(pattern)
        files.extend(matched if matched else [pattern])
    files = sorted(set(files))

    api_key = args.api_key or os.environ.get("OPENROUTER_API_KEY", "")
    client = None
    if api_key and not args.no_repair:
        from openai import OpenAI
        client = OpenAI(base_url="https://openrouter.ai/api/v1", api_key=api_key)

    print(f"Files: {len(files)}", flush=True)
    print(f"Jobs: {args.jobs}", flush=True)
    print(f"Sim rounds: {args.sim_rounds}, FPGA rounds: {args.fpga_rounds}", flush=True)
    print(f"API: {'ready' if client else 'NOT SET (eval only)'}", flush=True)
    print(f"DB: {args.db}", flush=True)

    print(f"Target: {args.fpga_target}"
          f"{'  +harness' if args.io_harness else ''}"
          f"{f'  @{args.target_freq}MHz' if args.target_freq else ''}"
          f"{'  +fmax-search' if args.fmax_search else ''}", flush=True)

    for f in files:
        process_csv(f, db, args.jobs, args.sim_rounds, args.fpga_rounds,
                    client=client, no_repair=args.no_repair,
                    fpga_target=args.fpga_target, io_harness=args.io_harness,
                    target_freq=args.target_freq, fmax_search=args.fmax_search,
                    fpga_only=args.fpga_only)

    print(f"\n{'='*60}", flush=True)
    print("FINAL SUMMARY", flush=True)
    print(f"{'='*60}", flush=True)
    db.print_summary()
    print(f"\nAll done!", flush=True)


if __name__ == "__main__":
    main()
