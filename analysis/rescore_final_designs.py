#!/usr/bin/env python3
"""Strict re-score of every design as the original run left it (after its LLM repair rounds).

    python analysis/rescore_final_designs.py <work dir root> <out.json> [jobs]

<work dir root> is the original evaluation's sc_cts_work_all/ (not released).  For every row of
data/results/eval_base_ice40.db, pass or fail, the design simulated is
<root>/<generation>_fpga/<task>/<top_module>.v: repairs overwrite this file, so it is the last
version the run produced.  That includes the FPGA-stage repair, which ran after simulation and was
not followed by another simulation: for designs with fpga_repair_rounds > 0 this file is not the
design that passed simulation (see ERRATUM.md, Part A).  It is bound to the benchmark's unmodified testbench by eval/bind.py and
scored by test_synth.sim_verdict, the same instrument as analysis/rescore_first_attempts.py.  This
is the paper's stated methodology (pass rates include up to two repair rounds) with a valid
testbench and verdict.  Repairs of non-Verilog designs edited the lowered Verilog, so a repaired
design here is no longer the IR's own output; the `repaired` field marks those.
"""
import csv, glob, json, os, sqlite3, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "eval"))
import bind  # noqa: E402

W = os.path.abspath(sys.argv[1])
OUT = sys.argv[2]
JOBS = int(sys.argv[3]) if len(sys.argv) > 3 else 12
IRS = ["verilog", "vhdl", "chisel", "bluespec", "pymtl3", "bambu_c"]
csv.field_size_limit(10 ** 9)


def ir(s):
    return next((k for k in IRS if k in s), "verilog")


src = {}
for f in glob.glob(os.path.join(ROOT, "data", "generations", "*.csv")):
    for row in csv.DictReader(open(f, encoding="utf-8", errors="replace")):
        src[os.path.basename(f), row["task_id"]] = row.get("extracted_code") or row.get("extracted_design") or ""

c = sqlite3.connect("file:%s?mode=ro&immutable=1" % os.path.join(ROOT, "data/results/eval_base_ice40.db"), uri=True)
c.row_factory = sqlite3.Row
rows = [dict(r) for r in c.execute(
    "select csv_source, task_id, top_module, sim_pass, sim_repair_rounds from results where csv_source != 'golden_eval.csv'")]


def one(r):
    I = ir(r["csv_source"])
    out = {"csv": r["csv_source"], "task": r["task_id"], "ir": I, "recorded": r["sim_pass"],
           "repaired": bool(r["sim_repair_rounds"]), "top": r["top_module"]}
    if r["sim_pass"] is None or not r["top_module"]:
        out.update(status="not simulated", detail="no lowered design recorded")
        return out
    wd = os.path.join(W, r["csv_source"][:-4] + "_fpga", r["task_id"])
    v = os.path.join(wd, "%s.v" % r["top_module"])
    if I == "bambu_c" and os.path.exists(os.path.join(wd, "top_module.v")):
        # Bambu's own output.  The recorded top of most HLS designs is a library cell (the
        # constant_value extraction bug), so <top_module>.v holds that cell, and the repairs edited it.
        v = os.path.join(wd, "top_module.v")
        out["file"] = "top_module.v"
    if not os.path.exists(v):
        out.update(status="not simulated", detail="design file missing")
        return out
    res = bind.bind_and_simulate(r["task_id"], I, open(v, errors="replace").read(),
                                 src.get((r["csv_source"], r["task_id"]), ""), recorded_top=r["top_module"], data_dir=wd)
    out.update(status=res["status"], detail=str(res.get("detail", ""))[:300], bound_top=res.get("top"))
    return out


with ThreadPoolExecutor(JOBS) as ex:
    res = list(ex.map(one, rows))
json.dump(res, open(OUT, "w"), indent=0)
by = {}
for r in res:
    by.setdefault(r["ir"], {}).setdefault(r["status"], 0)
    by[r["ir"]][r["status"]] += 1
for k, v in sorted(by.items()):
    print("%-9s %s" % (k, v))
