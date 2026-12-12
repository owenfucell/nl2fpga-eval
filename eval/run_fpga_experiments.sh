#!/bin/bash
# FPGA-side re-evaluation for the FPT submission.
#
# Three configurations, each on its own copy of the base DB so simulation
# verdicts and repaired Verilog are reused and only phase 3 re-runs:
#
#   A  bare      iCE40   -- reproduces the original methodology with clean
#                          per-configuration logs, so FPGA failures can be
#                          attributed (io_exhaustion vs. real design defects)
#   B  harness   iCE40   -- 5-pin scan harness: measures synthesizability
#                          instead of top-level port count; binary-searches the
#                          highest closing frequency
#   C  harness   ECP5    -- same, on the large device
#
# Usage: ./run_fpga_experiments.sh [jobs]
set -u

JOBS="${1:-48}"
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE" || exit 1

CSVS=(../data/generations/*.csv ../bench/golden_eval.csv)
RUNNER=(python eval_and_repair.py)

run_config() {
    local name="$1"; shift
    local db="eval_${name}.db"
    local log="exp_${name}.log"

    if [ ! -f eval.db ]; then
        echo "eval.db not found; nothing to branch from." >&2
        return 1
    fi
    echo "=== ${name} -> ${db} (jobs=${JOBS}) ==="
    cp -f eval.db "$db"
    rm -f "${db}-wal" "${db}-shm"

    "${RUNNER[@]}" "${CSVS[@]}" \
        --fpga-only --no-repair --jobs "$JOBS" --db "$db" "$@" \
        > "$log" 2>&1
    echo "  rc=$? log=${log}"
    grep -E "^  Final:" "$log" | tail -20
}

run_config base_ice40                    --fpga-target ice40
run_config harness_ice40 --io-harness    --fpga-target ice40 --fmax-search
run_config harness_ecp5  --io-harness    --fpga-target ecp5  --fmax-search

echo
echo "All configurations complete. Analyse with:  python ../analysis/analyze_fpga.py --base eval_base_ice40.db --harness eval_harness_ice40.db --ecp5 eval_harness_ecp5.db"
