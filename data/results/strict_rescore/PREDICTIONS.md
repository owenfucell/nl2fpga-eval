# Registered predictions — strict re-score (written 2026-12-12 ~22:20 EST, before the measurements below)

Instrument at the time of writing: eval/bind.py with contract top names, renamed-port second pass,
implicit-reset polarity, testbench parameter overrides, testbench data files, output-flip probe.
Controls already measured (not predictions): 48/48 controls as expected; golden 193 pass + 2
vacuous (RTL_square_wave, RTL_fixed_point_adder: testbenches blind to the output).

Already seen when writing (so predictions P3/P5 lean on them): the final-design run before the
data-file fix: Verilog 461, VHDL 347, HLS C 316, Chisel 290, Bluespec 258, PyMTL3 239 strict passes.
NOT seen: any first-attempt pass count; the final-design run with data files.

P1  Verilog first attempts, strict pass: 430–450 of 606.
    (Stage-1 strict passes on unrepaired designs: 443; minus <= 6 blind-testbench passes; plus <= 9
    from the three data-file tasks.)
P2  HLS C first attempts: within ±10 of the final-design HLS C count (both bind the unrepaired
    Bambu output; differences come only from re-lowering with the contract top name).
P3  For every IR, first-attempt strict passes <= final-design strict passes + 5 (repairs only add;
    slack for re-lowering differences), and the gap <= the number of repaired designs of that IR.
P4  First-attempt IR order by strict pass count: Verilog > VHDL > HLS C > Chisel > Bluespec > PyMTL3.
    (Order seen in final designs; a swap of adjacent IRs within 15 designs counts as consistent.)
P5  Final-design rerun with testbench data files: +10 to +40 passes in total, all on RTL_alu,
    RTL_calendar, RTL_signal_generator; no other task changes verdict.

A prediction that fails is reported as failed, with the measured value.
