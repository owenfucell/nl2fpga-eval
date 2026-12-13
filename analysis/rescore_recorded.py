#!/usr/bin/env python3
"""Re-run every recorded simulation pass with the strict verdict, on the artifacts the run used.

    python analysis/rescore_recorded.py <work dir root> > rescore_recorded.json

<work dir root> is the original evaluation's sc_cts_work_all/ (not released: it holds every
intermediate file).  For each row of data/results/eval_base_ice40.db with sim_pass = 1, the
design simulated is <root>/<generation>_fpga/<task>/<top_module>.v (repairs overwrite this file,
so it is the last version simulated).  Verilog and PyMTL3 designs run against the benchmark's own
testbench through eval/test_synth.run_simulation; the other IRs run against the LLM-adapted
testbench (adapted_tb.v) through eval/eval_and_repair._run_sim_with_tb.  Both now use
test_synth.sim_verdict.

For adapted testbenches it also records what the testbench actually instantiates:
  tb_modules      modules the adapted testbench defines that the benchmark testbench does not
  binds_root      whether the testbench (directly or through a module it defines) instantiates a
                  root module of the design, i.e. a design module no other design module uses
"""
import json, os, re, sqlite3, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "eval"))
import test_synth as ts                                  # noqa: E402
from eval_and_repair import _run_sim_with_tb, NEEDS_TB_ADAPT  # noqa: E402

W = os.path.abspath(sys.argv[1])
IRS = ["verilog", "vhdl", "chisel", "bluespec", "pymtl3", "bambu_c"]


def ir(s):
    return next((k for k in IRS if k in s), "golden")


MOD = re.compile(r"^\s*module\s+(\w+)", re.M)


def instances(src, names):
    """Module names from `names` instantiated anywhere in src."""
    return {n for n in names if re.search(r"(?<![\w.$])%s\s*(#\s*\(.*?\))?\s*\w+\s*\(" % re.escape(n), src, re.S)}


def split_modules(src):
    parts = {}
    for m in re.finditer(r"^\s*module\s+(\w+)(.*?)^\s*endmodule", src, re.M | re.S):
        parts[m.group(1)] = m.group(0)
    return parts


def binding(design, tb, orig_tb):
    dmods = split_modules(design)
    used = set()
    for name, body in dmods.items():
        used |= instances(body, set(dmods) - {name})
    roots = set(dmods) - used
    tmods = split_modules(tb)
    extra = sorted(set(tmods) - set(MOD.findall(orig_tb)))
    reach = instances(tb, roots)
    for name in extra:                                    # a wrapper defined in the testbench
        reach |= instances(tmods[name], roots)
    return {"roots": sorted(roots), "tb_modules": extra, "binds_root": bool(reach)}


c = sqlite3.connect("file:%s?mode=ro&immutable=1" % os.path.join(ROOT, "data/results/eval_base_ice40.db"), uri=True)
c.row_factory = sqlite3.Row
rows = [dict(r) for r in c.execute("select csv_source, task_id, top_module, sim_repair_rounds from results where sim_pass = 1")]
tbs = ts._get_testbenches()


def one(r):
    I = ir(r["csv_source"])
    wd = os.path.join(W, r["csv_source"][:-4] + "_fpga", r["task_id"])
    out = {"csv": r["csv_source"], "task": r["task_id"], "ir": I, "top": r["top_module"],
           "repaired": bool(r["sim_repair_rounds"])}
    v = os.path.join(wd, "%s.v" % r["top_module"])
    if not os.path.exists(v):
        out.update(strict=None, detail="design file missing")
        return out
    design = open(v, errors="replace").read()
    if I in NEEDS_TB_ADAPT:
        tbp = os.path.join(wd, "adapted_tb.v")
        if not os.path.exists(tbp):
            out.update(strict=None, detail="adapted testbench missing")
            return out
        tb = open(tbp, errors="replace").read()
        ok, det = _run_sim_with_tb(design, tb)
        out.update(binding(design, tb, tbs.get(r["task_id"], ("", ""))[0]))
    else:
        ok, det = ts.run_simulation(design, r["task_id"], r["top_module"])
    out.update(strict=ok, detail=det)
    return out


with ThreadPoolExecutor(16) as ex:
    res = list(ex.map(one, rows))
json.dump(res, sys.stdout, indent=1)
print("\n%d recorded passes re-run; strict pass %d" % (len(res), sum(1 for x in res if x["strict"])), file=sys.stderr)
