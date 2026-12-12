#!/usr/bin/env python3
"""
Simulation-stage failure taxonomy, the frontend counterpart to the
place-and-route taxonomy in analyze_fpga.py.

The FPGA-side taxonomy showed that most place-and-route failures were a
benchmark packaging artifact. The frontend is where the representation
bottleneck actually lives, so the same attribution is applied there: each
simulation failure is traced to the diagnostic that produced it, which
separates failures that more training data would fix from failures rooted in
the IR's lowering step or its toolchain.

Categories
  functional_mismatch  design compiles and runs, produces wrong values
                       -> LLM competence; scaling and better data help
  interface_mismatch   the *testbench* does not compile against the lowered
                       Verilog, i.e. lowering renamed or restructured the
                       ports -> IR-specific, LLM-independent
  design_compile       the design itself does not compile after lowering
                       -> IR competence (the model wrote invalid code)
  timeout              simulation did not terminate
  no_verdict           ran to completion without emitting a pass/fail marker

Usage:  python analyze_sim_failures.py [--db eval.db] [--latex]
"""

import argparse
import re
import sqlite3
from collections import defaultdict

from analyze_fpga import classify_source, IR_ORDER, IR_LABEL

CATS = ["functional_mismatch", "interface_mismatch", "design_compile",
        "timeout", "no_verdict"]

CAT_LABEL = {
    "functional_mismatch": "Wrong output (design runs, values differ)",
    "interface_mismatch":  "Testbench will not bind to lowered ports",
    "design_compile":      "Lowered design does not compile",
    "timeout":             "Simulation did not terminate",
    "no_verdict":          "No pass/fail marker emitted",
}

# What each category implies about where an intervention has to act.
CAT_LEVER = {
    "functional_mismatch": "model",
    "interface_mismatch":  "lowering",
    "design_compile":      "model",
    "timeout":             "model",
    "no_verdict":          "harness",
}


def classify(detail: str) -> str:
    d = (detail or "").lower()
    if not d:
        return "no_verdict"
    if "timeout" in d:
        return "timeout"
    # Order matters: a compile error names the file that failed to compile.
    if "compile error" in d or "syntax error" in d:
        # tb.v failing to compile means the adapted testbench could not bind to
        # the lowered module's ports; design.v failing means the design itself
        # is invalid.
        if re.search(r"/tb\.v:", d):
            return "interface_mismatch"
        if re.search(r"/design\.v:", d):
            return "design_compile"
        return "design_compile"
    if "mismatch" in d or "output contains 'fail'" in d or d.startswith("simulation failed"):
        return "functional_mismatch"
    return "no_verdict"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--db", default="eval.db")
    ap.add_argument("--latex", action="store_true")
    a = ap.parse_args()

    con = sqlite3.connect(a.db)
    con.row_factory = sqlite3.Row
    per_ir = defaultdict(lambda: defaultdict(int))
    for r in con.execute(
            "SELECT csv_source, sim_detail FROM results WHERE sim_pass=0"):
        ir, _ = classify_source(r["csv_source"])
        per_ir[ir][classify(r["sim_detail"])] += 1

    irs = [i for i in IR_ORDER if i in per_ir]
    print(f"\n== Simulation failure taxonomy ==")
    hdr = f"{'IR':10s} {'N':>5s} " + " ".join(f"{c[:9]:>10s}" for c in CATS)
    print(hdr)
    print("-" * len(hdr))
    for ir in irs:
        tot = sum(per_ir[ir].values())
        cells = " ".join(f"{100*per_ir[ir][c]/tot:9.0f}%" if tot else "    --"
                         for c in CATS)
        print(f"{IR_LABEL.get(ir, ir):10s} {tot:5d} {cells}")

    if a.latex:
        print("\n% --- LaTeX ---")
        print("\\begin{tabular}{@{}lr" + "r" * len(CATS) + "@{}}")
        print("\\toprule")
        print("\\textbf{IR} & \\textbf{N} & " +
              " & ".join("\\textbf{" + CAT_LABEL[c].split("(")[0].strip() + "}"
                         for c in CATS) + " \\\\")
        print("\\midrule")
        for ir in irs:
            tot = sum(per_ir[ir].values())
            cells = " & ".join(f"{100*per_ir[ir][c]/tot:.0f}" if tot else "--"
                               for c in CATS)
            print(f"{IR_LABEL.get(ir, ir)} & {tot} & {cells} \\\\")
        print("\\bottomrule\n\\end{tabular}")


if __name__ == "__main__":
    main()
