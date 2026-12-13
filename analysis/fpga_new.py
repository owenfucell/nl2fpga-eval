#!/usr/bin/env python3
"""FPGA runs for designs that pass the strict simulation re-score but were never implemented.

    python fpga_new.py bundle <final_designs.json> <work root> <bundle dir>   # on the machine with the archive
    python fpga_new.py bundle-first <first_attempts.json> <lowered dir> <bundle dir>
    python fpga_new.py run <release root> <bundle dir> <out.json> [jobs]     # anywhere with yosys/nextpnr

The original run implemented only designs its (lenient) simulation passed.  Designs that pass the
strict re-score but were recorded as failing have no FPGA record; this runs them through the
release's own flow (eval/test_synth._run_fpga_local) in the paper's three configurations:
iCE40 as generated, iCE40 through the scan harness (with the f_max search), ECP5 through the
harness.  The design is the one the strict re-score simulated: the archived final <top>.v, or for
HLS C Bambu's own top_module.v.
"""
import glob, json, os, shutil, sys
from concurrent.futures import ThreadPoolExecutor

mode = sys.argv[1]
if mode == "bundle":
    fd, work, bundle = sys.argv[2], sys.argv[3], sys.argv[4]
    rows = [r for r in json.load(open(fd)) if r["status"] == "pass" and r["recorded"] != 1]
    os.makedirs(bundle, exist_ok=True)
    index = []
    for r in rows:
        src = os.path.join(work, r["csv"][:-4] + "_fpga", r["task"])
        f = r.get("file") or "%s.v" % r["top"]
        dst = os.path.join(bundle, r["csv"][:-4], r["task"])
        os.makedirs(dst, exist_ok=True)
        shutil.copy(os.path.join(src, f), os.path.join(dst, "design.v"))
        for m in glob.glob(os.path.join(src, "*.mem")):
            shutil.copy(m, dst)
        top = r["bound_top"]
        if top == "__lowered_top":          # bind.py renamed the design's top to free the testbench's name
            top = "top_module" if (r["ir"] == "bambu_c" or r["task"].startswith("VE_")) else r["task"][len("RTL_"):]
        index.append({"csv": r["csv"], "task": r["task"], "ir": r["ir"], "top": top, "dir": os.path.relpath(dst, bundle)})
    json.dump(index, open(os.path.join(bundle, "index.json"), "w"), indent=1)
    print("%d designs bundled" % len(index))
    sys.exit(0)

if mode == "bundle-first":
    # first attempts: every strict pass (golden references included), from rescore_first_attempts.py's
    # stored lowered designs
    fa, lowered, bundle = sys.argv[2], sys.argv[3], sys.argv[4]
    os.makedirs(bundle, exist_ok=True)
    index = []
    for r in json.load(open(fa)):
        if r["status"] != "pass":
            continue
        src = os.path.join(lowered, r["csv"][:-4], r["task"])
        dst = os.path.join(bundle, r["csv"][:-4], r["task"])
        shutil.copytree(src, dst, dirs_exist_ok=True)
        top = r["top"]
        if top == "__lowered_top":
            top = "top_module" if (r["ir"] == "bambu_c" or r["task"].startswith("VE_")) else r["task"][len("RTL_"):]
        index.append({"csv": r["csv"], "task": r["task"], "ir": r["ir"] if r["model"] != "golden" else "golden",
                      "top": top, "dir": os.path.relpath(dst, bundle)})
    json.dump(index, open(os.path.join(bundle, "index.json"), "w"), indent=1)
    print("%d designs bundled" % len(index))
    sys.exit(0)

root, bundle, out = sys.argv[2], sys.argv[3], sys.argv[4]
jobs = int(sys.argv[5]) if len(sys.argv) > 5 else 32
sys.path.insert(0, os.path.join(root, "eval"))
import test_synth as ts  # noqa: E402

KEEP = ("flow_ok", "fpga_fail_kind", "fpga_fail_msg", "harness_applied", "orig_pin_count", "dut_lut", "dut_ff",
        "dut_carry", "dut_bram", "dut_dsp", "fmax_constrained_mhz")
CONFIGS = (("ice40_bare", "ice40", False, False), ("ice40_harness", "ice40", True, True), ("ecp5_harness", "ecp5", True, False))


def one(item):
    d = os.path.join(bundle, item["dir"])
    rec = dict(item)
    for name, target, harness, fmax in CONFIGS:
        wd = os.path.join(d, "work")
        try:
            r = ts._run_fpga_local(os.path.join(d, "design.v"), item["top"], wd, target, io_harness=harness, fmax_search=fmax)
        except Exception as e:
            r = {"flow_ok": False, "fpga_fail_kind": "exception", "fpga_fail_msg": repr(e)[:300]}
        rec[name] = {k: r.get(k) for k in KEEP}
        if rec[name]["fpga_fail_msg"]:
            rec[name]["fpga_fail_msg"] = str(rec[name]["fpga_fail_msg"])[:300]
    shutil.rmtree(os.path.join(d, "work"), ignore_errors=True)
    return rec


items = json.load(open(os.path.join(bundle, "index.json")))
with ThreadPoolExecutor(jobs) as ex:
    res = list(ex.map(one, items))
json.dump(res, open(out, "w"), indent=1)
for name, *_ in CONFIGS:
    print(name, sum(1 for r in res if r[name]["flow_ok"]), "/", len(res))
