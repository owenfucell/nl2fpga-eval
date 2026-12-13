# From Natural Language to FPGA: evaluation code and records

> **Status (2026-12-12): provisional.** A review after release found that the simulation stage also mis-scored designs: every HLS C "simulation pass" tested either a module defined inside its own adapted testbench or a Bambu constant cell, never the Bambu design; and the simulation verdict accepted a run if any output port reported "no mismatches", so designs with mismatches on another port were counted as passing. Simulation pass counts (Tables I and III) and everything conditioned on them are being re-scored with a strict check. Until that is done, treat the numbers here as historical counts, not as verified results.

This repository holds the code and the full records behind *From Natural Language to FPGA: What Current Evaluations of LLM-Generated Hardware Actually Measure* (FPT 2026, special session).

Three LLMs (Gemini 3 Flash, Claude Sonnet 4.6, GPT-5.4) write designs for 202 tasks from VerilogEval and RTLLM in six input languages: Verilog, VHDL, Chisel, PyMTL3, Bluespec and C for Bambu HLS. That gives 3,636 generated designs. Each design is lowered to Verilog, checked against the task's testbench with Icarus Verilog, and placed and routed with Yosys and NextPNR. The place-and-route step runs in three configurations:

| configuration | device | top-level I/O | records |
|---|---|---|---|
| bare | iCE40UP5K, SG48 | the design's own ports, as benchmarks run it | `data/results/eval_base_ice40.db` |
| harness | iCE40UP5K, SG48 | a fixed 5-pin scan harness around the design | `data/results/eval_harness_ice40.db` |
| harness | ECP5-85K, CABGA381 | the same harness | `data/results/eval_harness_ecp5.db` |

The bare configuration is what a pass/fail FPGA benchmark measures. The harness removes the package pin budget from the question, so the difference between the two attributes each failure either to the design or to its port count.

## Headline numbers

All of these are recomputed from the released records by `analysis/paper_numbers.py`:

- 1,827 LLM designs pass simulation. Of these, 1,563 (85.6%) place and route bare on the iCE40, 1,797 (98.4%) through the harness on the iCE40, and 1,799 (98.5%) through the harness on the ECP5.
- 301 designs that simulate fail bare place-and-route. 266 of them (88.4%) fail only because their ports exceed the package's usable I/O. The rest are latches (11), parse errors (9), combinational loops (8) and others (7).
- Over the 1,980 designs that place through the harness (LLM plus reference), one uses a block RAM and none uses a DSP block. The median design is 3 LUTs and 0 flip-flops.
- Reference solutions: 195 simulate; 158, 183 and 184 of them place in the three configurations.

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
  results/              the three SQLite stores above; hls_rerun/ (see "HLS C correction");
                        SOURCES.md (sha256 of every copied source file)
eval/
  test_synth.py         lowering (GHDL, firtool/Chisel, PyMTL3, BSC, Bambu), simulation,
                        Yosys + NextPNR place-and-route, Fmax search
  io_harness.py         the 5-pin scan harness
  eval_and_repair.py    the driver: simulation, optional LLM repair rounds, FPGA phase
  evaldb.py             the SQLite store
  run_fpga_experiments.sh   the three FPGA configurations above
analysis/
  paper_numbers.py      every number in the paper's FPGA results and in the talk
  analyze_fpga.py       per-configuration summaries and the failure taxonomy
  analyze_sim_failures.py   simulation failure categories
  rerun_hls.py          the HLS C re-run (see below)
  hls_fmax.py           f_max of the re-run HLS C designs (pipeline's own search)
  pin_budget.py         usable package I/O, measured with NextPNR
```

## Reproducing

Recompute the numbers from the records (Python 3.10+, standard library only):

```sh
python analysis/paper_numbers.py > numbers.json
```

The script first checks that the stores reproduce the recorded totals and refuses to write otherwise.

Re-run the evaluation itself. This needs Icarus Verilog, Yosys and NextPNR (iCE40 and ECP5) on `PATH`, plus the lowering tools for the non-Verilog languages: GHDL, firtool and sbt for Chisel, PyMTL3, BSC for Bluespec and Bambu for HLS C. The original runs used Yosys 0.57.

```sh
cd eval
python eval_and_repair.py ../data/generations/*.csv ../bench/golden_eval.csv --no-repair --db eval.db
./run_fpga_experiments.sh 16
```

Repair rounds call an LLM through OpenRouter. They are off with `--no-repair`; otherwise pass `--api-key` or set `OPENROUTER_API_KEY`.

## HLS C correction

**The published paper's HLS C FPGA results are wrong; see [ERRATUM.md](ERRATUM.md)** for every affected table and sentence, with published and corrected values.


The first FPGA runs for HLS C contained two bugs, and both are fixed in `eval/test_synth.py` in this release.

1. **Wrong top module.** Bambu's output begins with library cells. The first of them, `constant_value`, carries a `top` attribute, and the pipeline took it as the design. So the HLS C designs that "passed" had synthesized a constant. The design is the module named after the C function, which Bambu emits together with `_<fn>` and `controller_<fn>`.
2. **Missing memory init file.** Bambu's memory module defaults `MEMORY_INIT_file` to `array.mem`, and Yosys reads that default when it parses the module. The per-configuration work directories did not contain it, so 15 designs failed to synthesize.

The stores in `data/results/` hold the original runs. `analysis/paper_numbers.py` replaces their HLS C rows with the re-run in `data/results/hls_rerun/`. That re-run placed the 33 HLS C designs that simulate with the correct top, using the Bambu outputs kept in `hls_rerun/converted/`. Its results: 33 of 33 place through the harness on both devices, 0 of 33 place bare (146 to 342 pins against 39 usable I/O), and one design (`RTL_ROM`) uses a block RAM.

As a control, the same re-run procedure was applied to 309 Claude Verilog and VHDL designs. It reproduced the original outcome for every one of them, on both devices (`rerun_control*.json`). `analysis/rerun_hls.py` repeats the HLS re-run from the kept Bambu outputs.

## License

Code: BSD 3-Clause (`LICENSE`). The benchmark material under `bench/` keeps its upstream MIT licenses.
