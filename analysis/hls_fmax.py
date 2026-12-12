#!/usr/bin/env python3
"""f_max of the 33 HLS C designs through the harness on iCE40, by the pipeline's own search.

    python analysis/hls_fmax.py <scratch dir> > hls_rerun_fmax.json

Calls eval/test_synth.py's _run_fpga_local(fmax_search=True) on the Bambu outputs kept in
data/results/hls_rerun/converted/.  The record used by the erratum is
data/results/hls_rerun/hls_rerun_fmax.json.
"""
import glob, json, os, shutil, sys
from concurrent.futures import ThreadPoolExecutor
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
S = os.path.abspath(sys.argv[1])
sys.path.insert(0, os.path.join(R, "eval"))
import test_synth as ts

def one(d):
    gen, task = d.split(os.sep)[-2:]
    wd = os.path.join(S, gen, task)
    shutil.rmtree(wd, ignore_errors=True); os.makedirs(wd)
    for f in glob.glob(d + "/*"):
        shutil.copy(f, wd)
    v = glob.glob(wd + "/*.v")[0]
    top = ts.bambu_top_module(open(v).read(), "top_module")
    r = ts._run_fpga_local(v, top, wd, "ice40", io_harness=True, fmax_search=True)
    return {"csv": gen + ".csv", "task": task, "top": top, "pass": bool(r.get("flow_ok")),
            **{k: r.get(k) for k in ("fmax_constrained_mhz", "fmax_closing_constraint_mhz", "dut_lut", "dut_ff",
                                     "dut_carry", "dut_bram", "dut_dsp")}}

dirs = sorted(glob.glob(os.path.join(R, "data/results/hls_rerun/converted/*/*")))
with ThreadPoolExecutor(8) as ex:
    res = list(ex.map(one, dirs))
json.dump(res, sys.stdout, indent=1)
print("\n%d designs, %d pass, %d with fmax" % (len(res), sum(x["pass"] for x in res),
      sum(1 for x in res if x["fmax_constrained_mhz"])), file=sys.stderr)
