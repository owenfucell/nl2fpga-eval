#!/usr/bin/env python3
"""Largest top-level port count that places on a package: N-bit input XOR-reduced to 1 output.

    python analysis/pin_budget.py ice40|ecp5 <scratch dir>
"""
import os, subprocess, sys
dev, S = sys.argv[1], os.path.abspath(sys.argv[2])
os.makedirs(S, exist_ok=True)

def fits(n):
    d = os.path.join(S, "%s_%d" % (dev, n)); os.makedirs(d, exist_ok=True)
    open(os.path.join(d, "t.v"), "w").write("module t(input [%d:0] a, output y); assign y = ^a; endmodule\n" % (n - 2))
    syn = "synth_ecp5" if dev == "ecp5" else "synth_ice40"
    subprocess.run(["yosys", "-q", "-p", "read_verilog t.v; %s -top t -json t.json" % syn], cwd=d, check=True, capture_output=True)
    pnr = (["nextpnr-ecp5", "--85k", "--package", "CABGA381", "--json", "t.json", "--textcfg", "t.cfg"] if dev == "ecp5"
           else ["nextpnr-ice40", "--up5k", "--package", "sg48", "--pcf-allow-unconstrained", "--json", "t.json", "--asc", "t.asc"])
    p = subprocess.run(pnr, cwd=d, capture_output=True, text=True)
    return p.returncode == 0, p.stderr

lo, hi = 2, 1024
assert fits(lo)[0] and not fits(hi)[0]
while hi - lo > 1:
    m = (lo + hi) // 2
    lo, hi = (m, hi) if fits(m)[0] else (lo, m)
ok, err = fits(hi)
print(dev, "largest placing port count:", lo, "| first failing:", hi)
print([l for l in err.splitlines() if "IO" in l.upper() and ("ERROR" in l or "/" in l)][:4])
