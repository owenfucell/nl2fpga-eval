#!/usr/bin/env python3
"""Every number in the paper's FPGA results and in the talk, recomputed from the released records.

    python analysis/paper_numbers.py [data/results] > numbers.json

Reads data/results/eval_base_ice40.db (designs as generated), eval_harness_ice40.db and
eval_harness_ecp5.db (through the scan harness), applies the HLS C re-run in
data/results/hls_rerun/ (see README, "HLS C correction"), and refuses to write unless the stores
first reproduce the recorded totals.
"""
import collections, hashlib, json, os, sqlite3, statistics, sys

D = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data", "results")
IRS = ["verilog", "vhdl", "chisel", "bluespec", "pymtl3", "bambu_c"]
NAMES = {"verilog": "Verilog", "vhdl": "VHDL", "chisel": "Chisel", "bluespec": "Bluespec",
         "pymtl3": "PyMTL3", "bambu_c": "HLS C", "golden": "Reference"}


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for blk in iter(lambda: f.read(1 << 20), b""):
            h.update(blk)
    return h.hexdigest()


def load(name):
    p = os.path.join(D, name)
    c = sqlite3.connect("file:%s?mode=ro&immutable=1" % p, uri=True)
    c.row_factory = sqlite3.Row
    rows = {(r["csv_source"], r["task_id"]): dict(r) for r in c.execute("select * from results")}
    reps = list(c.execute("select * from repairs"))
    return rows, reps, sha(p)


def ir(s):
    for k in IRS:
        if k in s:
            return k
    if "golden" in s:
        return "golden"
    raise ValueError(s)


b, reps, sb = load("eval_base_ice40.db")
h, _, sh = load("eval_harness_ice40.db")
e, _, se = load("eval_harness_ecp5.db")
llm = [k for k in b if ir(k[0]) != "golden"]

# ---- gate: the stores must reproduce the published totals --------------------------------
sim = sum(1 for k in llm if b[k]["sim_pass"] == 1)
bare = sum(1 for k in llm if b[k]["fpga_pass"] == 1)
harn = sum(1 for k in llm if h[k]["fpga_pass"] == 1)
ecp5 = sum(1 for k in llm if e[k]["fpga_pass"] == 1)
fails = collections.Counter(r["fpga_fail_kind"] for r in b.values() if r["fpga_pass"] == 0)
assert (sim, bare, harn, ecp5) == (1827, 1581, 1782, 1784), (sim, bare, harn, ecp5)
assert sum(fails.values()) == 283 and fails["io_exhaustion"] == 233, fails
assert sum(1 for r in b.values() if r["fpga_pass"] == 1) == 1739

out = {"source": {"eval_base_ice40.db": sb, "eval_harness_ice40.db": sh, "eval_harness_ecp5.db": se},
       "names": NAMES, "irs": IRS}

# ---- HLS C place-and-route, re-measured (tools/rerun_fpga.py) ------------------------------
# The original flow synthesized Bambu's library module `constant_value` as the top of every HLS
# design, and 15 designs also lacked Bambu's array.mem.  The re-run uses Bambu's real top.
# Control: 309 Claude Verilog/VHDL designs re-run the same way reproduce the original outcome one
# for one on both targets.  Everything below is computed AFTER this correction.
FIG = os.path.join(D, "hls_rerun")
hr = json.load(open(os.path.join(FIG, "hls_rerun_harness.json")))
hb = json.load(open(os.path.join(FIG, "hls_rerun_bare.json")))
he = json.load(open(os.path.join(FIG, "hls_rerun_ecp5.json")))
for name in ("rerun_control.json", "rerun_control_ecp5.json"):
    ctl = json.load(open(os.path.join(FIG, name)))
    assert len(ctl) == 309 and all(bool(x["orig_pass"]) == x["pass"] for x in ctl), name
hls_keys = sorted(k for k in llm if ir(k[0]) == "bambu_c" and b[k]["sim_pass"] == 1)
for rr in (hr, hb, he):
    assert sorted((x["csv"], x["task"]) for x in rr) == hls_keys
assert all("sb_io" in x["msg"] for x in hb)
out["hls_rerun"] = {"simulating": len(hr), "harness_pass": sum(1 for x in hr if x["pass"]),
                    "ecp5_pass": sum(1 for x in he if x["pass"]),
                    "bare_pass": sum(1 for x in hb if x["pass"]), "bram": sum(1 for x in hr if x["bram"]),
                    "median_lut": statistics.median(x["lut"] for x in hr),
                    "min_pins": min(x["pins"] for x in hr), "max_pins": max(x["pins"] for x in hr),
                    "control_agree": 309,
                    "recorded": {"bare_pass": sum(1 for k in hls_keys if b[k]["fpga_pass"] == 1),
                                 "harness_pass": sum(1 for k in hls_keys if h[k]["fpga_pass"] == 1),
                                 "ecp5_pass": sum(1 for k in hls_keys if e[k]["fpga_pass"] == 1)}}
assert out["hls_rerun"]["recorded"] == {"bare_pass": 18, "harness_pass": 18, "ecp5_pass": 18}
for x in hb:
    b[(x["csv"], x["task"])].update(fpga_pass=0, fpga_fail_kind="io_exhaustion")
for x in hr:
    h[(x["csv"], x["task"])].update(fpga_pass=1 if x["pass"] else 0, fpga_fail_kind=None, orig_pin_count=x["pins"],
                                    dut_lut=x["lut"], dut_ff=x["ff"], dut_carry=x["carry"], dut_bram=x["bram"],
                                    dut_dsp=x["dsp"], fmax_constrained_mhz=None)
for x in he:
    e[(x["csv"], x["task"])].update(fpga_pass=1 if x["pass"] else 0, fpga_fail_kind=None)
fails = collections.Counter(r["fpga_fail_kind"] for r in b.values() if r["fpga_pass"] == 0)

# ---- headline numbers (corrected) ---------------------------------------------------------
gold = [k for k in b if ir(k[0]) == "golden"]
hfail = collections.Counter(r["fpga_fail_kind"] for r in h.values() if r["fpga_pass"] == 0)
out["headline"] = {
    "llm_sim": sim,
    "llm_bare": sum(1 for k in llm if b[k]["fpga_pass"] == 1),
    "llm_harness": sum(1 for k in llm if h[k]["fpga_pass"] == 1),
    "llm_ecp5": sum(1 for k in llm if e[k]["fpga_pass"] == 1),
    "ref_n": len(gold),
    "ref_bare": sum(1 for k in gold if b[k]["fpga_pass"] == 1),
    "ref_harness": sum(1 for k in gold if h[k]["fpga_pass"] == 1),
    "ref_ecp5": sum(1 for k in gold if e[k]["fpga_pass"] == 1),
    "bare_failures": sum(fails.values()), "harness_failures": sum(hfail.values()),
    "harness_timing": hfail["timing_fail"],
    "placed_bare": sum(1 for r in b.values() if r["fpga_pass"] == 1)}
assert (out["headline"]["llm_harness"], out["headline"]["bare_failures"]) == (1797, 301)

# ---- per-IR place-and-route of simulating designs, bare and harnessed ---------------------
out["passthrough"] = {}
for I in IRS + ["golden"]:
    ks = [k for k in b if ir(k[0]) == I and b[k]["sim_pass"] == 1]
    out["passthrough"][I] = [len(ks), sum(1 for k in ks if b[k]["fpga_pass"] == 1), sum(1 for k in ks if h[k]["fpga_pass"] == 1)]

wide = collections.defaultdict(int)                     # tasks whose own ports exceed the package (HLS excluded)
for k, r in b.items():
    if r["fpga_fail_kind"] == "io_exhaustion" and ir(k[0]) != "bambu_c":
        wide[k[1]] = max(wide[k[1]], h[k]["orig_pin_count"])
out["wide_tasks"] = sorted([[p, t] for t, p in wide.items()], reverse=True)
assert len(out["wide_tasks"]) == 33

out["remaining"] = {}                                   # harnessed failures of simulating designs, by cause
for I in IRS + ["golden"]:
    c = collections.Counter(h[k]["fpga_fail_kind"] or "unwrappable" for k in b
                            if ir(k[0]) == I and b[k]["sim_pass"] == 1 and h[k]["fpga_pass"] == 0)
    out["remaining"][I] = dict(c)

# ---- hard blocks and size: every design implemented through the harness (LLM and reference)
impl = [k for k in h if h[k]["fpga_pass"] == 1]
out["hardblock"] = {"n": len(impl), "bram": sum(1 for k in impl if (h[k]["dut_bram"] or 0) > 0),
                    "bram_who": sorted("%s %s" % (ir(k[0]), k[1]) for k in impl if (h[k]["dut_bram"] or 0) > 0),
                    "dsp": sum(1 for k in impl if (h[k]["dut_dsp"] or 0) > 0),
                    "carry": sum(1 for k in impl if (h[k]["dut_carry"] or 0) > 0),
                    "over10": sum(1 for k in impl if (h[k]["dut_lut"] or 0) >= 528),
                    "median_lut": statistics.median(h[k]["dut_lut"] or 0 for k in impl),
                    "median_ff": statistics.median(h[k]["dut_ff"] or 0 for k in impl),
                    "largest": [[h[k]["dut_lut"], ir(k[0]), k[1]] for k in
                                sorted(impl, key=lambda k: -(h[k]["dut_lut"] or 0))][:6],
                    "bram_design": [[ir(k[0]), k[1], h[k]["dut_lut"], h[k]["dut_ff"]] for k in impl if (h[k]["dut_bram"] or 0) > 0]}

# ---- top-level port count against the bare iCE40 outcome ---------------------------------
edges = [1, 9, 17, 25, 33, 40, 65, 129, 257, 513, 1040]
passed = [h[k]["orig_pin_count"] for k, r in b.items() if r["fpga_pass"] == 1]
failed = [h[k]["orig_pin_count"] for k, r in b.items() if r["fpga_fail_kind"] == "io_exhaustion"]
assert None not in passed and None not in failed
assert max(passed) == 39 and min(failed) == 40           # perfect separation at the package I/O count
out["pins"] = {"edges": edges,
               "placed": [sum(edges[i] <= p < edges[i + 1] for p in passed) for i in range(10)],
               "pin_fail": [sum(edges[i] <= p < edges[i + 1] for p in failed) for i in range(10)],
               "n_placed": len(passed), "n_pin_fail": len(failed),
               "max_placed": max(passed), "min_failed": min(failed), "max_failed": max(failed)}

# ---- attributed cause of every bare iCE40 place-and-route failure ------------------------
io_tasks = collections.Counter()
io_llm = collections.Counter()                      # per task: model-IR combinations (reference excluded)
for k, r in b.items():
    if r["fpga_fail_kind"] == "io_exhaustion":
        io_tasks[k[1]] += 1
        if ir(k[0]) != "golden":
            io_llm[k[1]] += 1
out["taxonomy"] = {"total": sum(fails.values()), "pin": fails["io_exhaustion"], "latch": fails["latch_in_always_comb"],
                   "parse": fails["syntax_error"], "loop": fails["comb_loop"],
                   "other": fails["other"] + fails[None],
                   "pin_tasks": len(io_tasks), "pin_tasks_3plus": sum(1 for v in io_llm.values() if v >= 3)}
assert (out["taxonomy"]["pin"], out["taxonomy"]["latch"], out["taxonomy"]["parse"], out["taxonomy"]["loop"],
        out["taxonomy"]["other"]) == (266, 11, 9, 8, 7), out["taxonomy"]
out["taxonomy"]["pin_tasks_non_hls"] = len({k[1] for k, r in b.items() if r["fpga_fail_kind"] == "io_exhaustion" and ir(k[0]) != "bambu_c"})
assert (out["taxonomy"]["pin_tasks"], out["taxonomy"]["pin_tasks_non_hls"]) == (53, 33), out["taxonomy"]

# ---- simulation pass rate per IR and model (of designs that survive lowering) ------------
out["simrate"] = {}
for I in IRS:
    out["simrate"][I] = {}
    for m, pat in (("claude", "claude"), ("gemini", "flash"), ("gpt", "gpt")):
        ks = [k for k in llm if ir(k[0]) == I and pat in k[0].replace("gemini-3-pro-preview", "")]
        assert len(ks) == 202, (I, m, len(ks))
        low = sum(1 for k in ks if b[k]["convert_ok"])
        out["simrate"][I][m] = [sum(1 for k in ks if b[k]["sim_pass"] == 1), low]
assert out["simrate"]["verilog"]["claude"] == [177, 202] and out["simrate"]["bambu_c"]["gemini"] == [6, 196]

# ---- end-to-end attrition per IR (606 generated designs each) ----------------------------
out["funnel"] = {}
for I in IRS:
    ks = [k for k in llm if ir(k[0]) == I]
    n = len(ks)
    conv = sum(1 for k in ks if b[k]["convert_ok"])
    s = sum(1 for k in ks if b[k]["sim_pass"] == 1)
    p = sum(1 for k in ks if h[k]["fpga_pass"] == 1)
    assert n == 606 and n >= conv >= s >= p
    out["funnel"][I] = {"generated": n, "lowered": conv, "simulates": s, "fabric": p}

# ---- simulation pass rate by design category and IR (all three models) -------------------
cats = sorted({b[k]["category"] for k in llm})
out["category"] = {"cats": cats, "cells": {}}
for c in cats:
    for I in IRS:
        ks = [k for k in llm if ir(k[0]) == I and b[k]["category"] == c]
        out["category"]["cells"]["%s|%s" % (c, I)] = [sum(1 for k in ks if b[k]["sim_pass"] == 1), len(ks)]

# ---- DUT size of every design implemented through the harness ----------------------------
ok = [k for k in llm if h[k]["fpga_pass"] == 1]
lut = [h[k]["dut_lut"] for k in ok]
assert None not in lut
le = [0, 1, 5, 10, 50, 100, 528, 5281]
out["lut"] = {"edges": le, "counts": [sum(le[i] <= x < le[i + 1] for x in lut) for i in range(7)],
              "n": len(lut), "median": statistics.median(lut), "max": max(lut),
              "no_ff": sum(1 for k in ok if (h[k]["dut_ff"] or 0) == 0),
              "carry": sum(1 for k in ok if (h[k]["dut_carry"] or 0) > 0),
              "bram": sum(1 for k in ok if (h[k]["dut_bram"] or 0) > 0),
              "dsp": sum(1 for k in ok if (h[k]["dut_dsp"] or 0) > 0)}

# ---- constrained Fmax (highest closing frequency, binary search) -------------------------
fe = [0, 25, 50, 75, 100, 125, 150, 175, 200, 250]
fm = [h[k]["fmax_constrained_mhz"] for k in ok if h[k]["fmax_constrained_mhz"]]
out["fmax"] = {"edges": fe, "counts": [sum(fe[i] <= x < fe[i + 1] for x in fm) for i in range(9)], "n": len(fm),
               "per_ir": {}}
assert max(fm) < 250
for I in IRS:
    v = [h[k]["fmax_constrained_mhz"] for k in ok if ir(k[0]) == I and h[k]["fmax_constrained_mhz"]]
    if v:
        out["fmax"]["per_ir"][I] = {"n": len(v), "median": round(statistics.median(v), 1),
                                    "ge50": sum(x >= 50 for x in v), "min": round(min(v), 1)}

# ---- toolchain latency per design (simulation-passing designs) ---------------------------
out["latency"] = {}
for I in IRS:
    ks = [k for k in llm if ir(k[0]) == I and h[k]["sim_pass"] == 1]
    out["latency"][I] = {"n": len(ks),
                         "convert": round(statistics.mean(h[k]["convert_sec"] or 0 for k in ks), 2),
                         "sim": round(statistics.mean(h[k]["sim_sec"] or 0 for k in ks), 2),
                         "total": round(statistics.mean(h[k]["total_sec"] or 0 for k in ks), 2)}

# ---- LLM repair of simulation failures, counted per design -------------------------------
out["repair"] = {"calls": len(reps), "calls_ok": sum(1 for r in reps if r["success"]),
                 "tokens": sum((r["prompt_tokens"] or 0) + (r["completion_tokens"] or 0) for r in reps),
                 "api_hours": round(sum(r["api_sec"] or 0 for r in reps) / 3600, 1), "sim": {}}
for I in IRS:
    tried, fixed = set(), set()
    for r in reps:
        if r["repair_type"] == "sim" and ir(r["csv_source"]) == I:
            tried.add((r["csv_source"], r["task_id"]))
            if r["success"]:
                fixed.add((r["csv_source"], r["task_id"]))
    out["repair"]["sim"][I] = [len(fixed), len(tried)]

# ---- per task: how many of the three models pass simulation, by IR -----------------------
tasks = sorted({k[1] for k in llm})
assert len(tasks) == 202
out["agreement"] = {}
for I in IRS:
    cnt = collections.Counter()
    for k in llm:
        if ir(k[0]) == I and b[k]["sim_pass"] == 1:
            cnt[k[1]] += 1
    out["agreement"][I] = [sum(1 for t in tasks if cnt[t] == m) for m in (3, 2, 1, 0)]

json.dump(out, sys.stdout, indent=1, sort_keys=True)
print()
