# Erratum

> **Status (2026-12-12): provisional.** A review after release found that the simulation stage also mis-scored designs: every HLS C "simulation pass" tested either a module defined inside its own adapted testbench or a Bambu constant cell, never the Bambu design; and the simulation verdict accepted a run if any output port reported "no mismatches", so designs with mismatches on another port were counted as passing. Simulation pass counts (Tables I and III) and everything conditioned on them are being re-scored with a strict check. Until that is done, treat the numbers here as historical counts, not as verified results.

**Paper.** *From Natural Language to FPGA: What Current Evaluations of LLM-Generated Hardware Actually Measure.* FPT 2026, special session (camera-ready of 2026-10-14).

This erratum corrects the paper's FPGA results for HLS C and several statements that depend on them. It also corrects four errors that are independent of HLS C. Every corrected value below is computed from the records in this repository by `analysis/paper_numbers.py` (key `erratum`). For each item, that script first recomputes the published value from the unmodified records and asserts that it equals what the paper prints. Where the records do not reproduce the printed value, the item says so.

## Cause

The evaluation flow synthesized the wrong module for every HLS C design. Bambu's Verilog output begins with library cells. The first of them, `constant_value`, carries a `top` attribute, and the flow took it as the design's top module. As a result, the 18 HLS C designs reported as placed on the iCE40 were a constant module. The other 15 failed for a second reason: Bambu's memory module names a default initialization file, `array.mem`, which was not present in the FPGA work directory.

With the real top module (the module named after the C function) and the memory file in place, all 33 HLS C designs that pass simulation were placed and routed again:

- As generated, 0 of 33 place on the iCE40UP5K-SG48. Their Bambu interfaces have 146 to 342 top-level port bits, and the package has 39 usable I/O.
- Through the scan harness, 33 of 33 place, on both the iCE40 and the ECP5.
- One of them (`RTL_ROM`) infers a Block RAM.

To check the re-run procedure itself, 309 Verilog and VHDL designs were re-run the same way. All 309 reproduce their recorded outcome on both devices. Both fixes are now in `eval/test_synth.py`.

This section covers the FPGA results for HLS C. The simulation results are under re-check (see the status note above), so the statements below that simulation results are unchanged are withdrawn until that re-check is complete.

## Corrections

### Table I (HLS C rows and the All LLM row)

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

### Table II (attributed cause of every iCE40 failure)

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

### Table IV (HLS C row)

| IR | N | LUT med | FF med | carry % | BRAM/DSP | f_max (MHz) | Time (s) |
|---|---|---|---|---|---|---|---|
| HLS C, published | 18 | 0 | 0 | 0.0 | 0 | N/A | 18.2 |
| HLS C, corrected | **33** | **48** | **7** | **27.3** | **1 / 0** | **79** | 18.2 |

The f_max column uses the same flow as the other rows (the harness plus a binary search over the frequency constraint). Of the 33 HLS C designs, 26 close at 50 MHz, and their f_max ranges from 21 to 111 MHz. The Time column covers lowering and simulation only, so it does not change.

### Statements in the text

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

### The LLM–reference gap (Sec. IV-E)

The paper argues that pin-budget failures explain much of the gap between LLM designs and the reference solutions. It quotes the gap as narrowing from 5.5 pp (86.5% against 81.0%) to 3.7 pp (97.5% against 93.8%) through the harness.

With the correction, the gap is **4.6 pp** as generated (85.6% against 81.0%) and **4.6 pp** through the harness (98.4% against 93.8%). The harness does not narrow it. The sentences "That mechanism is real, but it accounts for less of this gap than it appears to" and "Much of the apparent gap is therefore a statement about which population happened to retain more wide-port tasks" are withdrawn. What remains is that the gap after removing pin-budget failures is 4.6 pp, attributable to design content.

## Corrections independent of HLS C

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

## Unchanged

- (Withdrawn pending re-check) All simulation results, Table III, and the per-IR simulation rates. Lowering rates are unaffected.
- All results for Verilog, VHDL, Chisel, Bluespec, PyMTL3 and the reference baseline, including Table IV outside the HLS C row and the timing results of Sec. IV-G.
- The finding that IR choice matters more than model choice.
- The conclusion that the unharnessed FPGA pass rate mostly measures port width.
- The finding that the harness turns place-and-route into a near pass-through. It is slightly stronger after the correction: 98.4% of simulating LLM designs place through the harness.
- The finding that device capacity makes no difference: 0.1 pp between the iCE40 and the ECP5.

## How to verify

```sh
python analysis/paper_numbers.py > numbers.json        # the "erratum" key holds every value above
python analysis/rerun_hls.py --target ice40 scratch/   # 33 of 33 through the harness
python analysis/rerun_hls.py --bare scratch/           # 0 of 33 as generated
python analysis/pin_budget.py ice40 scratch/           # 39 usable I/O on SG48
```
