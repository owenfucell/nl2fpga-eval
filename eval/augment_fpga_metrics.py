"""
Augment existing FPGA result CSVs with detailed NextPNR resource metrics.

Reads each row's manifest_path to find the build dir, then parses the
NextPNR apr.log for LC breakdown, device utilisation, and timing.

Usage:
    python augment_fpga_metrics.py cts_results/claudesonnet46_iter1_verilog_fpga.csv
    python augment_fpga_metrics.py cts_results/*_fpga.csv
"""

import csv
import glob
import os
import sys

# Reuse the parser from test_synth
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from test_synth import parse_nextpnr_log


def augment_csv(csv_path: str):
    with open(csv_path, newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))

    if not rows:
        print(f"  {csv_path}: empty, skipping")
        return

    augmented = 0
    for row in rows:
        manifest = row.get("manifest_path", "")
        top = row.get("top_module", "")
        if not manifest or not top:
            continue
        # build_dir is 3 levels up from manifest: build/<top>/job0/<top>.pkg.json
        build_dir = os.path.dirname(os.path.dirname(os.path.dirname(manifest)))
        npnr = parse_nextpnr_log(build_dir, top)
        if npnr:
            row.update(npnr)
            augmented += 1

    # Collect all fieldnames (original + new)
    all_keys = set()
    for row in rows:
        all_keys.update(row.keys())

    # Preserve original column order, append new ones sorted
    with open(csv_path, newline="", encoding="utf-8") as f:
        original_fields = csv.DictReader(f).fieldnames or []
    new_fields = sorted(all_keys - set(original_fields))
    fieldnames = original_fields + new_fields

    with open(csv_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)

    print(f"  {os.path.basename(csv_path)}: augmented {augmented}/{len(rows)} rows, +{len(new_fields)} columns")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python augment_fpga_metrics.py <fpga_csv> [...]")
        sys.exit(1)

    files = []
    for pattern in sys.argv[1:]:
        files.extend(glob.glob(pattern))

    for f in sorted(set(files)):
        augment_csv(f)
