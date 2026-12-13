# Erratum

**Paper.** *From Natural Language to FPGA: What Current Evaluations of LLM-Generated Hardware Actually Measure.* FPT 2026, special session (camera-ready of 2026-10-14).

**Status (2026-12-12).** The paper's simulation results are not valid as published, and its FPGA results were computed on the wrong population of designs. Part A replaces the simulation results and everything conditioned on them with a strict re-score. Part B (released earlier) corrects the FPGA stage for HLS C on the published records. Part C lists errors that are independent of both. The earlier statement that the simulation results were unaffected is withdrawn.

The original result files in `data/results/` are unchanged. The re-score is in `data/results/strict_rescore/`, and every number in Part A is printed by `analysis/strict_tables.py` from those records into `tables.json` and `TABLES.md`. `PREDICTIONS.md` there records the predictions made before the re-score was run, and `PREDICTIONS_OUTCOME.md` how each one came out: two of five failed, and part of a third could not be checked.

## Part A. Simulation, re-scored strictly

### What was wrong

1. **Lenient verdict.** A simulation run counted as a pass if its log did not contain "fail" and contained "pass" or "no mismatches" anywhere. VerilogEval testbenches print a "no mismatches" line for each output port that matched, and their mismatch report does not contain "fail", so a design that was wrong on another port still passed. Of the 2,022 recorded passes, 1,717 pass the strict verdict (`recorded_passes.json`).
2. **Testbenches that did not test the design.** For VHDL, Chisel, Bluespec and HLS C, the flow asked an LLM to adapt the benchmark's testbench to the lowered design (`NEEDS_TB_ADAPT` in `eval/eval_and_repair.py`). PyMTL3 designs ran the testbench unchanged, so a design whose lowering renamed a port (for example `in` to `in_`) failed to compile and was counted as a "bind" failure. For HLS C, every adapted testbench that passed either defined its own copy of the module under test or instantiated a Bambu constant cell; none drove the Bambu design's start/done protocol, so not one HLS C simulation pass tested the generated design. These adapted testbenches are not used in the re-score.
3. **Repairs overwrote the design.** Each simulation repair, and afterwards the FPGA repair, wrote over the same file. The FPGA repair ran after simulation and the design was not simulated again. Of the 416 designs counted as iCE40 passes after an FPGA repair, 82 no longer pass simulation. In one of them, the repair cut `VE_popcount255`'s 255-bit input to 8 bits so that the design would fit the package pins. For non-Verilog IRs the repairs also edited the lowered Verilog, so a repaired design is no longer the IR's own output. The intermediate repaired versions were not stored.
4. **Missing testbench data files.** The testbenches of `RTL_alu`, `RTL_calendar` and `RTL_signal_generator` read data files that the original runs did not provide, so every design failed those tasks. With the files supplied, the RTLLM reference designs for those tasks pass.

### How it was re-scored

- **Designs.** Every first attempt, before any LLM repair: 3,636 generated designs plus the 195 reference designs. Each one is lowered again with the released toolchain (`analysis/rescore_first_attempts.py`), and the lowered Verilog is released (`lowered.tar.xz`). The re-lowering converted 1 more Bluespec design and 7 more HLS C designs than the original run, so those denominators are 447 and 605 instead of 446 and 598.
- **Testbench.** The benchmark's own testbench, unmodified. A deterministic wrapper, `eval/bind.py`, connects it to the lowered design: it renames ports, adapts reset polarity, and for HLS C drives Bambu's start/done handshake and serves its memory interface. If the wrapper cannot map the ports, the design counts as a failure ("bind").
- **Verdict.** `test_synth.sim_verdict`. A VerilogEval run passes only if its last `Mismatches: N in M samples` line has N = 0 and M > 0. An RTLLM run passes only on its testbench's pass banner with zero failures. Every other outcome is a failure.
- **Vacuity check.** Every passing design is simulated again with bit 0 of every output inverted. If it still passes, the testbench did not observe the design, and the result counts as "vacuous", not as a pass.
- **Instrument checks.** 48 of 48 control designs behave as expected (`controls.json`). They are known-good and mutated designs in every IR, including renamed ports and active-low resets. Of the 195 reference designs, 193 pass and 2 are vacuous.
- **FPGA.** Every first attempt that passes was placed and routed again in all three configurations (`analysis/fpga_new.py`, `fpga_first.json`). This is the same flow as the paper, with the HLS C fixes of Part B. Re-running three recorded designs reproduces their LUT and FF counts exactly, and f_max to within 3%.

### Table I, corrected

The Sim column is passes over designs that lowered. The FPGA columns are passes over simulation passes, and no FPGA repair is applied.

| IR | Model | Sim, published | Sim, strict | iCE40 bare | iCE40 harness | ECP5 harness |
|---|---|---|---|---|---|---|
| Verilog | Claude | 177/202 (87.6) | 161/202 (79.7) | 137 (85.1) | 160 (99.4) | 160 (99.4) |
| Verilog | Gemini | 167/202 (82.7) | 157/202 (77.7) | 129 (82.2) | 152 (96.8) | 153 (97.5) |
| Verilog | GPT | 173/202 (85.6) | 151/202 (74.8) | 126 (83.4) | 150 (99.3) | 150 (99.3) |
| VHDL | Claude | 132/171 (77.2) | 132/171 (77.2) | 114 (86.4) | 131 (99.2) | 132 (100) |
| VHDL | Gemini | 142/182 (78.0) | 142/182 (78.0) | 119 (83.8) | 140 (98.6) | 141 (99.3) |
| VHDL | GPT | 100/141 (70.9) | 99/141 (70.2) | 84 (84.8) | 96 (97.0) | 98 (99.0) |
| Chisel | Claude | 105/123 (85.4) | 100/123 (81.3) | 86 (86.0) | 100 (100) | 100 (100) |
| Chisel | Gemini | 103/127 (81.1) | 102/127 (80.3) | 86 (84.3) | 100 (98.0) | 102 (100) |
| Chisel | GPT | 114/164 (69.5) | 115/164 (70.1) | 101 (87.8) | 114 (99.1) | 115 (100) |
| Bluespec | Claude | 109/165 (66.1) | 91/165 (55.2) | 77 (84.6) | 91 (100) | 91 (100) |
| Bluespec | Gemini | 126/157 (80.3) | 102/158 (64.6) | 86 (84.3) | 102 (100) | 102 (100) |
| Bluespec | GPT | 87/124 (70.2) | 71/124 (57.3) | 64 (90.1) | 71 (100) | 71 (100) |
| PyMTL3 | Claude | 93/127 (73.2) | 85/127 (66.9) | 73 (85.9) | 84 (98.8) | 84 (98.8) |
| PyMTL3 | Gemini | 54/79 (68.4) | 57/79 (72.2) | 46 (80.7) | 56 (98.2) | 56 (98.2) |
| PyMTL3 | GPT | 112/161 (69.6) | 106/161 (65.8) | 92 (86.8) | 103 (97.2) | 103 (97.2) |
| HLS C | Claude | 20/200 (10.0) | **106/202 (52.5)** | 0 (0.0) | 106 (100) | 106 (100) |
| HLS C | Gemini | 6/196 (3.1) | **111/201 (55.2)** | 0 (0.0) | 111 (100) | 111 (100) |
| HLS C | GPT | 7/202 (3.5) | **111/202 (55.0)** | 0 (0.0) | 110 (99.1) | 111 (100) |
| Reference | | 195/195 | 193/195 | 157 (81.3) | 181 (93.8) | 182 (94.3) |
| All LLM | | 1,827 | **1,999** | 1,420 (71.0) | 1,977 (98.9) | 1,986 (99.3) |

Per IR, summed over models, the strict first-attempt pass rates are Verilog 469/606 (77.4%), VHDL 373/494 (75.5%), Chisel 317/414 (76.6%), PyMTL3 248/367 (67.6%), Bluespec 264/447 (59.1%) and HLS C 328/605 (54.2%).

`TABLES.md` also scores the archived files, which are the designs after all repairs. That column is shown for completeness only: problem 3 above means it does not measure the paper's stated method.

### Table II (attributed cause of every iCE40 failure), corrected

This covers the LLM first attempts and reference designs that pass simulation strictly.

| Attributed cause | as generated | harnessed |
|---|---|---|
| Top-level ports exceed package pin budget | 591 (96.1) | 0 |
| Latch inferred in `always_comb` | 11 (1.8) | 11 (32.4) |
| Timing not met | 0 | 8 (23.5) |
| Logic exhaustion | 3 (0.5) | 4 (11.8) |
| Combinational loop | 1 (0.2) | 1 (2.9) |
| Other tool error | 9 (1.5) | 10 (29.4) |
| **Total** | **615** | **34** |

All 328 HLS C designs fail the pin budget as generated.

### Table III (simulation failures by attributed cause), corrected

The table lists each IR's failures among lowered first attempts, as a percentage. "Bind" means the wrapper could not map the benchmark's ports onto the lowered design. "None" from the published table no longer occurs, because every run now ends with a verdict. The new column "Vacuous" counts passes that the vacuity check rejected.

| IR | N | Wrong | Bind | Compile | T/O | No verdict | Vacuous |
|---|---|---|---|---|---|---|---|
| Verilog | 137 | 59.1 | 0.7 | 33.6 | 2.2 | 0.0 | 4.4 |
| VHDL | 121 | 81.0 | 0.8 | 13.2 | 2.5 | 0.0 | 2.5 |
| Chisel | 97 | 93.8 | 1.0 | 1.0 | 1.0 | 1.0 | 2.1 |
| Bluespec | 183 | 59.0 | 37.2 | 1.6 | 1.1 | 0.5 | 0.5 |
| PyMTL3 | 119 | 95.0 | 0.0 | 0.8 | 2.5 | 0.8 | 0.8 |
| HLS C | 277 | 82.3 | 6.5 | 2.2 | 2.5 | 5.4 | 1.1 |

Most Bluespec bind failures are designs in which several methods take an argument with the same name, so the name does not determine which benchmark port it is. For example, `VE_gates4` has three methods that each take an argument `in`. The rest have no method for a benchmark output.

### Table IV, corrected

DUT resources come from the iCE40 harness run, and f_max is the median over designs with a constrained f_max. The Time column covers lowering and simulation and is not re-measured.

| IR | N | LUT med | FF med | carry % | BRAM/DSP | f_max med (MHz) |
|---|---|---|---|---|---|---|
| Reference | 181 | 4 | 0 | 17.7 | 0 / 0 | 138 |
| Verilog | 462 | 4 | 0 | 19.5 | 0 / 0 | 138 |
| VHDL | 367 | 4 | 0 | 20.4 | 0 / 0 | 137 |
| Chisel | 314 | 3 | 0 | 16.2 | 0 / 0 | 138 |
| Bluespec | 264 | 3 | 1 | 15.5 | 0 / 0 | 138 |
| PyMTL3 | 243 | 3 | 0 | 14.8 | 0 / 0 | 144 |
| HLS C | 327 | 56 | 6 | 28.7 | 0 / 0 | 75 |

### Statements in the text

| Location | Published | Corrected |
|---|---|---|
| Sec. IV-C | Verilog achieves 83%–88% across models; HLS C 3%–10% | Verilog **75%–80%**; HLS C **53%–55%** |
| Sec. IV-C | less than 1.25× model ratio for every established IR; HLS C 3.2× | Still below 1.25× for every IR: Verilog 1.07, VHDL 1.11, Chisel 1.16, Bluespec 1.17, PyMTL3 1.10, **HLS C 1.05**. The HLS C outlier disappears. |
| Sec. IV-C | 17 tasks (8%) pass in all six IRs and 10 (5%) fail in all six; 175 (87%) are IR-dependent | **64** (32%) pass in all six, **15** (7%) fail in all six, **123** (61%) are IR-dependent. Counted as published: a task passes in an IR if any model's design passes. |
| Sec. IV-D; Sec. V | HLS C's 3%–10% is not a generation failure; the loss is the HLS interface not matching an RTL testbench; HLS C "is not viable in its current form" | With a testbench that drives the HLS interface, HLS C passes **54.2%**, which is close to Bluespec (59.1%). The published rate measured the adapted testbenches, not HLS C. The viability statement is withdrawn. |
| Table I; Sec. IV-D | per-IR pass rates (summed over models): Verilog 85.3, Chisel 77.8, VHDL 75.7, Bluespec 72.2, PyMTL3 70.6, HLS C 5.5 (%); the ordering tracks training-corpus size everywhere except HLS C | Verilog 77.4, Chisel 76.6, VHDL 75.5, PyMTL3 67.6, Bluespec 59.1, HLS C 54.2 (%). Verilog's lead over Chisel and VHDL shrinks from 7.5 and 9.6 pp to 0.8 and 1.9 pp, and Bluespec falls below PyMTL3. |
| Sec. IV-D | the second filter (simulation) retains 70%–85% of lowered designs | **54%–77%** |
| Sec. IV-D | the third filter (place-and-route) retains 97.5% of simulation-passing designs | **98.9%** through the harness. As generated it is **71.0%**, because every HLS C design fails the pin budget (85.0% without HLS C). |
| Sec. IV-D | repair rescues 41% of failing PyMTL3 designs, 33% of Verilog, 10%–22% of VHDL, Chisel and Bluespec, under 2% of HLS C | The intermediate repaired files were not stored, so this can be measured only on the archived files. There, the share of failing first attempts whose archived file passes is Verilog 13.1%, VHDL 9.9%, Chisel 11.3%, Bluespec 19.7%, PyMTL3 10.9% and HLS C 0.7%. These are lower bounds, because a later FPGA repair may have broken a rescued design. In the other direction, between 11 (HLS C) and 40 (Bluespec) designs per IR passed as first attempts but fail as archived (Repairs table in `TABLES.md`). PyMTL3 does not stand out. |
| Sec. IV-B (simulation taxonomy) | PyMTL3: 51% of failures are bind failures; "its designs are largely correct but arrive with an interface the verification infrastructure does not recognize" | With a deterministic wrapper, PyMTL3 has **no** bind failures, and **95%** of its failures are wrong output. Its pass rate is 67.6%, not much above the published 70.6%. The statement is withdrawn: PyMTL3's failures are generation failures. Bind failures remain mainly in Bluespec (37%). |
| Sec. IV-E | as generated, LLM designs outperform the reference (86.5% against 81.0%); through the harness, 97.5% against 93.8% | As generated, **71.0%** against **81.3%**, or **85.0%** against 81.3% without HLS C. Through the harness, **98.9%** against **93.8%**, a gap of 5.1 pp. Part B's statement that the harness does not narrow the gap still holds. |
| Sec. IV-F | of 1,739 designs that place as generated, none infers BRAM or DSP; 16.7% infer a carry chain; 8 exceed 10% of the device | Of **1,577** that place as generated, none infers BRAM or DSP, **15.9%** infer a carry chain, and 8 exceed 10% of the device (99.5% under it). Through the harness, none of 2,158 infers BRAM or DSP. |
| Sec. IV-F | 97.5% against 97.6% (iCE40 vs. ECP5, LLM, harnessed); 93.8% against 94.4% (reference) | **98.9%** against **99.3%**; reference **93.8%** against **94.3%**. Capacity still makes almost no difference. |
| Abstract; Sec. I; Sec. IV-A; Sec. VI | 82.3% of all place-and-route failures are pin-budget failures (Part B: 88.4%) | **96.1%** (591 of 615). Without HLS C, 91.6% (263 of 287). |

The Sec. IV-D sentences on design categories cite separate work and are not recomputed. `TABLES.md` gives this data's category × IR table.

### Defects in the benchmarks found by the re-score

- **Testbenches that do not observe the output.**
  - In `RTL_square_wave` and `RTL_fixed_point_adder`, a design with every output bit 0 inverted still passes.
  - In `RTL_fixed_point_adder` the stimulus `$random % (1<<32)` is a modulo by zero in a 32-bit context, so every input and expected value is X.
  - In `RTL_edge_detect` an error is counted only when both outputs are wrong.
  - In `RTL_counter_12` the testbench cannot detect a wrong wrap value.
- **Tasks that no design can pass in this flow.**
  - `RTL_asyn_fifo` and `RTL_ring_counter`: the testbench does not compile in Icarus Verilog 12.
  - `RTL_clkgenerator` and `RTL_radix2_div`: the reference design fails its own testbench.
- **Reference set.** It covers 194 of the 202 tasks, plus one task, `VE_m2014_q4h`, that is not in the LLM set.

### What still holds

- Lowering rates.
- The finding that model choice matters less than IR choice. In the strict re-score, model ratios are at most 1.17×, and IR pass rates span 54%–77% (59%–77% without HLS C).
- The pin-budget artifact. As generated, iCE40 place-and-route mostly measures port width.
- The finding that the harness turns place-and-route into a near pass-through.
- The finding that device capacity makes no difference.
- The finding that these benchmarks never use the fabric's hard blocks.

What does not hold:

- The ranking of IRs by simulation pass rate: Verilog's lead almost disappears, and Bluespec and PyMTL3 swap places.
- The HLS C conclusions.
- The PyMTL3 interface explanation.
- The 17/10 task agreement.
- The repair effectiveness gradient.

## Part B. FPGA results for HLS C, on the published records

This part was released first. It corrects the FPGA stage on the paper's own population (the designs the original run recorded as simulation passes). Part A replaces that population; Part B is kept because the defects it describes are in the published records.

### Cause

The evaluation flow synthesized the wrong module for every HLS C design. Bambu's Verilog output begins with library cells. The first of them, `constant_value`, carries a `top` attribute, and the flow took it as the design's top module. As a result, the 18 HLS C designs reported as placed on the iCE40 were a constant module. The other 15 failed for a second reason: Bambu's memory module names a default initialization file, `array.mem`, which was not present in the FPGA work directory.

With the real top module (the module named after the C function) and the memory file in place, all 33 HLS C designs that pass simulation were placed and routed again:

- As generated, 0 of 33 place on the iCE40UP5K-SG48. Their Bambu interfaces have 146 to 342 top-level port bits, and the package has 39 usable I/O.
- Through the scan harness, 33 of 33 place, on both the iCE40 and the ECP5.
- One of them (`RTL_ROM`) infers a Block RAM.

To check the re-run procedure itself, 309 Verilog and VHDL designs were re-run the same way. All 309 reproduce their recorded outcome on both devices. Both fixes are now in `eval/test_synth.py`.

### Corrections on the published records

#### Table I (HLS C rows and the All LLM row)

| Row | Sim | iCE40 bare | iCE40 harness | ECP5 harness |
|---|---|---|---|---|
| HLS C / Claude, published | 20/200 | 13 (65.0) | 13 (65.0) | 13 (65.0) |
| HLS C / Claude, corrected | 20/200 | **0 (0.0)** | **20 (100)** | **20 (100)** |
| HLS C / Gemini, published | 6/196 | 2 (33.3) | 2 (33.3) | 2 (33.3) |
| HLS C / Gemini, corrected | 6/196 | **0 (0.0)** | **6 (100)** | **6 (100)** |
| HLS C / GPT, published | 7/202 | 3 (42.9) | 3 (42.9) | 3 (42.9) |
| HLS C / GPT, corrected | 7/202 | **0 (0.0)** | **7 (100)** | **7 (100)** |
| All LLM, published | 1,827 | 1,581 (86.5) | 1,782 (97.5) | 1,784 (97.6) |
| All LLM, corrected | 1,827 | **1,563 (85.6)** | **1,797 (98.4)** | **1,799 (98.5)** |

#### Table II (attributed cause of every iCE40 failure)

| Attributed cause | as generated, published | as generated, corrected | harnessed, published | harnessed, corrected |
|---|---|---|---|---|
| Top-level ports exceed package pin budget | 233 (82.3) | **266 (88.4)** | 0 | 0 |
| Latch inferred in `always_comb` | 11 (3.9) | 11 (**3.7**) | 11 (19.3) | 11 (**26.2**) |
| Source did not parse (extraction artifact) | 9 (3.2) | 9 (**3.0**) | 9 (15.8) | 9 (**21.4**) |
| Combinational loop | 8 (2.8) | 8 (**2.7**) | 8 (14.0) | 8 (**19.0**) |
| Timing not met | 0 | 0 | 7 (12.3) | 7 (**16.7**) |
| Other tool error | 17 (6.0) | **2 (0.7)** | 17 (29.8) | **2 (4.8)** |
| Unclassified | 5 (1.8) | 5 (**1.7**) | 5 (8.8) | 5 (**11.9**) |
| **Total** | 283 | **301** | 57 | **42** |

The 15 HLS C designs that lacked `array.mem` were counted as "Other tool error". As generated, all 33 HLS C designs now fail on the pin budget. Through the harness, all 33 place.

#### Table IV (HLS C row)

| IR | N | LUT med | FF med | carry % | BRAM/DSP | f_max (MHz) | Time (s) |
|---|---|---|---|---|---|---|---|
| HLS C, published | 18 | 0 | 0 | 0.0 | 0 | N/A | 18.2 |
| HLS C, corrected | **33** | **48** | **7** | **27.3** | **1 / 0** | **79** | 18.2 |

The f_max column uses the same flow as the other rows (the harness plus a binary search over the frequency constraint). Of the 33 HLS C designs, 26 close at 50 MHz, and their f_max ranges from 21 to 111 MHz. The Time column covers lowering and simulation only, so it does not change.

#### Statements in the text

| Location | Published | Corrected |
|---|---|---|
| Abstract; Sec. I; Sec. IV-A; Sec. VI | 82.3% of all place-and-route failures are pin-budget failures | **88.4%** (266 of 301) |
| Abstract; Sec. I; Sec. IV-A | conditional pass rate of LLM designs rises from 86.5% to 97.5% | from **85.6%** to **98.4%** |
| Sec. IV-A | the total number of failures falls from 283 to 57 | from **301** to **42** |
| Sec. IV-D | the third filter (place-and-route) retains 97.5% of simulation-passing designs | **98.4%** |
| Sec. IV-F | 97.5% against 97.6% for LLM-generated designs (iCE40 vs. ECP5, harnessed) | **98.4%** against **98.5%**. The difference is still 0.1 pp. |
| Abstract; Sec. IV-F; Sec. VI | of 1,739 designs that place and route, none infers a Block RAM or DSP block, and only 16.7% infer a carry chain | Of the **1,721** designs that place as generated, none infers a Block RAM or DSP block, and **16.9%** infer a carry chain. Through the harness, **one** of 1,980 implemented designs infers a Block RAM (`RTL_ROM`, HLS C) and none infers a DSP block. |
| Sec. I; Sec. V; Sec. V-A | no successfully implemented design infers a Block RAM or DSP block; designs never infer hard blocks | Through the harness, one of 1,980 implemented designs infers a Block RAM and none a DSP block. The finding that the benchmarks barely use the fabric is unchanged. |

The share of placed designs that use under 10% of the smallest device stays at 99.5% (8 designs exceed it).

#### The LLM–reference gap (Sec. IV-E)

The paper argues that pin-budget failures explain much of the gap between LLM designs and the reference solutions. It quotes the gap as narrowing from 5.5 pp (86.5% against 81.0%) to 3.7 pp (97.5% against 93.8%) through the harness.

With the correction, the gap is **4.6 pp** as generated (85.6% against 81.0%) and **4.6 pp** through the harness (98.4% against 93.8%). The harness does not narrow it. The sentences "That mechanism is real, but it accounts for less of this gap than it appears to" and "Much of the apparent gap is therefore a statement about which population happened to retain more wide-port tasks" are withdrawn. What remains is that the gap after removing pin-budget failures is 4.6 pp, attributable to design content.

## Part C. Corrections independent of simulation and of HLS C

1. **iCE40 package I/O (Sec. III-D and IV-A).** The paper gives the iCE40UP5K-SG48 as having 96 I/O. That is the die's I/O count. The SG48 package has **39** usable I/O.
   - In the records, every design with 39 or fewer top-level port bits places, and every design with 40 or more fails on the pin budget.
   - `analysis/pin_budget.py` reproduces the limit directly: 39 places and 40 does not.
   - The ECP5 value of 365 I/O is what NextPNR accepts for the CABGA381 package in this flow (365 places, 366 does not).
   - So in Sec. III-D the ECP5 has **9.4×** the pins of the iCE40 (365 against 39), not 3.8×. This strengthens the paper's point that the unharnessed dual-target comparison is confounded by pins.
2. **Tasks behind the pin-budget failures (Abstract, Sec. IV-A, Sec. VI).**
   - The Abstract and Conclusion say these failures are "concentrated in 33 benchmark tasks that fail for every model and every IR". The records show 33 tasks, but in only **10** of them does every simulating design fail on the pin budget. In each of the other 23, at least one simulating design places or fails for a different reason.
   - Sec. IV-A says 25 of the 33 fail in three or more model–IR combinations. The records give **26**.
   - With the HLS C correction, pin-budget failures occur in 53 tasks. The 20 added tasks come only from HLS C, whose Bambu interface exceeds the budget regardless of the task. Excluding HLS C, the count stays at 33 tasks.
3. **HLS C model ratio (Sec. IV-C).** The ratio of the best to the worst model's HLS C simulation pass rate is 3.27 (10.0% against 3.06%), which rounds to **3.3×**, not 3.2×. This is a rounding error and does not depend on the FPGA bug.

## How to verify

```sh
# Part A. Needs the lowering toolchain (bsc, bambu, sbt, ghdl, the pymtl3 Python, Icarus Verilog 12,
# Yosys and NextPNR). strict_tables.py needs only the records in data/results/strict_rescore/ and the
# released databases; it writes tables.json and TABLES.md into its input directory, so give it a copy.
python analysis/bind_controls.py scratch/ctl                     # 48 of 48 controls behave as expected
python analysis/rescore_first_attempts.py scratch/fa             # first_attempts.json
# final_designs.json needs the original work directory (not released): analysis/rescore_final_designs.py
python analysis/fpga_new.py bundle-first data/results/strict_rescore/first_attempts.json scratch/fa/lowered scratch/bundle
python analysis/fpga_new.py run . scratch/bundle scratch/fpga_first.json
mkdir -p scratch && cp -r data/results/strict_rescore scratch/sr && python analysis/strict_tables.py . scratch/sr   # every number in Part A
# Parts B and C
python analysis/paper_numbers.py > numbers.json        # the "erratum" key holds every value above
python analysis/rerun_hls.py --target ice40 scratch/   # 33 of 33 through the harness
python analysis/rerun_hls.py --bare scratch/           # 0 of 33 as generated
python analysis/pin_budget.py ice40 scratch/           # 39 usable I/O on SG48
```
