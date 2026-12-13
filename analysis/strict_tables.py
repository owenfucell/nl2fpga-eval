#!/usr/bin/env python3
"""Simulation results of the FPT'26 evaluation, recomputed with the strict instrument.

    python analysis/strict_tables.py . data/results/strict_rescore    # writes tables.json, TABLES.md there

Inputs (this directory): first_attempts.json (analysis/rescore_first_attempts.py: every generation
re-lowered and bound to the benchmark's own testbench) and final_designs.json
(analysis/rescore_final_designs.py: the design each run left after its repair rounds, same
instrument).  <release root>/data/results/eval_base_ice40.db supplies what the original run recorded
(sim_pass, convert_ok, category), so every corrected number is printed next to its published value.

Definitions follow tools/mkfigdata.py of the slides (which reproduces every published number):
Sim% = simulation passes / designs that reached simulation (convert_ok), per IR and model; a
"vacuous" pass (the design still passes with every output bit inverted: the testbench does not
observe the outputs) is not a pass.
"""
import collections, json, os, sqlite3, sys

ROOT = sys.argv[1]
H = os.path.abspath(sys.argv[2]) if len(sys.argv) > 2 else os.path.dirname(os.path.abspath(__file__))
IRS = ["verilog", "vhdl", "chisel", "bluespec", "pymtl3", "bambu_c"]
MODELS = (("claude", "claude"), ("gemini", "flash"), ("gpt", "gpt"))


def ir(s):
    return next((k for k in IRS if k in s), "golden")


def model(s):
    s = s.replace("gemini-3-pro-preview", "")
    return next(m for m, pat in MODELS if pat in s)


c = sqlite3.connect("file:%s?mode=ro&immutable=1" % os.path.join(ROOT, "data/results/eval_base_ice40.db"), uri=True)
c.row_factory = sqlite3.Row
db = {(r["csv_source"], r["task_id"]): dict(r) for r in c.execute("select * from results")}
llm = [k for k in db if ir(k[0]) != "golden"]
assert len(llm) == 3636
FA = {(r["csv"], r["task"]): r for r in json.load(open(os.path.join(H, "first_attempts.json")))}
FD = {(r["csv"], r["task"]): r for r in json.load(open(os.path.join(H, "final_designs.json")))}
assert all(k in FA for k in llm) and all(k in FD for k in llm), "result files incomplete"
gold = [k for k in FA if FA[k]["model"] == "golden"]


def passed(r):
    return r["status"] == "pass"


out = {"published": {}, "final": {}, "first": {}}

# ---- Table I, Sim column ------------------------------------------------------------------------
for name, src in (("published", None), ("final", FD), ("first", FA)):
    t = {}
    for I in IRS:
        t[I] = {}
        for m, _ in MODELS:
            ks = [k for k in llm if ir(k[0]) == I and model(k[0]) == m]
            assert len(ks) == 202
            if name == "first":
                low = [k for k in ks if FA[k]["status"] != "lowering failed"]
            else:
                low = [k for k in ks if db[k]["convert_ok"]]
            p = sum(1 for k in ks if db[k]["sim_pass"] == 1) if src is None else sum(1 for k in low if passed(src[k]))
            t[I][m] = [p, len(low)]
    out[name]["simrate"] = t
    out[name]["total"] = sum(v[0] for I in IRS for v in t[I].values())
assert out["published"]["simrate"]["verilog"]["claude"] == [177, 202] and out["published"]["total"] == 1827
out["golden"] = dict(collections.Counter(FA[k]["status"] for k in gold))

# ---- per-IR totals, model ratio -----------------------------------------------------------------
for name in ("published", "final", "first"):
    per, ratio = {}, {}
    for I in IRS:
        v = out[name]["simrate"][I]
        per[I] = [sum(x[0] for x in v.values()), sum(x[1] for x in v.values())]
        rates = [x[0] / x[1] for x in v.values() if x[1]]
        ratio[I] = round(max(rates) / min(rates), 2) if min(rates) > 0 else None
    out[name]["per_ir"] = per
    out[name]["model_ratio"] = ratio

# ---- status breakdown (Table II analogue: why designs fail simulation) --------------------------
def cause(r):
    s, d = r["status"], (r.get("detail") or "").lower()
    if s == "pass":
        return None
    if s == "vacuous":
        return "vacuous"
    if s in ("lowering failed", "not simulated"):
        return "not lowered"
    if s == "unbindable":
        return "bind"
    if "compile error" in d or s == "error":
        return "compile"
    if "timeout" in d:
        return "timeout"
    if "no verdict" in d or "in 0 samples" in d:
        return "no verdict"
    return "wrong"


for name, src in (("final", FD), ("first", FA)):
    tax = {}
    for I in IRS:
        cnt = collections.Counter(cause(src[k]) for k in llm if ir(k[0]) == I)
        cnt.pop(None, None)
        tax[I] = dict(cnt)
    out[name]["causes"] = tax

# ---- tasks: IR agreement, unpassable tasks, blind testbenches -----------------------------------
tasks = sorted({k[1] for k in llm})
def agreement(ok):
    any_ir = {t: {I for I in IRS if any(ok(k) for k in llm if k[1] == t and ir(k[0]) == I)} for t in tasks}
    return {"pass_all_six": sum(len(v) == 6 for v in any_ir.values()),
            "fail_all_six": sum(len(v) == 0 for v in any_ir.values())}
out["published"]["agreement_any_model"] = agreement(lambda k: db[k]["sim_pass"] == 1)
assert out["published"]["agreement_any_model"] == {"pass_all_six": 17, "fail_all_six": 10}   # as printed
out["final"]["agreement_any_model"] = agreement(lambda k: passed(FD[k]))
out["first"]["agreement_any_model"] = agreement(lambda k: passed(FA[k]))
out["vacuous_tasks"] = sorted({k[1] for k in list(FA) + list(FD)
                               if (FA.get(k) or {}).get("status") == "vacuous" or (FD.get(k) or {}).get("status") == "vacuous"})
out["golden_missing"] = sorted(set(tasks) - {k[1] for k in gold})

# ---- repairs: designs whose first attempt fails and whose final design passes -------------------
rep = {}
for I in IRS:
    ks = [k for k in llm if ir(k[0]) == I and db[k]["sim_repair_rounds"]]
    rescued = [k for k in ks if not passed(FA[k]) and passed(FD[k])]
    rep[I] = {"repaired": len(ks), "first_fails_final_passes": len(rescued),
              "final_pass_not_first": sum(1 for k in llm if ir(k[0]) == I and passed(FD[k]) and not passed(FA[k])),
              "first_pass_not_final": sum(1 for k in llm if ir(k[0]) == I and passed(FA[k]) and not passed(FD[k]))}
out["repair"] = rep

# ---- category x IR (final designs, all three models) --------------------------------------------
cats = sorted({db[k]["category"] for k in llm})
out["category"] = {c_: {I: [sum(1 for k in llm if ir(k[0]) == I and db[k]["category"] == c_ and passed(FA[k])),
                             sum(1 for k in llm if ir(k[0]) == I and db[k]["category"] == c_)] for I in IRS}
                   for c_ in cats}

# ---- Table I, FPGA columns, over the strict first-attempt passes ----------------------------------
# Every first attempt that passes strictly (and every golden reference that does) was implemented
# again with the corrected flow (analysis/fpga_new.py bundle-first + run): fpga_first.json.
CONF = ("ice40_bare", "ice40_harness", "ecp5_harness")
FF = {(x["csv"], x["task"]): x for x in json.load(open(os.path.join(H, "fpga_first.json")))}
fp = {}
for I in IRS:
    fp[I] = {}
    for m, _ in MODELS:
        ks = [k for k in llm if ir(k[0]) == I and model(k[0]) == m and passed(FA[k])]
        assert all(k in FF for k in ks)
        fp[I][m] = {conf: [sum(1 for k in ks if FF[k][conf]["flow_ok"]), len(ks)] for conf in CONF}
gks = [k for k in gold if passed(FA[k])]
fp["golden"] = {conf: [sum(1 for k in gks if FF[k][conf]["flow_ok"]), len(gks)] for conf in CONF}
fp["all_llm"] = {conf: [sum(fp[I][m][conf][0] for I in IRS for m, _ in MODELS),
                         sum(fp[I][m][conf][1] for I in IRS for m, _ in MODELS)] for conf in CONF}
fails = collections.Counter(FF[k]["ice40_bare"]["fpga_fail_kind"] for k in FF if not FF[k]["ice40_bare"]["flow_ok"] and k in FA and FA[k]["model"] != "golden")
fp["ice40_bare_fail_kinds_llm"] = dict(fails)
out["first"]["fpga"] = fp

# ---- Table IV and the hard-block paragraph, over designs placed through the iCE40 harness ---------
import statistics
def res_row(ks):
    ok = [FF[k]["ice40_harness"] for k in ks if FF[k]["ice40_harness"]["flow_ok"]]
    fm = [x["fmax_constrained_mhz"] for x in ok if x["fmax_constrained_mhz"]]
    return {"n": len(ok), "lut_med": statistics.median([x["dut_lut"] or 0 for x in ok]) if ok else None,
            "ff_med": statistics.median([x["dut_ff"] or 0 for x in ok]) if ok else None,
            "carry_pct": round(100 * sum(1 for x in ok if (x["dut_carry"] or 0) > 0) / len(ok), 1) if ok else None,
            "bram": sum(1 for x in ok if (x["dut_bram"] or 0) > 0), "dsp": sum(1 for x in ok if (x["dut_dsp"] or 0) > 0),
            "fmax_med": round(statistics.median(fm)) if fm else None, "fmax_n": len(fm)}
t4 = {"Reference": res_row(gks)}
for I in IRS:
    t4[I] = res_row([k for k in llm if ir(k[0]) == I and passed(FA[k])])
out["first"]["table4"] = t4
allp = [k for k in list(gks) + [k for k in llm if passed(FA[k])] if FF[k]["ice40_harness"]["flow_ok"]]
hp = [FF[k]["ice40_harness"] for k in allp]
out["first"]["hardblock"] = {
    "placed_ice40_harness": len(hp),
    "bram": sum(1 for x in hp if (x["dut_bram"] or 0) > 0), "dsp": sum(1 for x in hp if (x["dut_dsp"] or 0) > 0),
    "carry_pct": round(100 * sum(1 for x in hp if (x["dut_carry"] or 0) > 0) / len(hp), 1),
    "over_10pct_of_5280": sum(1 for x in hp if (x["dut_lut"] or 0) > 528),
    "lut_med": statistics.median([x["dut_lut"] or 0 for x in hp]), "ff_med": statistics.median([x["dut_ff"] or 0 for x in hp]),
    "llm_ice40_vs_ecp5_pct": [round(100 * fp["all_llm"][c_][0] / fp["all_llm"][c_][1], 1) for c_ in ("ice40_harness", "ecp5_harness")],
    "ref_ice40_vs_ecp5_pct": [round(100 * fp["golden"][c_][0] / fp["golden"][c_][1], 1) for c_ in ("ice40_harness", "ecp5_harness")],
}
nonhls = [k for k in llm if ir(k[0]) != "bambu_c" and passed(FA[k])]
out["first"]["gap"] = {
    "all_llm_bare_vs_ref": [round(100 * fp["all_llm"]["ice40_bare"][0] / fp["all_llm"]["ice40_bare"][1], 1),
                            round(100 * fp["golden"]["ice40_bare"][0] / fp["golden"]["ice40_bare"][1], 1)],
    "all_llm_harness_vs_ref": [round(100 * fp["all_llm"]["ice40_harness"][0] / fp["all_llm"]["ice40_harness"][1], 1),
                               round(100 * fp["golden"]["ice40_harness"][0] / fp["golden"]["ice40_harness"][1], 1)],
    "non_hls_llm_bare_pct": round(100 * sum(1 for k in nonhls if FF[k]["ice40_bare"]["flow_ok"]) / len(nonhls), 1),
    "non_hls_llm_harness_pct": round(100 * sum(1 for k in nonhls if FF[k]["ice40_harness"]["flow_ok"]) / len(nonhls), 1),
}

# ---- Table III: why lowered first attempts fail simulation, as % of each IR's failures ------------
t3 = {}
for I in IRS:
    cs = out["first"]["causes"][I]
    n = sum(v for k_, v in cs.items() if k_ != "not lowered")
    t3[I] = {"N": n, **{k_: round(100 * cs.get(k_, 0) / n, 1) for k_ in ("wrong", "bind", "compile", "timeout", "no verdict", "vacuous")}}
out["first"]["table3"] = t3

# ---- repair rescue, measurable only on the archived files: of the lowered first attempts that fail,
# the share whose archived (repaired) file passes.  A lower bound: a later FPGA repair may have broken
# a design the simulation repair had rescued.
out["first"]["rescue_lower_bound"] = {}
for I in IRS:
    fails = [k for k in llm if ir(k[0]) == I and FA[k]["status"] != "lowering failed" and not passed(FA[k])]
    r_ = sum(1 for k in fails if passed(FD[k]))
    out["first"]["rescue_lower_bound"][I] = [r_, len(fails), round(100 * r_ / len(fails), 1)]

# ---- Table II: attributed cause of every iCE40 failure (LLM first attempts + references, as published)
t2 = {}
for conf in ("ice40_bare", "ice40_harness"):
    ks = [k for k in llm if passed(FA[k])] + list(gks)
    t2[conf] = dict(collections.Counter(FF[k][conf]["fpga_fail_kind"] or "unclassified" for k in ks if not FF[k][conf]["flow_ok"]))
    t2[conf]["total"] = sum(1 for k in ks if not FF[k][conf]["flow_ok"])
ks = [k for k in llm if passed(FA[k]) and ir(k[0]) != "bambu_c"] + list(gks)
t2["ice40_bare_without_hls_c"] = {"io_exhaustion": sum(1 for k in ks if not FF[k]["ice40_bare"]["flow_ok"] and FF[k]["ice40_bare"]["fpga_fail_kind"] == "io_exhaustion"),
                                  "total": sum(1 for k in ks if not FF[k]["ice40_bare"]["flow_ok"])}
out["first"]["table2"] = t2

# ---- what the original repairs did, where it can be measured -------------------------------------
# Repaired code was not stored; each repair overwrote <top>.v, and the FPGA repair (after
# simulation) overwrote it again.  The archived file is therefore the design after all repairs.
simrep = [k for k in llm if db[k]["sim_repair_rounds"] and not db[k]["fpga_repair_rounds"] and db[k]["sim_pass"] == 1]
fprep = [k for k in llm if db[k]["fpga_repair_rounds"] and db[k]["fpga_pass"] == 1]
out["repairs_measurable"] = {
    "sim_repaired_recorded_pass_no_fpga_repair": len(simrep),
    "  of which archived file passes strictly": sum(1 for k in simrep if passed(FD[k])),
    "  of which first attempt failed strictly": sum(1 for k in simrep if not passed(FA[k])),
    "  rescued (first fails, repaired passes)": sum(1 for k in simrep if not passed(FA[k]) and passed(FD[k])),
    "fpga_repaired_and_counted_as_fpga_pass_iCE40_bare": len(fprep),
    "  of which post-repair file passes strictly": sum(1 for k in fprep if passed(FD[k])),
    "  of which post-repair file does not pass": sum(1 for k in fprep if not passed(FD[k])),
    "  of which first attempt passes but post-repair file does not": sum(1 for k in fprep if passed(FA[k]) and not passed(FD[k])),
}

json.dump(out, open(os.path.join(H, "tables.json"), "w"), indent=1, sort_keys=True)

# ---- markdown -----------------------------------------------------------------------------------
L = ["# Strict simulation re-score: tables", "", "Generated by strict_tables.py from first_attempts.json, "
     "final_designs.json and the released eval_base_ice40.db. Do not edit by hand.", "",
     "## Table I, Sim column (passes / designs reaching simulation)", "",
     "| IR | Model | Published | Strict, archived file (after all repairs) | Strict, first attempt |", "|---|---|---:|---:|---:|"]
for I in IRS:
    for m, _ in MODELS:
        a, b_, f = out["published"]["simrate"][I][m], out["final"]["simrate"][I][m], out["first"]["simrate"][I][m]
        L.append("| %s | %s | %d/%d (%.1f) | %d/%d (%.1f) | %d/%d (%.1f) |" % (
            I, m, a[0], a[1], 100 * a[0] / a[1], b_[0], b_[1], 100 * b_[0] / b_[1], f[0], f[1], 100 * f[0] / f[1] if f[1] else 0))
L += ["| **All LLM** | | **%d** | **%d** | **%d** |" % (out["published"]["total"], out["final"]["total"], out["first"]["total"]), "",
      "Golden references (first-attempt file): %s" % out["golden"], "",
      "## Per IR", "", "| IR | Published | Final | First | Model ratio pub / final / first |", "|---|---:|---:|---:|---|"]
for I in IRS:
    L.append("| %s | %d/%d | %d/%d | %d/%d | %s / %s / %s |" % (
        I, *out["published"]["per_ir"][I], *out["final"]["per_ir"][I], *out["first"]["per_ir"][I],
        out["published"]["model_ratio"][I], out["final"]["model_ratio"][I], out["first"]["model_ratio"][I]))
L += ["", "## Why designs do not pass (first attempts)", "", "| IR | " + " | ".join(
    ["wrong", "bind", "compile", "timeout", "no verdict", "vacuous", "not lowered"]) + " |", "|---" * 8 + "|"]
for I in IRS:
    t = out["first"]["causes"][I]
    L.append("| %s | %s |" % (I, " | ".join(str(t.get(x, 0)) for x in
                                         ["wrong", "bind", "compile", "timeout", "no verdict", "vacuous", "not lowered"])))
L += ["", "Table III form (% of each IR's simulation failures among lowered designs):", "",
      "| IR | N | wrong | bind | compile | timeout | no verdict | vacuous |", "|---|---:|---:|---:|---:|---:|---:|---:|"]
for I in IRS:
    t = out["first"]["table3"][I]
    L.append("| %s | %d | %s | %s | %s | %s | %s | %s |" % (I, t["N"], t["wrong"], t["bind"], t["compile"], t["timeout"], t["no verdict"], t["vacuous"]))
L += ["", "## Tasks", "",
      "Pass in all six IRs / fail in all six (any model): published %s; final %s; first %s" % (
          out["published"]["agreement_any_model"], out["final"]["agreement_any_model"], out["first"]["agreement_any_model"]),
      "", "Tasks whose testbench does not observe the outputs (vacuous): %s" % out["vacuous_tasks"],
      "", "Tasks without a golden design: %s" % out["golden_missing"], "", "## Repairs", "",
      "| IR | designs repaired | first fails, final passes | final passes, first does not | first passes, final does not |",
      "|---|---:|---:|---:|---:|"]
for I in IRS:
    r = out["repair"][I]
    L.append("| %s | %d | %d | %d | %d |" % (I, r["repaired"], r["first_fails_final_passes"], r["final_pass_not_first"],
                                          r["first_pass_not_final"]))
L += ["", "## Table I, FPGA columns over strict first-attempt passes (passes / simulation passes)", "",
      "| IR | Model | iCE40 bare | iCE40 harness | ECP5 harness |", "|---|---|---:|---:|---:|"]
fmt = lambda v: "%d/%d (%.1f)" % (v[0], v[1], 100 * v[0] / v[1]) if v[1] else "0/0"
for I in IRS:
    for m, _ in MODELS:
        r = out["first"]["fpga"][I][m]
        L.append("| %s | %s | %s | %s | %s |" % (I, m, fmt(r["ice40_bare"]), fmt(r["ice40_harness"]), fmt(r["ecp5_harness"])))
g, a_ = out["first"]["fpga"]["golden"], out["first"]["fpga"]["all_llm"]
L += ["| Reference | | %s | %s | %s |" % (fmt(g["ice40_bare"]), fmt(g["ice40_harness"]), fmt(g["ecp5_harness"])),
      "| **All LLM** | | %s | %s | %s |" % (fmt(a_["ice40_bare"]), fmt(a_["ice40_harness"]), fmt(a_["ecp5_harness"])),
      "", "iCE40 bare failure kinds (LLM designs): %s" % out["first"]["fpga"]["ice40_bare_fail_kinds_llm"],
      "", "Reference gap: %s" % out["first"]["gap"],
      "", "## Table IV (iCE40 harness, DUT only; f_max from the binary search, reproducible to ~3%)", "",
      "| IR | N | LUT med | FF med | carry % | BRAM/DSP | f_max med (n) |", "|---|---:|---:|---:|---:|---|---:|"]
for I in ["Reference"] + IRS:
    r = out["first"]["table4"][I]
    L.append("| %s | %d | %s | %s | %s | %d/%d | %s (%d) |" % (I, r["n"], r["lut_med"], r["ff_med"], r["carry_pct"], r["bram"], r["dsp"], r["fmax_med"], r["fmax_n"]))
L += ["", "Repair rescue on archived files, lower bound [rescued, failing first attempts, %%]: %s" % out["first"]["rescue_lower_bound"]]
L += ["", "Table II, iCE40 failures by attributed cause (LLM first attempts + references): as generated %s; through the harness %s"
      % (out["first"]["table2"]["ice40_bare"], out["first"]["table2"]["ice40_harness"]),
      "", "As generated, without HLS C: %s" % out["first"]["table2"]["ice40_bare_without_hls_c"]]
L += ["", "Hard blocks (all designs placed through the iCE40 harness): %s" % out["first"]["hardblock"],
      "", "## What the original repairs did (where measurable)", ""]
L += ["- %s: %d" % (k.strip(), v) for k, v in out["repairs_measurable"].items()]
L += ["", "## Category x IR (first attempts, passes / designs)", "", "| Category | " + " | ".join(IRS) + " |",
      "|---" * 7 + "|"]
for c_ in cats:
    L.append("| %s | %s |" % (c_, " | ".join("%d/%d" % tuple(out["category"][c_][I]) for I in IRS)))
open(os.path.join(H, "TABLES.md"), "w").write("\n".join(L) + "\n")
print("\n".join(L))
