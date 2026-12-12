#!/usr/bin/env python3
"""
Analysis for the FPT submission: produces the three tables the revision needs.

  T1  FPGA failure taxonomy under the bare flow -- how much of the reported
      "FPGA pass rate" was actually the benchmark's top-level port count
      exceeding the package pin budget.
  T2  Pass rates bare vs. harnessed, per IR and model.
  T3  Hard-block inference and constrained timing closure per IR.

Usage:
    python analyze_fpga.py [--base eval_base_ice40.db]
                           [--harness eval_harness_ice40.db]
                           [--ecp5 eval_harness_ecp5.db]
                           [--latex]
"""

import argparse
import json
import os
import re
import sqlite3
from collections import defaultdict

IR_ORDER = ["verilog", "vhdl", "chisel", "bluespec", "pymtl3", "bambu_c"]
IR_LABEL = {"verilog": "Verilog", "vhdl": "VHDL", "chisel": "Chisel",
            "bluespec": "Bluespec", "pymtl3": "PyMTL3", "bambu_c": "HLS C"}
MODEL_LABEL = {"anthropic_claude-sonnet-4.6": "Claude 4.6",
               "google_gemini-3-flash-preview": "Gemini 3 Flash",
               "openai_gpt-5.4": "GPT-5.4",
               "claudesonnet46": "Claude 4.6",
               "gemini3flashpreview": "Gemini 3 Flash",
               "gpt54": "GPT-5.4"}

FAIL_LABEL = {
    "io_exhaustion":       "Top-level ports exceed package pins",
    "logic_exhaustion":    "Logic capacity exceeded",
    "bram_exhaustion":     "BRAM capacity exceeded",
    "dsp_exhaustion":      "DSP capacity exceeded",
    "routing_congestion":  "Routing failed",
    "comb_loop":           "Combinational loop",
    "timing_fail":         "Timing not met",
    "latch_in_always_comb": "Latch inferred in always\\_comb",
    "multiple_drivers":    "Multiple drivers",
    "syntax_error":        "Source did not parse (extraction artifact)",
    "unresolved_module":   "Unresolved module reference",
    "other":               "Other tool error",
    "unknown":             "Unclassified",
}


def classify_source(csv_source: str) -> tuple[str, str]:
    """(ir, model) from an inference CSV filename."""
    stem = os.path.splitext(csv_source)[0]
    if stem == "golden_eval":
        return "golden", "reference"
    m = re.match(r"^(claudesonnet46|gemini3flashpreview|gpt54)_iter1_(\w+)$", stem)
    if m:
        return m.group(2), MODEL_LABEL.get(m.group(1), m.group(1))
    m = re.match(r"^.*?_(" + "|".join(IR_ORDER) + r")__(.+)$", stem)
    if m:
        return m.group(1), MODEL_LABEL.get(m.group(2), m.group(2))
    return "unknown", "unknown"


def load(db_path: str) -> list[dict]:
    if not os.path.exists(db_path):
        return []
    con = sqlite3.connect(db_path)
    con.row_factory = sqlite3.Row
    rows = [dict(r) for r in con.execute("SELECT * FROM results")]
    for r in rows:
        r["ir"], r["model"] = classify_source(r["csv_source"])
        npnr = r.get("nextpnr_metrics")
        r["npnr"] = json.loads(npnr) if npnr else {}
    return rows


def _pct(n, d):
    return f"{100*n/d:.1f}" if d else "--"


# ── T1: failure taxonomy ─────────────────────────────────────────────────────

def table_failures(base, harness, latex=False):
    def tally(rows):
        c = defaultdict(int)
        for r in rows:
            if r.get("fpga_pass") == 0:
                c[r.get("fpga_fail_kind") or "unknown"] += 1
        return c

    cb, ch = tally(base), tally(harness)
    tb, th = sum(cb.values()), sum(ch.values())

    print("\n== T1. FPGA failure taxonomy (iCE40UP5K) ==")
    print(f"{'Cause':46s} {'bare':>12s} {'harnessed':>12s}")
    print("-" * 72)
    for kind in sorted(set(cb) | set(ch), key=lambda k: -cb.get(k, 0)):
        print(f"{FAIL_LABEL.get(kind, kind):46s} "
              f"{cb.get(kind,0):5d} ({_pct(cb.get(kind,0), tb):>4s}%) "
              f"{ch.get(kind,0):5d} ({_pct(ch.get(kind,0), th):>4s}%)")
    print("-" * 72)
    print(f"{'Total failures':46s} {tb:5d}         {th:5d}")

    if latex:
        print("\n% --- LaTeX ---")
        print("\\begin{tabular}{lrr}\n\\toprule")
        print("Failure cause & Bare & Harnessed \\\\\n\\midrule")
        for kind in sorted(set(cb) | set(ch), key=lambda k: -cb.get(k, 0)):
            print(f"{FAIL_LABEL.get(kind, kind)} & "
                  f"{cb.get(kind,0)} ({_pct(cb.get(kind,0), tb)}\\%) & "
                  f"{ch.get(kind,0)} ({_pct(ch.get(kind,0), th)}\\%) \\\\")
        print("\\midrule")
        print(f"Total & {tb} & {th} \\\\\n\\bottomrule\n\\end{{tabular}}")


# ── T2: pass rate, bare vs harnessed ─────────────────────────────────────────

def table_passrates(base, harness, ecp5, latex=False):
    def agg(rows):
        d = defaultdict(lambda: [0, 0])
        for r in rows:
            if r.get("fpga_pass") is None:
                continue
            k = (r["ir"], r["model"])
            d[k][1] += 1
            d[k][0] += 1 if r["fpga_pass"] else 0
        return d

    ab, ah, ae = agg(base), agg(harness), agg(ecp5)
    keys = sorted(set(ab) | set(ah),
                  key=lambda k: (IR_ORDER.index(k[0]) if k[0] in IR_ORDER else 99, k[1]))

    print("\n== T2. Conditional FPGA pass rate (of simulation-passing designs) ==")
    print(f"{'IR':10s} {'Model':16s} {'bare iCE40':>16s} {'harnessed iCE40':>18s} "
          f"{'harnessed ECP5':>18s}")
    print("-" * 84)
    for k in keys:
        b, h, e = ab.get(k, [0, 0]), ah.get(k, [0, 0]), ae.get(k, [0, 0])
        print(f"{IR_LABEL.get(k[0], k[0]):10s} {k[1]:16s} "
              f"{b[0]:4d}/{b[1]:<4d} ({_pct(*b):>5s}%) "
              f"{h[0]:4d}/{h[1]:<4d} ({_pct(*h):>5s}%) "
              f"{e[0]:4d}/{e[1]:<4d} ({_pct(*e):>5s}%)")

    tb = [sum(v[0] for v in ab.values()), sum(v[1] for v in ab.values())]
    th = [sum(v[0] for v in ah.values()), sum(v[1] for v in ah.values())]
    te = [sum(v[0] for v in ae.values()), sum(v[1] for v in ae.values())]
    print("-" * 84)
    print(f"{'TOTAL':27s} {tb[0]:4d}/{tb[1]:<4d} ({_pct(*tb):>5s}%) "
          f"{th[0]:4d}/{th[1]:<4d} ({_pct(*th):>5s}%) "
          f"{te[0]:4d}/{te[1]:<4d} ({_pct(*te):>5s}%)")


# ── T3: hard-block inference + timing closure ────────────────────────────────

def table_resources(harness, latex=False):
    d = defaultdict(lambda: {"n": 0, "lut": [], "ff": [], "carry": 0,
                             "bram": 0, "dsp": 0, "fmax": [], "pins": []})
    for r in harness:
        if not r.get("fpga_pass"):
            continue
        e = d[r["ir"]]
        e["n"] += 1
        for key, col in (("lut", "dut_lut"), ("ff", "dut_ff")):
            if r.get(col) is not None:
                e[key].append(r[col])
        for key, col in (("carry", "dut_carry"), ("bram", "dut_bram"),
                         ("dsp", "dut_dsp")):
            if (r.get(col) or 0) > 0:
                e[key] += 1
        # Achieved (continuous) figure, not the quantized search leaf in
        # fmax_closing_constraint_mhz -- see test_synth._fmax_binary_search.
        if r.get("fmax_constrained_mhz"):
            e["fmax"].append(r["fmax_constrained_mhz"])
        if r.get("orig_pin_count"):
            e["pins"].append(r["orig_pin_count"])

    def med(xs):
        if not xs:
            return "--"
        s = sorted(xs)
        return f"{s[len(s)//2]:.0f}"

    print("\n== T3. DUT resources (harness excluded) and constrained timing ==")
    print(f"{'IR':10s} {'n':>5s} {'LUT med':>8s} {'FF med':>7s} {'carry':>7s} "
          f"{'BRAM':>6s} {'DSP':>5s} {'Fmax med':>9s} {'>=50MHz':>8s} {'pins med':>9s}")
    print("-" * 84)
    order = [i for i in IR_ORDER if i in d] + [k for k in d if k not in IR_ORDER]
    for ir in order:
        e = d[ir]
        n = e["n"]
        closed = sum(1 for f in e["fmax"] if f >= 50)
        print(f"{IR_LABEL.get(ir, ir):10s} {n:5d} {med(e['lut']):>8s} "
              f"{med(e['ff']):>7s} {_pct(e['carry'], n):>6s}% "
              f"{e['bram']:6d} {e['dsp']:5d} {med(e['fmax']):>9s} "
              f"{_pct(closed, len(e['fmax'])):>7s}% {med(e['pins']):>9s}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--base", default="eval_base_ice40.db")
    ap.add_argument("--harness", default="eval_harness_ice40.db")
    ap.add_argument("--ecp5", default="eval_harness_ecp5.db")
    ap.add_argument("--latex", action="store_true")
    a = ap.parse_args()

    base, harness, ecp5 = load(a.base), load(a.harness), load(a.ecp5)
    for name, rows in (("base", base), ("harness", harness), ("ecp5", ecp5)):
        print(f"{name:8s}: {len(rows)} rows")

    if base or harness:
        table_failures(base, harness, a.latex)
        table_passrates(base, harness, ecp5, a.latex)
    if harness:
        table_resources(harness, a.latex)


if __name__ == "__main__":
    main()
