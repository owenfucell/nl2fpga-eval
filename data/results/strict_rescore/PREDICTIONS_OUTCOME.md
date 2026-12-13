# Outcome of the registered predictions (PREDICTIONS.md, committed before the measurements)

Measured values come from first_attempts.json, final_designs.json and tables.json in this directory.

| | Prediction | Measured | Outcome |
|---|---|---|---|
| P1 | Verilog first attempts pass 430–450/606 | 469 | **failed** (above the range). Of the 469, 459 were recorded as passing without a simulation repair, but 212 of those were later rewritten by the FPGA repair; the stage-1 baseline of 443 scored those rewritten files, so it was depressed by the same effect as P3. The other 10 were recorded failures (RTL_calendar's missing data file; RTL_adder_8/16/32bit; VE_mt2015_q4) |
| P2 | HLS C first attempts within ±10 of the final-design count | 328 vs 319 | held |
| P3 | first attempts <= final designs + 5 for every IR | VHDL 373 vs 349, Chisel 317 vs 291, PyMTL3 248 vs 241 exceed it | **failed**; cause found: the archived file is the design after *all* repairs, and the FPGA repair (run after simulation, never re-simulated) changed designs. 82 of the 416 designs counted as iCE40 passes after an FPGA repair no longer pass simulation. Repairs therefore remove passes as well as add them. |
| P4 | first-attempt IR order Verilog > VHDL > HLS C > Chisel > Bluespec > PyMTL3 (by count) | 469 > 373 > 328 > 317 > 264 > 248 | held |
| P5 | final-design rerun with testbench data files: +10 to +40, all on RTL_alu/calendar/signal_generator | +13 in total; those three tasks hold 14 passes | total held; the per-design part (no other task changes) **not checkable**: the earlier scratch output was overwritten before it was compared |

Consequence for the analysis: Table I is recomputed on first attempts (no LLM repair of any kind), where every
design exists and is released; repair effects are reported separately, only where the repaired file survives.
