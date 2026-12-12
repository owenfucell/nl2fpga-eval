#!/usr/bin/env python3
"""Re-run place-and-route for the 33 HLS C designs that pass simulation, with the real Bambu top.

    python analysis/rerun_hls.py [--target ice40|ecp5] [--bare] <scratch dir> > out.json

Inputs are the Bambu outputs kept in data/results/hls_rerun/converted/<generation>/<task>/.
Each design is wrapped by eval/io_harness.py (unless --bare) and run through Yosys and NextPNR
(iCE40UP5K SG48 or ECP5-85K CABGA381), as eval/test_synth.py does.  Needs yosys and
nextpnr-ice40 / nextpnr-ecp5 on PATH (e.g. the OSS CAD Suite).  The records of the run reported
in the paper are data/results/hls_rerun/hls_rerun_{harness,bare,ecp5}.json.
"""
import argparse, glob, json, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "eval"))
import io_harness as ioh            # noqa: E402
from test_synth import bambu_top_module   # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("scratch")
ap.add_argument("--target", choices=["ice40", "ecp5"], default="ice40")
ap.add_argument("--bare", action="store_true")
a = ap.parse_args()
SYN = "synth_ecp5" if a.target == "ecp5" else "synth_ice40"
PNR = (["nextpnr-ecp5", "--85k", "--package", "CABGA381", "--json", "h.json", "--textcfg", "h.cfg"] if a.target == "ecp5" else
       ["nextpnr-ice40", "--up5k", "--package", "sg48", "--pcf-allow-unconstrained", "--json", "h.json", "--asc", "h.asc"])
CONV = os.path.join(ROOT, "data", "results", "hls_rerun", "converted")


def run(cmd, cwd):
    return subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=900)


def one(d):
    gen, task = d.split(os.sep)[-2:]
    v = [x for x in glob.glob(os.path.join(d, "*.v"))][0]
    top = bambu_top_module(open(v).read(), "top_module")
    wd = os.path.join(a.scratch, gen, task)
    shutil.rmtree(wd, ignore_errors=True)
    os.makedirs(wd)
    shutil.copy(v, wd)
    mems = sorted(glob.glob(os.path.join(d, "*.mem")))
    for m in mems:
        shutil.copy(m, wd)
    if mems:
        shutil.copy(mems[0], os.path.join(wd, "array.mem"))
    v = os.path.join(wd, os.path.basename(v))
    r = {"csv": gen + ".csv", "task": task, "top": top}
    src = "read_verilog -sv %s\n" % v
    if a.bare:
        synth_top = top
    else:
        ports = ioh.get_ports(v, top, wd)
        open(os.path.join(wd, "harness.v"), "w").write(ioh.build_harness(top, ports)[0])
        src += "read_verilog -sv harness.v\n"
        synth_top = ioh.HARNESS_TOP
        r["pins"] = sum(x["width"] for x in ports)
    open(os.path.join(wd, "synth.ys"), "w").write(src + "%s -top %s -json h.json\n" % (SYN, synth_top))
    p = run(["yosys", "-s", "synth.ys"], wd)
    if p.returncode != 0:
        r.update(passed=False, stage="yosys", msg=(p.stdout + p.stderr)[-400:])
        return r
    p = run(PNR, wd)
    r["passed"] = p.returncode == 0
    if not r["passed"]:
        r.update(stage="nextpnr", msg=(p.stdout + p.stderr)[-400:])
    return r


dirs = sorted(glob.glob(os.path.join(CONV, "*", "*")))
with ThreadPoolExecutor(8) as ex:
    res = list(ex.map(one, dirs))
json.dump(res, sys.stdout, indent=1)
print("\n%d designs, %d pass" % (len(res), sum(1 for x in res if x["passed"])), file=sys.stderr)
