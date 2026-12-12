"""
Generate golden model CSV for CTS evaluation baseline.

Loads VerilogEval (+ optionally local RTLLM) ground-truth designs,
runs iverilog simulation AND Yosys synthesis to filter to designs that:
  - pass simulation
  - pass basic Yosys synthesis (synth_ok)
Outputs a CSV compatible with test_synth.py (task_id + extracted_design).

Usage:
    python gen_golden.py --output golden_eval.csv
    python gen_golden.py --output golden_eval.csv --rtllm ./RTLLM
"""

import argparse
import os
import re
import subprocess
import tempfile

import pandas as pd
from datasets import load_dataset
from tqdm import tqdm

IVERILOG = "iverilog"
YOSYS    = "~/yosys-install/bin/yosys"


def assemble_ve_code(prompt: str, solution: str) -> str:
    """Stitch VerilogEval prompt header + canonical solution."""
    header_match = re.search(r"(module\s+\w+[^;]*;)", prompt, re.DOTALL)
    if header_match:
        return header_match.group(1) + "\n" + solution
    return solution


def check_simulation(gold_code: str, tb_code: str) -> bool:
    """Run iverilog + vvp simulation; return True if design passes."""
    if not tb_code:
        return False
    with tempfile.TemporaryDirectory() as tmp:
        design_v = os.path.join(tmp, "design.v")
        tb_v     = os.path.join(tmp, "tb.v")
        out_vvp  = os.path.join(tmp, "sim.vvp")

        with open(design_v, "w") as f:
            f.write(gold_code)

        iv = subprocess.run(
            [IVERILOG, "-g2012", "-t", "null", design_v],
            capture_output=True, text=True,
        )
        if iv.returncode != 0:
            return False

        with open(tb_v, "w") as f:
            f.write(tb_code)

        comp = subprocess.run(
            [IVERILOG, "-g2012", "-o", out_vvp, design_v, tb_v],
            capture_output=True, text=True,
        )
        if comp.returncode != 0:
            return False

        try:
            run = subprocess.run(
                ["vvp", out_vvp], capture_output=True, text=True, timeout=5,
            )
            out = (run.stdout + run.stderr).lower()
            if "fail" in out:
                return False
            if any(k in out for k in ("mismatched samples is 0", "no mismatches",
                                       "your design passed", "pass")):
                return True
        except subprocess.TimeoutExpired:
            pass
    return False


def check_synthesis(gold_code: str, source: str, work_dir: str, task_id: str) -> bool:
    """Run Yosys synthesis; return True if synthesis succeeds."""
    v_file = os.path.join(work_dir, f"{task_id}.v")
    with open(v_file, "w") as f:
        f.write(gold_code)

    if source == "VerilogEval":
        top = "top_module"
    else:
        m = re.search(r"module\s+(\w+)", gold_code)
        top = m.group(1) if m else "top"

    yosys_script = f"""
        read_verilog -sv {v_file};
        hierarchy -check -top {top};
        proc; opt; flatten; opt;
        synth -noalumacc -top {top};
        abc -g gates -dff -script +strash;map;print_stats;
        stat;
    """
    ys = subprocess.run(
        [YOSYS, "-p", yosys_script],
        capture_output=True, text=True,
    )
    return ys.returncode == 0


def build_verilogeval(rows: list):
    print("Loading VerilogEval...")
    ds = load_dataset("dakies/nvlabs-verilogeval", split="test")
    for item in ds:
        gold = assemble_ve_code(item["prompt"], item["canonical_solution"])
        rows.append({
            "task_id":   f"VE_{item['task_id']}",
            "source":    "VerilogEval",
            "gold_code": gold,
            "testbench": item["test"],
        })
    print(f"  VerilogEval: {len([r for r in rows if r['source']=='VerilogEval'])} items")


def build_rtllm(rows: list, rtllm_path: str):
    if not os.path.isdir(rtllm_path):
        print(f"RTLLM path not found: {rtllm_path}, skipping.")
        return
    print(f"Loading RTLLM from {rtllm_path}...")
    count = 0
    for root, _, files in os.walk(rtllm_path):
        if "design_description.txt" not in files:
            continue
        folder   = os.path.basename(root)
        design_p = os.path.join(root, f"verified_{folder}.v")
        tb_p     = os.path.join(root, "testbench.v")
        if not os.path.exists(design_p):
            continue
        try:
            with open(design_p, encoding="utf-8", errors="ignore") as f:
                gold = f.read()
            gold = re.sub(r"\bmodule\s+\w+", f"module {folder}", gold, count=1)
            tb = open(tb_p, encoding="utf-8", errors="ignore").read() if os.path.exists(tb_p) else ""
            rows.append({
                "task_id":   f"RTL_{folder}",
                "source":    "RTLLM",
                "gold_code": gold,
                "testbench": tb,
            })
            count += 1
        except Exception as e:
            print(f"  Error reading {folder}: {e}")
    print(f"  RTLLM: {count} items")


def main():
    parser = argparse.ArgumentParser(description="Generate golden model CSV for CTS baseline")
    parser.add_argument("--output",   default="golden_eval.csv")
    parser.add_argument("--rtllm",    default=None,  help="Path to local RTLLM repo (optional)")
    parser.add_argument("--workdir",  default="/tmp/gen_golden_work", help="Temp dir for Yosys .v files")
    parser.add_argument("--no-sim-filter",   action="store_true", help="Skip simulation filter")
    parser.add_argument("--no-synth-filter", action="store_true", help="Skip synthesis filter")
    args = parser.parse_args()

    os.makedirs(args.workdir, exist_ok=True)

    rows = []
    build_verilogeval(rows)
    if args.rtllm:
        build_rtllm(rows, args.rtllm)

    print(f"\nTotal before filtering: {len(rows)}")

    passed = []
    for row in tqdm(rows, desc="Filtering"):
        sim_ok   = True
        synth_ok = True

        if not args.no_sim_filter:
            sim_ok = check_simulation(row["gold_code"], row["testbench"])

        if sim_ok and not args.no_synth_filter:
            synth_ok = check_synthesis(row["gold_code"], row["source"], args.workdir, row["task_id"])

        if sim_ok and synth_ok:
            passed.append(row)

    print(f"Passed (sim + synth): {len(passed)}/{len(rows)}")

    out_rows = [
        {"task_id": r["task_id"], "source": r["source"], "extracted_design": r["gold_code"]}
        for r in passed
    ]

    os.makedirs(os.path.dirname(os.path.abspath(args.output)), exist_ok=True)
    pd.DataFrame(out_rows).to_csv(args.output, index=False)
    print(f"Saved {len(out_rows)} golden designs to {args.output}")

    by_source = pd.DataFrame(out_rows).groupby("source").size()
    print(by_source.to_string())


if __name__ == "__main__":
    main()
