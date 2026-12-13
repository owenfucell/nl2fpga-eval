# From Natural Language to FPGA: evaluation code and records

> **Erratum (2026-12-12).** The paper's simulation results are not valid as published. The simulation verdict accepted runs with mismatches; the testbenches an LLM rewrote for VHDL, Chisel, Bluespec and HLS C are not a valid test (for HLS C, none of them tested the generated design); and LLM repairs, including an FPGA repair that was never re-simulated, overwrote the designs. Everything has been re-scored strictly against the benchmarks' own testbenches, on every first attempt, and every FPGA configuration was re-run on the designs that pass. **See [ERRATUM.md](ERRATUM.md)** for the corrected tables and every affected sentence. The original records are unchanged in `data/results/`; the re-score is in `data/results/strict_rescore/`.

This repository holds the code and the full records behind *From Natural Language to FPGA: What Current Evaluations of LLM-Generated Hardware Actually Measure* (FPT 2026, special session).

Three LLMs (Gemini 3 Flash, Claude Sonnet 4.6, GPT-5.4) write designs for 202 tasks from VerilogEval and RTLLM in six input languages: Verilog, VHDL, Chisel, PyMTL3, Bluespec and C for Bambu HLS. That gives 3,636 generated designs. Each design is lowered to Verilog, checked against the task's testbench with Icarus Verilog, and placed and routed with Yosys and NextPNR. The place-and-route step runs in three configurations:

| configuration | device | top-level I/O | records |
|---|---|---|---|
| bare | iCE40UP5K, SG48 | the design's own ports, as benchmarks run it | `data/results/eval_base_ice40.db` |
| harness | iCE40UP5K, SG48 | a fixed 5-pin scan harness around the design | `data/results/eval_harness_ice40.db` |
| harness | ECP5-85K, CABGA381 | the same harness | `data/results/eval_harness_ecp5.db` |

The bare configuration is what a pass/fail FPGA benchmark measures. The harness removes the package pin budget from the question, so the difference between the two attributes each failure either to the design or to its port count.

## Headline numbers

From the strict re-score (`analysis/strict_tables.py`, which writes `data/results/strict_rescore/TABLES.md`):

- 1,999 of the 3,636 first attempts pass the benchmark's own testbench strictly. By language: Verilog 77.4%, Chisel 76.6%, VHDL 75.5%, PyMTL3 67.6%, Bluespec 59.1%, HLS C 54.2% (of the designs that lower). The paper reported 1,827, with HLS C at 3%–10%.
- Of these 1,999, 1,420 (71.0%) place and route bare on the iCE40, 1,977 (98.9%) through the harness on the iCE40, and 1,986 (99.3%) through the harness on the ECP5. All 328 HLS C designs fail bare, on the pin budget.
- 591 of the 615 bare failures (LLM plus reference, 96.1%) are designs whose ports exceed the package's 39 usable I/O.
- Through the harness, none of the 2,158 designs that place (LLM plus reference) uses a block RAM or a DSP block.
- Reference solutions: 193 of 195 pass (the other 2 tasks' testbenches do not observe the output); 157, 181 and 182 of them place in the three configurations.

The numbers as published, with the HLS C FPGA fix of the erratum's Part B, are recomputed from the original records by `analysis/paper_numbers.py`.

## Layout

```
bench/
  verilogeval/          VerilogEval testbenches (MIT, NVIDIA; see LICENSE there)
  rtllm/                RTLLM designs and testbenches (MIT; see LICENSE there)
  golden_eval.csv       reference solutions, evaluated like the generations
generation/
  rewrite_prompt.py     turns each Verilog prompt into one for the target language (OpenRouter;
                        the released prompts were written by Gemini 3 Pro)
  run_inference.py      generates the designs (OpenRouter)
data/
  generations/          the 18 generation files: one per model and language, 202 tasks each
  results/              the three SQLite stores above (original runs); hls_rerun/ (see "HLS C
                        correction"); SOURCES.md (sha256 of every copied source file)
  results/strict_rescore/   the strict re-score (see ERRATUM.md, Part A): first_attempts.json,
                        final_designs.json, recorded_passes.json, controls.json, fpga_first.json,
                        lowered.tar.xz (every lowered first attempt), tables.json, TABLES.md,
                        PREDICTIONS.md and PREDICTIONS_OUTCOME.md
eval/
  test_synth.py         lowering (GHDL, firtool/Chisel, PyMTL3, BSC, Bambu), simulation,
                        Yosys + NextPNR place-and-route, Fmax search
  io_harness.py         the 5-pin scan harness
  eval_and_repair.py    the original driver: simulation, optional LLM repair rounds, FPGA phase.
                        For VHDL, Chisel, Bluespec and HLS C it has an LLM rewrite the testbench,
                        which ERRATUM.md shows is not a valid test; it is kept to document the
                        method as run. For valid scores use analysis/rescore_first_attempts.py.
  bind.py               connects a lowered design to the benchmark's unmodified testbench
                        (port mapping, reset polarity, Bambu start/done and memory interface)
  evaldb.py             the SQLite store
  run_fpga_experiments.sh   the three FPGA configurations above
analysis/
  paper_numbers.py      every number in the paper's FPGA results and in the talk
  analyze_fpga.py       per-configuration summaries and the failure taxonomy
  analyze_sim_failures.py   simulation failure categories
  rerun_hls.py          the HLS C re-run (see below)
  hls_fmax.py           f_max of the re-run HLS C designs (pipeline's own search)
  pin_budget.py         usable package I/O, measured with NextPNR
  bind_controls.py      48 known-good and mutated designs that check bind.py and the verdict
  rescore_first_attempts.py   lowers and strictly scores every first attempt
  rescore_final_designs.py    strictly scores the archived post-repair files (needs the original
                        work directory, not released)
  rescore_recorded.py   strict verdict on the logs of the recorded passes
  fpga_new.py           places and routes the strict passes in the three configurations
  strict_tables.py      every number in the erratum's Part A
```

## Reproducing

Recompute the numbers from the records (Python 3.10+, standard library only):

```sh
python analysis/paper_numbers.py > numbers.json
```

The script first checks that the stores reproduce the recorded totals and refuses to write otherwise. It reproduces the paper's numbers (with the Part B fix), which the erratum's Part A replaces. The corrected numbers come from the re-score's records:

```sh
mkdir -p scratch && cp -r data/results/strict_rescore scratch/sr && python analysis/strict_tables.py . scratch/sr
```

To repeat the re-score itself (lowering toolchain below):

```sh
python analysis/bind_controls.py scratch/ctl
python analysis/rescore_first_attempts.py scratch/fa
python analysis/fpga_new.py bundle-first data/results/strict_rescore/first_attempts.json scratch/fa/lowered scratch/bundle
python analysis/fpga_new.py run . scratch/bundle scratch/fpga_first.json
```

Re-run the original evaluation as it was run (see the note on `eval_and_repair.py` above). This needs Icarus Verilog, Yosys and NextPNR (iCE40 and ECP5) on `PATH`, plus the lowering tools for the non-Verilog languages: GHDL, firtool and sbt for Chisel, PyMTL3, BSC for Bluespec and Bambu for HLS C. The original runs used Yosys 0.57.

```sh
cd eval
python eval_and_repair.py ../data/generations/*.csv ../bench/golden_eval.csv --no-repair --db eval.db
./run_fpga_experiments.sh 16
```

Repair rounds call an LLM through OpenRouter. They are off with `--no-repair`; otherwise pass `--api-key` or set `OPENROUTER_API_KEY`.

## HLS C correction (erratum Part B)

This correction was released before the strict re-score, and it applies to the published records. The re-score in Part A supersedes its numbers, because with a valid testbench 328 HLS C designs pass simulation, not 33.

The first FPGA runs for HLS C contained two bugs, and both are fixed in `eval/test_synth.py` in this release.

1. **Wrong top module.** Bambu's output begins with library cells. The first of them, `constant_value`, carries a `top` attribute, and the pipeline took it as the design. So the HLS C designs that "passed" had synthesized a constant. The design is the module named after the C function, which Bambu emits together with `_<fn>` and `controller_<fn>`.
2. **Missing memory init file.** Bambu's memory module defaults `MEMORY_INIT_file` to `array.mem`, and Yosys reads that default when it parses the module. The per-configuration work directories did not contain it, so 15 designs failed to synthesize. Two-port memories default to `array_a.mem` and `array_b.mem` in the same way; the fix provides each default the design names.

The stores in `data/results/` hold the original runs. `analysis/paper_numbers.py` replaces their HLS C rows with the re-run in `data/results/hls_rerun/`. That re-run placed the 33 HLS C designs that simulate with the correct top, using the Bambu outputs kept in `hls_rerun/converted/`. Its results: 33 of 33 place through the harness on both devices, 0 of 33 place bare (146 to 342 pins against 39 usable I/O), and one design (`RTL_ROM`) uses a block RAM.

As a control, the same re-run procedure was applied to 309 Claude Verilog and VHDL designs. It reproduced the original outcome for every one of them, on both devices (`rerun_control*.json`). `analysis/rerun_hls.py` repeats the HLS re-run from the kept Bambu outputs.

## License

Code: BSD 3-Clause (`LICENSE`). The benchmark material under `bench/` keeps its upstream MIT licenses.
