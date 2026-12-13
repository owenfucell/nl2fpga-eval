"""
Batch ASIC/FPGA flow tester for LLM-generated hardware designs.

Runs each design through SiliconCompiler (Docker backend) up to either:
  - ASIC CTS (cts.fillcell) on Skywater130, or
  - FPGA APR (place-and-route) on Lattice iCE40UP5K via NextPNR
Collects all metrics from every step, and saves:
  - Per-design manifest JSON (full SC data, auto-saved by SC)
  - Summary CSV with key metrics across all steps

Usage:
    python test_synth.py <csv_path> [options]

Examples:
    # Quick test on first 3 designs (Verilog, ASIC target)
    python test_synth.py data.csv --limit 3

    # Full batch, FPGA target, 20 parallel jobs
    python test_synth.py data.csv --target fpga --jobs 20 --output results/fpga.csv

    # VHDL format, ASIC target
    python test_synth.py data.csv --jobs 20 --format vhdl --output results/vhdl_cts.csv

Supported formats: verilog, vhdl, pymtl3, chisel, bambu_c, bluespec
Supported targets: asic (Skywater130 → CTS), fpga (iCE40UP5K → NextPNR APR)
"""

import argparse
import csv
import json
import multiprocessing as mp
import os
import re
import subprocess
import sys
import tempfile
import time
import traceback
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

import io_harness as _ioh

DESIGN_TIMEOUT = 1800  # seconds; kill any design job that hangs beyond this
FIRTOOL        = os.path.expanduser("~/.local/bin/firtool")
SC_IMAGE       = "ghcr.io/siliconcompiler/sc_runner:v0.37.1"  # only for Bambu
SC_IMAGE_CHISEL = "sc_runner_chisel:v0.37.1"
IVERILOG       = "iverilog"

# ── Local tool paths ─────────────────────────────────────────────────────────
_HOME = os.path.expanduser("~")
_CONDA_PREFIX = os.environ.get("CONDA_PREFIX",
                               os.path.join(_HOME, "miniconda3", "envs", "hkf"))
_LOCAL_TOOL_ENV = {
    **os.environ,
    "PATH": os.pathsep.join([
        os.path.join(_HOME, "yosys-install", "bin"),
        os.path.join(_HOME, ".local", "bin"),
        os.path.join(_HOME, ".local", "sbt", "bin"),
        os.environ.get("PATH", ""),
    ]),
    "LD_LIBRARY_PATH": os.pathsep.join([
        os.path.join(_CONDA_PREFIX, "lib"),
        os.path.join(_HOME, ".local", "lib"),
        os.environ.get("LD_LIBRARY_PATH", ""),
    ]),
    "JAVA_HOME": "/usr/lib/jvm/java-11-openjdk",
}

# ── Testbench directories ────────────────────────────────────────────────────
_SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
_VE_TB_DIR  = os.path.join(_SCRIPT_DIR, "..", "bench", "verilogeval")
_RTL_TB_DIR = os.path.join(_SCRIPT_DIR, "..", "bench", "rtllm")

# Ensure the local siliconcompiler repo is on the path (takes priority over
# any namespace package resolution from the repo's parent directory)
_SC_REPO = os.path.join(os.path.dirname(os.path.abspath(__file__)), "siliconcompiler")
if _SC_REPO not in sys.path:
    sys.path.insert(0, _SC_REPO)


# ── Monkey-patch: Python 3.13 multiprocessing exitcode bug ─────────────────────
# In Python 3.13, subprocess cleanup (threading._shutdown / atexit) can set
# exitcode=1 even when DockerSchedulerNode.run() returned normally and the
# Docker exec succeeded.  The replayed journal manifest is the authoritative
# source of truth, so we trust it over the process exit code.
def _patch_taskscheduler():
    from siliconcompiler.scheduler import taskscheduler as _ts
    from siliconcompiler import NodeStatus as _NS
    import os.path as _osp

    _orig = _ts.TaskScheduler._TaskScheduler__process_completed_nodes

    def _patched(self):
        changed = False
        for node in self.get_running_nodes():
            info = self._TaskScheduler__nodes[node]
            if not info["proc"].is_alive():
                manifest = info["manifest"]
                self._TaskScheduler__logger.debug(
                    f'{info["name"]} is complete merging: {manifest}')
                if _osp.exists(manifest):
                    from siliconcompiler.schema import Journal
                    Journal.replay_file(self._TaskScheduler__schema, manifest)
                    self._TaskScheduler__schema.unset("arg", "step")
                    self._TaskScheduler__schema.unset("arg", "index")
                if info["parent_pipe"] and info["parent_pipe"].poll(1):
                    try:
                        packages = info["parent_pipe"].recv()
                        if isinstance(packages, dict):
                            from siliconcompiler.package import Resolver
                            for package, path in packages.items():
                                Resolver.set_cache(
                                    self._TaskScheduler__project, package, path)
                    except Exception:
                        pass
                info["parent_pipe"] = None
                info["node"].set_queue(None, None)
                step, index = node
                # Trust manifest status instead of exitcode
                record = self._TaskScheduler__record
                status = record.get('status', step=step, index=index)
                if not status or status == _NS.PENDING:
                    status = _NS.ERROR
                record.set('status', status, step=step, index=index)
                info["running"] = False
                info["proc"] = None
                changed = True
                from siliconcompiler.utils.multiprocessing import MPManager
                MPManager.get_transient_settings().get(
                    'TaskScheduler', 'post_node',
                    lambda project, step, index: None)(
                    self._TaskScheduler__project, step, index)
        return changed

    _ts.TaskScheduler._TaskScheduler__process_completed_nodes = _patched

try:
    _patch_taskscheduler()
except ImportError:      # siliconcompiler not installed: legacy path unavailable
    pass


# ── Steps we care about, in flow order ─────────────────────────────────────────
# ── Category mapping (1-based row index → design category) ──────────────────
# Combinational designs: use logicdepth as performance proxy (fmax will be None)
# Sequential designs: fmax, setupslack, holdslack are meaningful
CATEGORY_MAPPING = {
    'Combinational Logic':    [1, 5, 12, 13, 15, 19, 20, 21, 22, 30, 33, 37, 41, 42, 45, 51, 54, 57, 59, 62, 63, 65, 66, 70, 71, 77, 78, 81, 82, 85, 89, 93, 99, 100, 103, 104, 106, 108, 110, 121, 123, 127, 130, 131, 132, 139, 141, 143, 150, 154, 158],
    'Basic Sequential':       [4, 24, 27, 36, 48, 49, 60, 64, 74, 84, 91, 96, 107, 109, 113, 119, 120, 124, 135, 147, 187, 188, 189, 197],
    'Counters & Sequences':   [2, 10, 17, 23, 39, 43, 55, 61, 73, 80, 83, 90, 92, 98, 102, 116, 134, 136, 145, 146, 151, 156, 157, 161, 162, 163, 164, 183, 184, 185, 186, 191, 192, 193, 194, 195, 196, 200],
    'FSM & Protocols':        [3, 6, 7, 8, 14, 25, 28, 31, 32, 38, 52, 53, 68, 69, 72, 76, 79, 86, 87, 88, 94, 95, 101, 105, 112, 115, 117, 118, 125, 128, 133, 137, 138, 140, 148, 149, 153, 155, 165, 166, 190],
    'Arithmetic & Datapath':  [29, 34, 44, 50, 97, 122, 126, 129, 152, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 199, 201],
    'Memory & Buffers':       [144, 159, 160, 198, 202],
    'Waveform Reverse Eng.':  [11, 18, 35, 40, 46, 47, 58, 67, 75, 111, 114, 142],
    'Bug Fixing':             [9, 16, 26, 56],
}

# Build 0-based row_index → category dict
_IDX2CAT: dict[int, str] = {}
for _cat, _idxs in CATEGORY_MAPPING.items():
    for _i in _idxs:
        _IDX2CAT[_i - 1] = _cat  # convert 1-based → 0-based

# Which categories are sequential (have meaningful fmax/timing)
SEQUENTIAL_CATEGORIES = {
    'Basic Sequential', 'Counters & Sequences', 'FSM & Protocols',
    'Memory & Buffers',
}


FLOW_STEPS_VHDL = [
    "convert",
    "synthesis",
    "floorplan.init",
    "floorplan.macro_placement",
    "floorplan.tapcell",
    "floorplan.power_grid",
    "floorplan.pin_placement",
    "place.global",
    "place.repair_design",
    "place.detailed",
    "cts.clock_tree_synthesis",
    "cts.repair_timing",
    "cts.fillcell",
]

FLOW_STEPS = [
    "elaborate",
    "synthesis",
    "floorplan.init",
    "floorplan.macro_placement",
    "floorplan.tapcell",
    "floorplan.power_grid",
    "floorplan.pin_placement",
    "place.global",
    "place.repair_design",
    "place.detailed",
    "cts.clock_tree_synthesis",
    "cts.repair_timing",
    "cts.fillcell",
]

# ── FPGA flow steps (NextPNR: Yosys synthesis → nextpnr place-and-route) ──────
FPGA_FLOW_STEPS = [
    "elaborate",
    "syn_fpga",
    "apr",
]

FPGA_FLOW_STEPS_VHDL = [
    "convert",
    "syn_fpga",
    "apr",
]

# ── FPGA-specific metrics to collect per step ─────────────────────────────────
FPGA_STEP_METRICS = {
    # --- FPGA resource utilisation ---
    "luts":          "luts",
    "dsps":          "dsps",
    "brams":         "brams",
    "utilization":   "utilization",
    # --- Timing ---
    "fmax":          "fmax",
    "setupslack":    "setupslack",
    "holdslack":     "holdslack",
    "setupwns":      "setupwns",
    "holdwns":       "holdwns",
    "setuptns":      "setuptns",
    "holdtns":       "holdtns",
    "setupskew":     "setupskew",
    "holdskew":      "holdskew",
    "setuppaths":    "setuppaths",
    "holdpaths":     "holdpaths",
    "unconstrained": "unconstrained",
    # --- Design structure ---
    "cells":         "cells",
    "registers":     "registers",
    "macros":        "macros",
    "pins":          "pins",
    "nets":          "nets",
    "logicdepth":    "logicdepth",
    "wirelength":    "wirelength",
    # --- Power ---
    "peakpower":     "peakpower",
    "averagepower":  "averagepower",
    "leakagepower":  "leakagepower",
    # --- Quality ---
    "overflow":      "overflow",
}

# ── Metrics to collect per step ─────────────────────────────────────────────
STEP_METRICS = {
    # --- Timing (PPA: Performance) ---
    "setupslack":    "setupslack",    # worst setup slack (ns), positive = timing met
    "holdslack":     "holdslack",     # worst hold slack (ns)
    "setupwns":      "setupwns",      # worst negative setup slack (ns)
    "holdwns":       "holdwns",
    "setuptns":      "setuptns",      # total negative setup slack (ns)
    "holdtns":       "holdtns",
    "fmax":          "fmax",          # max clock freq (Hz); None for combinational designs
    "setupskew":     "setupskew",
    "holdskew":      "holdskew",
    "setuppaths":    "setuppaths",    # # of violating setup paths
    "holdpaths":     "holdpaths",
    "unconstrained": "unconstrained", # # of unconstrained paths (high = no SDC)
    # --- Area (PPA: Area) ---
    "cellarea":      "cellarea",      # um^2, logic cells only
    "stdcellarea":   "stdcellarea",   # um^2, standard cells
    "totalarea":     "totalarea",     # um^2, die area
    "macroarea":     "macroarea",
    "utilization":   "utilization",   # % cell area / total area
    # --- Power (PPA: Power) ---
    "peakpower":     "peakpower",     # mW worst-case total
    "averagepower":  "averagepower",  # mW average
    "leakagepower":  "leakagepower",  # mW static leakage
    # --- Design structure ---
    "cells":         "cells",         # total cell instances
    "registers":     "registers",     # flip-flop count
    "buffers":       "buffers",
    "inverters":     "inverters",
    "nets":          "nets",
    "pins":          "pins",
    "logicdepth":    "logicdepth",    # critical path gate count (proxy for performance)
    "wirelength":    "wirelength",    # um, total wire length
    # --- Quality ---
    "drvs":          "drvs",          # design rule violations (timing/electrical)
    "drcs":          "drcs",          # physical DRC violations
    "irdrop":        "irdrop",        # mV peak IR drop
    "overflow":      "overflow",      # routing overflow tracks
    "warnings":      "warnings",
    "errors":        "errors",
    "tasktime":      "tasktime",      # seconds, total task time
}


def extract_top_module(verilog_code: str) -> str | None:
    """Extract the first module name from Verilog code."""
    for pat in [r'\bmodule\s+(\w+)\s*[#(]', r'^\s*module\s+(\w+)']:
        m = re.search(pat, verilog_code, re.MULTILINE)
        if m:
            return m.group(1)
    return None


def extract_top_module_vhdl(code: str, prefer: str | None = None) -> str | None:
    """The top entity: `prefer` or top_module if declared, else an entity no other entity uses."""
    names = re.findall(r'\bentity\s+(\w+)\s+is\b', code, re.IGNORECASE)
    if not names:
        return None
    low = {n.lower(): n for n in names}
    for p in (prefer, "top_module"):
        if p and p.lower() in low:
            return low[p.lower()]
    used = {u.lower() for u in re.findall(r'\bentity\s+work\.(\w+)', code, re.IGNORECASE)}
    used |= {u.lower() for u in re.findall(r'\bcomponent\s+(\w+)', code, re.IGNORECASE)}
    roots = [n for n in names if n.lower() not in used]
    return roots[-1] if roots else names[0]


# ── Testbench loading & simulation ───────────────────────────────────────────

def _load_testbenches() -> dict[str, tuple[str, str]]:
    """Load all available testbenches, indexed by task_id.

    Returns {task_id: (testbench_code, expected_module_name)}.
    - VerilogEval: testbench expects 'top_module'
    - RTLLM: testbench expects the folder name (= part after 'RTL_' in task_id)
    """
    tb_map: dict[str, tuple[str, str]] = {}

    # VerilogEval testbenches: VE_<name>.v
    if os.path.isdir(_VE_TB_DIR):
        for fname in os.listdir(_VE_TB_DIR):
            if fname.endswith(".v"):
                task_id = fname[:-2]  # strip .v → "VE_gatesv"
                path = os.path.join(_VE_TB_DIR, fname)
                with open(path, encoding="utf-8", errors="ignore") as f:
                    tb_map[task_id] = (f.read(), "top_module")

    # RTLLM testbenches: nested dirs, testbench.v expects module = folder name
    if os.path.isdir(_RTL_TB_DIR):
        for root, _, files in os.walk(_RTL_TB_DIR):
            if "testbench.v" in files:
                folder = os.path.basename(root)
                task_id = f"RTL_{folder}"
                path = os.path.join(root, "testbench.v")
                with open(path, encoding="utf-8", errors="ignore") as f:
                    tb_map[task_id] = (f.read(), folder)

    return tb_map


# Global testbench cache (loaded lazily)
_TB_CACHE: dict[str, tuple[str, str]] | None = None


def _get_testbenches() -> dict[str, tuple[str, str]]:
    global _TB_CACHE
    if _TB_CACHE is None:
        _TB_CACHE = _load_testbenches()
    return _TB_CACHE



def sim_verdict(out: str) -> tuple[bool, str]:
    """Pass/fail from the benchmark testbench's own summary, and nothing else.

    VerilogEval: the last "Mismatches: N in M samples" line, pass iff N == 0 and M > 0.
    RTLLM: a reported failure count must be 0; an Error/Failed banner or a "test failed" /
    "failed at" line fails; otherwise the "Your Design Passed" banner passes.
    Anything else (no summary at all) is a failure: the run did not reach the testbench's check.
    """
    m = re.findall(r"Mismatches:\s*(\d+)\s+in\s+(\d+)\s+samples", out)
    if m:
        n, total = map(int, m[-1])
        return (n == 0 and total > 0), "%d mismatches in %d samples" % (n, total)
    low = out.lower()
    k = re.findall(r"test completed with\s*(-?\d+)\s*(?:/\s*\d+\s*)?failures", low)
    if k:
        return int(k[-1]) == 0, "%s failures reported" % k[-1]
    if re.search(r"=+\s*(error|failed)\s*=+", low) or "test failed" in low or "failed at" in low:
        return False, "testbench reported a failure"
    if re.search(r"=+\s*your design passed\s*=+", low):
        return True, "testbench reported pass"
    return False, "no verdict from the testbench"


def run_simulation(verilog_code: str, task_id: str,
                   actual_top: str) -> tuple[bool, str]:
    """Run iverilog simulation on converted Verilog code.

    Looks up the testbench by task_id, renames the module if needed,
    and runs iverilog + vvp.

    Returns (passed: bool, detail: str).
    """
    tb_map = _get_testbenches()
    if task_id not in tb_map:
        return False, "no testbench found"

    tb_code, expected_module = tb_map[task_id]

    # Rename module in Verilog if the converted code uses a different name
    sim_code = verilog_code
    if actual_top and actual_top != expected_module:
        sim_code = re.sub(
            rf'\bmodule\s+{re.escape(actual_top)}\b',
            f'module {expected_module}',
            sim_code,
            count=1,
        )

    with tempfile.TemporaryDirectory() as tmp:
        design_v = os.path.join(tmp, "design.v")
        tb_v = os.path.join(tmp, "tb.v")
        out_vvp = os.path.join(tmp, "sim.vvp")

        with open(design_v, "w") as f:
            f.write(sim_code)

        # Step 1: syntax check
        iv = subprocess.run(
            [IVERILOG, "-g2012", "-t", "null", design_v],
            capture_output=True, text=True,
        )
        if iv.returncode != 0:
            return False, f"iverilog syntax error: {(iv.stderr or iv.stdout)[:300]}"

        # Step 2: compile with testbench
        with open(tb_v, "w") as f:
            f.write(tb_code)

        comp = subprocess.run(
            [IVERILOG, "-g2012", "-o", out_vvp, design_v, tb_v],
            capture_output=True, text=True,
        )
        if comp.returncode != 0:
            return False, f"iverilog compile error: {(comp.stderr or comp.stdout)[:300]}"

        # Step 3: run simulation
        try:
            run = subprocess.run(
                ["vvp", out_vvp], capture_output=True, text=True, timeout=10,
            )
            return sim_verdict(run.stdout + run.stderr)
        except subprocess.TimeoutExpired:
            return False, "simulation timeout (>10s)"


# ── Format-specific converters ────────────────────────────────────────────────

_DOCKER_CACHE_BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                   ".docker_cache")


def _run_local(work_dir: str, cmd: str, timeout: int = 300):
    """Run cmd locally in work_dir with local tool PATH."""
    try:
        return subprocess.run(
            ["bash", "-c", cmd],
            capture_output=True, text=True, timeout=timeout,
            cwd=work_dir, env=_LOCAL_TOOL_ENV)
    except subprocess.TimeoutExpired:
        # Return a fake CompletedProcess with error
        return subprocess.CompletedProcess(
            cmd, returncode=1, stdout="", stderr=f"TIMEOUT after {timeout}s")


def _run_docker(work_dir: str, cmd: str, timeout: int = 300,
                image: str | None = None):
    """Run cmd inside a docker image with work_dir mounted as /work."""
    abs_work_dir = os.path.abspath(work_dir)
    full = [
        "docker", "run", "--rm",
        "-v", f"{abs_work_dir}:/work",
        "-w", "/work",
        image or SC_IMAGE, "bash", "-c", cmd,
    ]
    return subprocess.run(full, capture_output=True, text=True, timeout=timeout)


def _pymtl3_to_verilog(source_code: str, work_dir: str):
    """Convert PyMTL3 Python code to Verilog.  Returns (top, verilog, error)."""
    import glob as _glob
    m = re.search(r'^class\s+(\w+)\s*\(', source_code, re.MULTILINE)
    if not m:
        return None, None, "No class definition found in PyMTL3 code"
    top_name = m.group(1)
    if re.search(r'^class\s+top_module\s*\(', source_code, re.MULTILINE):
        top_name = "top_module"                    # the prompt's contract name
    script = os.path.join(work_dir, "_pymtl3_convert.py")
    with open(script, "w") as f:
        f.write(f"""import sys, os
os.chdir({repr(work_dir)})
from pymtl3 import *
from pymtl3.passes.backends.verilog import VerilogTranslationPass

{source_code}

dut = {top_name}()
dut.elaborate()
dut.set_metadata(VerilogTranslationPass.enable, True)
dut.apply(VerilogTranslationPass())
""")
    r = subprocess.run([sys.executable, script],
                       capture_output=True, text=True, timeout=120, cwd=work_dir)
    if r.returncode != 0:
        return None, None, (r.stderr or r.stdout)[:2000]

    vfiles = _glob.glob(os.path.join(work_dir, "*.v"))
    if not vfiles:
        return None, None, "PyMTL3 translation produced no .v file"
    with open(vfiles[0]) as f:
        verilog = f.read()
    actual_top = extract_top_module(verilog) or top_name
    return actual_top, verilog, None


def _chisel_to_verilog(source_code: str, work_dir: str):
    """Convert Chisel Scala code to Verilog via docker SBT.  Returns (top, verilog, error).
    Note: requires internet access on first run for SBT dependency download."""
    import glob as _glob
    m = re.search(r'class\s+(\w+)\s+extends\s+(?:Module|RawModule|BlackBox)', source_code)
    if not m:
        return None, None, "No Chisel Module class found (expected 'class X extends Module')"
    top_name = m.group(1)
    if re.search(r'class\s+TopModule\s+extends\s+(?:Module|RawModule)', source_code):
        top_name = "TopModule"                     # the prompt's contract name
    proj = os.path.join(work_dir, "_chisel_proj")
    src_dir = os.path.join(proj, "src", "main", "scala")
    os.makedirs(src_dir, exist_ok=True)

    with open(os.path.join(proj, "build.sbt"), "w") as f:
        f.write(
            'scalaVersion := "2.13.12"\n'
            'libraryDependencies += "edu.berkeley.cs" %% "chisel3" % "3.6.1"\n'
            'addCompilerPlugin("edu.berkeley.cs" %% "chisel3-plugin" % "3.6.1" cross CrossVersion.full)\n'
        )
    with open(os.path.join(src_dir, "Main.scala"), "w") as f:
        f.write(f"""import chisel3._
import chisel3.stage.ChiselStage

{source_code}

object Main extends App {{
  (new ChiselStage).emitVerilog(new {top_name}(), Array("--target-dir", "."))
}}
""")
    r = _run_local(proj, "sbt -batch run", timeout=600)
    if r.returncode != 0:
        return None, None, (r.stderr or r.stdout)[:2000]

    vfiles = _glob.glob(os.path.join(proj, "*.v"))
    if not vfiles:
        return None, None, "Chisel/SBT compilation produced no .v file"
    with open(vfiles[0]) as f:
        verilog = f.read()
    actual_top = extract_top_module(verilog) or top_name
    return actual_top, verilog, None


def _bambu_c_to_verilog(source_code: str, work_dir: str):
    """Convert C code to Verilog via local Bambu HLS.  Returns (top, verilog, error)."""
    import glob as _glob
    m = re.search(
        r'\b(?:void|int|unsigned|long|short|char|float|double)\s+(\w+)\s*\(',
        source_code)
    if not m:
        return None, None, "Cannot find top function in C code"
    top_fn = m.group(1)
    if re.search(r'\b(?:void|int|unsigned|long|short|char|float|double|uint\d+_t|int\d+_t|bool|_Bool)\s+top_module\s*\(', source_code):
        top_fn = "top_module"                      # the prompt's contract name

    c_file = os.path.join(work_dir, "top.c")
    with open(c_file, "w") as f:
        f.write(source_code)

    # Create stub for missing gnu/stubs-32.h (Bambu's clang needs it)
    stub_dir = os.path.join(work_dir, "_include", "gnu")
    os.makedirs(stub_dir, exist_ok=True)
    with open(os.path.join(stub_dir, "stubs-32.h"), "w") as f:
        f.write("/* stub */\n")
    include_dir = os.path.join(work_dir, "_include")
    r = _run_local(work_dir, f"bambu top.c --top-fname={top_fn} -I{include_dir}",
                   timeout=300)
    if r.returncode != 0:
        return None, None, (r.stderr or r.stdout)[:2000]

    vfiles = _glob.glob(os.path.join(work_dir, "*.v"))
    if not vfiles:
        return None, None, "Bambu produced no output .v file"
    with open(vfiles[0]) as f:
        verilog = f.read()
    actual_top = bambu_top_module(verilog, top_fn)
    return actual_top, verilog, None


def bambu_top_module(verilog: str, top_fn: str) -> str:
    """The module Bambu generated for C function `top_fn`.

    Bambu's output starts with library cells (e.g. `constant_value`, which carries a `top`
    attribute), so the first module in the file is not the design.  The design is the module
    named after the C function; Bambu also emits `_<fn>` and `controller_<fn>` for it.
    """
    mods = set(re.findall(r"^module\s+(\w+)", verilog, re.M))
    if top_fn in mods:
        return top_fn
    tops = sorted(m for m in mods if "_" + m in mods and "controller_" + m in mods)
    if len(tops) == 1:
        return tops[0]
    raise ValueError("cannot identify the Bambu top module among %d modules" % len(mods))


def _bluespec_to_verilog(source_code: str, work_dir: str):
    """Convert Bluespec BSV to Verilog via local BSC.  Returns (top, verilog, error)."""
    m = re.search(r'\bmodule\s+(mk\w+)', source_code)
    if not m:
        return None, None, "Cannot find Bluespec top module (expected 'module mkXxx')"
    top_name = m.group(1)
    if re.search(r'\bmodule\s+mkTop\b', source_code):
        top_name = "mkTop"                         # the prompt's contract name

    pkg_match = re.search(r'^\s*package\s+(\w+)\s*;', source_code, re.MULTILINE)
    bsv_name = pkg_match.group(1) if pkg_match else "Top"
    bsv_file = os.path.join(work_dir, f"{bsv_name}.bsv")
    with open(bsv_file, "w") as f:
        f.write(source_code)

    r = _run_local(work_dir, f"bsc -verilog -g {top_name} -u {bsv_name}.bsv",
                   timeout=300)
    if r.returncode != 0:
        return None, None, (r.stderr or r.stdout)[:2000]

    vf = os.path.join(work_dir, f"{top_name}.v")
    if not os.path.exists(vf):
        return None, None, "BSC produced no output .v file"
    with open(vf) as f:
        verilog = f.read()
    return top_name, verilog, None


def _vhdl_to_verilog(source_code: str, work_dir: str, prefer: str | None = None):
    """Convert VHDL to Verilog via GHDL synth (docker).  Returns (top, verilog, error)."""
    import glob as _glob
    top_name = extract_top_module_vhdl(source_code, prefer)
    if not top_name:
        return None, None, "Cannot find entity name in VHDL code"

    vhd_file = os.path.join(work_dir, f"{top_name}.vhd")
    with open(vhd_file, "w") as f:
        f.write(source_code)

    r = _run_local(work_dir,
                   f"ghdl -a --std=08 -fsynopsys {top_name}.vhd && "
                   f"ghdl synth --std=08 -fsynopsys --out=verilog {top_name} > {top_name}.v",
                   timeout=120)
    if r.returncode != 0:
        return None, None, (r.stderr or r.stdout)[:2000]

    vf = os.path.join(work_dir, f"{top_name}.v")
    if not os.path.exists(vf) or os.path.getsize(vf) == 0:
        return None, None, "GHDL produced no Verilog output"
    with open(vf) as f:
        verilog = f.read()
    actual_top = extract_top_module(verilog) or top_name
    return actual_top, verilog, None


def _preprocess(source_code: str, fmt: str, work_dir: str):
    """Dispatch format-specific conversion.
    Returns (design_code, top_module, file_ext, error).
    design_code is the content to write to file (Verilog or VHDL source).
    """
    if fmt == "verilog":
        return source_code, extract_top_module(source_code), ".v", None
    if fmt == "vhdl":
        return source_code, extract_top_module_vhdl(source_code), ".vhd", None
    if fmt == "pymtl3":
        top, verilog, err = _pymtl3_to_verilog(source_code, work_dir)
        return verilog, top, ".v", err
    if fmt == "chisel":
        top, verilog, err = _chisel_to_verilog(source_code, work_dir)
        return verilog, top, ".v", err
    if fmt == "bambu_c":
        top, verilog, err = _bambu_c_to_verilog(source_code, work_dir)
        return verilog, top, ".v", err
    if fmt == "bluespec":
        top, verilog, err = _bluespec_to_verilog(source_code, work_dir)
        return verilog, top, ".v", err
    return None, None, ".v", f"Unknown format: {fmt}"


def _manifest_get(mdata: dict, *keys):
    """Traverse nested manifest dict: mdata['key1']['key2']['value']."""
    node = mdata
    for k in keys:
        if not isinstance(node, dict):
            return None
        node = node.get(k)
    if isinstance(node, dict):
        return node.get("value")
    return node


def collect_metrics_from_manifest(manifest_path: str, steps=FLOW_STEPS,
                                  step_metrics=STEP_METRICS) -> dict:
    """
    Read all metrics and statuses from the SC manifest JSON file.

    SC writes this as '{design}.pkg.json' (e.g. top_module.pkg.json).
    The schema stores per-node data under an extra 'node' level:
      mdata["record"]["status"]["node"][step]["0"]["value"]
      mdata["metric"][key]["node"][step]["0"]["value"]

    Returns flat dict: {"{step}__{metric}": value, ...}
    """
    data = {}
    if not manifest_path or not os.path.exists(manifest_path):
        return data

    with open(manifest_path, encoding="utf-8") as f:
        mdata = json.load(f)

    for step in steps:
        step_key = step.replace(".", "_")

        # Status: record -> status -> node -> step -> "0" -> value
        status = None
        try:
            status = mdata["record"]["status"]["node"][step]["0"]["value"]
        except (KeyError, TypeError):
            pass
        data[f"{step_key}__status"] = status

        # Start/end times
        for tfield in ("starttime", "endtime"):
            val = None
            try:
                val = mdata["record"][tfield]["node"][step]["0"]["value"]
            except (KeyError, TypeError):
                pass
            data[f"{step_key}__{tfield}"] = val

        # Metrics: metric -> key -> node -> step -> "0" -> value
        for col, sc_key in step_metrics.items():
            val = None
            try:
                val = mdata["metric"][sc_key]["node"][step]["0"]["value"]
            except (KeyError, TypeError):
                pass
            data[f"{step_key}__{col}"] = val

    return data


def collect_metrics_from_project(project, steps=FLOW_STEPS,
                                 step_metrics=STEP_METRICS) -> dict:
    """
    Fallback: read metrics from in-memory project object.
    Less reliable than manifest for completed runs (multiprocessing sync issues).
    Use the pkg.json manifest whenever possible instead.
    """
    data = {}
    for step in steps:
        step_key = step.replace(".", "_")
        for field, label in [
            ("status",    "__status"),
            ("starttime", "__starttime"),
            ("endtime",   "__endtime"),
        ]:
            try:
                val = project.get("record", field, step=step, index="0")
            except Exception:
                val = None
            data[f"{step_key}{label}"] = val

        for col, sc_key in step_metrics.items():
            try:
                val = project.get("metric", sc_key, step=step, index="0")
            except Exception:
                val = None
            data[f"{step_key}__{col}"] = val
    return data


def parse_nextpnr_log(build_dir: str, top_module: str) -> dict:
    """Parse NextPNR apr.log for detailed FPGA resource utilisation.

    Extracts LC breakdown (LUT4-only, LUT4+DFF, DFF-only, CARRY),
    device utilisation (LC, RAM, IO, DSP, SPRAM, PLL), and timing.
    """
    data: dict = {}
    log_path = os.path.join(build_dir, top_module, "job0", "apr", "0", "apr.log")
    if not os.path.exists(log_path):
        return data

    with open(log_path, encoding="utf-8", errors="ignore") as f:
        text = f.read()

    # LC breakdown: "N LCs used as <type>"
    for pat, key in [
        (r"(\d+)\s+LCs used as LUT4 only",      "lc_lut4_only"),
        (r"(\d+)\s+LCs used as LUT4 and DFF",    "lc_lut4_dff"),
        (r"(\d+)\s+LCs used as DFF only",         "lc_dff_only"),
        (r"(\d+)\s+LCs used as CARRY only",       "lc_carry_only"),
        (r"(\d+)\s+LUTs merged into carry LCs",   "lc_carry_lut"),
        (r"(\d+)\s+LCs used to legalise carry",   "lc_carry_legal"),
    ]:
        m = re.search(pat, text)
        if m:
            data[key] = int(m.group(1))

    # Device utilisation table: "RESOURCE:  used/  total  pct%"
    for pat, key in [
        (r"ICESTORM_LC:\s+(\d+)/\s*(\d+)",    "ice_lc"),
        (r"ICESTORM_RAM:\s+(\d+)/\s*(\d+)",   "ice_ram"),
        (r"SB_IO:\s+(\d+)/\s*(\d+)",          "ice_io"),
        (r"SB_GB:\s+(\d+)/\s*(\d+)",          "ice_gb"),
        (r"ICESTORM_PLL:\s+(\d+)/\s*(\d+)",   "ice_pll"),
        (r"ICESTORM_DSP:\s+(\d+)/\s*(\d+)",   "ice_dsp"),
        (r"ICESTORM_SPRAM:\s+(\d+)/\s*(\d+)", "ice_spram"),
        (r"ICESTORM_HFOSC:\s+(\d+)/\s*(\d+)", "ice_hfosc"),
        (r"ICESTORM_LFOSC:\s+(\d+)/\s*(\d+)", "ice_lfosc"),
        (r"SB_I2C:\s+(\d+)/\s*(\d+)",         "ice_i2c"),
        (r"SB_SPI:\s+(\d+)/\s*(\d+)",         "ice_spi"),
    ]:
        m = re.search(pat, text)
        if m:
            used, total = int(m.group(1)), int(m.group(2))
            data[f"{key}_used"] = used
            data[f"{key}_total"] = total
            data[f"{key}_pct"] = round(100 * used / total, 2) if total else 0

    # Timing: "N.NN ns logic, N.NN ns routing"
    m = re.search(r"([\d.]+)\s*ns logic,\s*([\d.]+)\s*ns routing", text)
    if m:
        data["timing_logic_ns"] = float(m.group(1))
        data["timing_routing_ns"] = float(m.group(2))
        data["timing_total_ns"] = round(float(m.group(1)) + float(m.group(2)), 3)

    # Fmax from NextPNR: "Max frequency for clock 'clk': N.NN MHz"
    m = re.search(r"Max frequency for clock\s+'[^']+'\s*:\s*([\d.]+)\s*MHz", text)
    if m:
        data["nextpnr_fmax_mhz"] = float(m.group(1))

    return data


# FPGA target configs
FPGA_TARGETS = {
    "ice40": {
        "yosys_cmd": "synth_ice40",
        "nextpnr": "nextpnr-ice40",
        "nextpnr_args": ["--up5k", "--package", "sg48", "--pcf-allow-unconstrained"],
        "output_flag": "--asc",
        "io_budget": 96,          # SG48 package
        # canonical name -> key in nextpnr's "Device utilisation" block
        "res_map": {
            "lc": "ICESTORM_LC", "bram": "ICESTORM_RAM", "io": "SB_IO",
            "pll": "ICESTORM_PLL", "dsp": "ICESTORM_DSP",
            "spram": "ICESTORM_SPRAM",
        },
    },
    "ecp5": {
        "yosys_cmd": "synth_ecp5",
        "nextpnr": "nextpnr-ecp5",
        "nextpnr_args": ["--85k", "--package", "CABGA381"],
        "output_flag": "--textcfg",
        "io_budget": 365,         # CABGA381 package
        "res_map": {
            "lc": "TRELLIS_COMB", "ff": "TRELLIS_FF", "bram": "DP16KD",
            "io": "TRELLIS_IO", "pll": "EHXPLLL", "dsp": "MULT18X18D",
            "alu": "ALU54B",
        },
    },
}


# ── FPGA failure taxonomy ─────────────────────────────────────────────────────
# Ordered: first match wins. Distinguishing pin-budget failures from genuine
# design failures is the whole point -- see io_harness.py for why.
_FAIL_PATTERNS = [
    ("io_exhaustion",  r"(?:Unable to (?:find a placement location for|place) cell\s+'[^']*"
                       r"(?:\$sb_io|\$tr_io)'|no BELs remaining to implement cell type "
                       r"'(?:SB_IO|TRELLIS_IO)')"),
    ("bram_exhaustion", r"no BELs remaining to implement cell type "
                        r"'(?:ICESTORM_RAM|DP16KD|ICESTORM_SPRAM)'"),
    ("dsp_exhaustion",  r"no BELs remaining to implement cell type "
                        r"'(?:ICESTORM_DSP|MULT18X18D|ALU54B)'"),
    ("logic_exhaustion", r"(?:no BELs remaining|Unable to (?:find a placement location for|place) cell)"),
    ("routing_congestion", r"(?:Routing failed|Failed to route|unable to route)"),
    ("comb_loop",      r"(?:combinational loop|combinatorial loop|Visited AIG node more than once)"),
    ("timing_fail",    r"FAIL at [\d.]+\s*MHz"),
    ("latch_in_always_comb", r"Latch inferred for signal .* from always_comb"),
    ("multiple_drivers", r"(?:conflicting drivers|multiple drivers)"),
    # Source that never parsed: an artifact of code extraction from the LLM
    # response (e.g. a stray markdown language tag), not a design defect.
    ("syntax_error",   r"(?:syntax error|Parser error|unexpected TOK_)"),
    ("unresolved_module", r"(?:Module .* not found|referenced in module)"),
]

# Yosys prefixes some errors with "<file>:<line>: "; nextpnr does not.
_ERR_RE = re.compile(r"^(?:.*?:\d+:\s*)?ERROR:\s*(.*)$", re.M)


def classify_fpga_error(yosys_log: str, nextpnr_log: str) -> tuple[str, str]:
    """Return (kind, representative message) for a failed FPGA run.

    Reads the on-disk logs rather than a truncated tail of stdout, so the
    classification survives regardless of how long the tool's resource dump is.
    """
    def _errors(path):
        if not path or not os.path.exists(path):
            return "", []
        with open(path, encoding="utf-8", errors="ignore") as f:
            t = f.read()
        return t, _ERR_RE.findall(t)

    for path in (nextpnr_log, yosys_log):
        text, errs = _errors(path)
        if not text:
            continue
        probe = "\n".join(errs) if errs else text
        for kind, pat in _FAIL_PATTERNS:
            if re.search(pat, probe, re.I):
                m = re.search(pat, probe, re.I)
                line = errs[-1] if errs else m.group(0)
                return kind, line[:300]
        if errs:
            return "other", errs[-1][:300]
    return "unknown", ""


def _nextpnr_run(cfg: dict, json_out: str, pnr_out: str, work_dir: str,
                 log_path: str, freq: float | None = None, timeout: int = 300):
    """One nextpnr invocation. Returns (returncode, log_text)."""
    cmd = [cfg["nextpnr"], *cfg["nextpnr_args"],
           "--json", json_out, cfg["output_flag"], pnr_out]
    if freq is not None:
        cmd += ["--freq", f"{freq:g}"]
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout,
                       cwd=work_dir, env=_LOCAL_TOOL_ENV)
    text = r.stdout + r.stderr
    with open(log_path, "w") as f:
        f.write(text)
    return r.returncode, text


def _fmax_binary_search(cfg, json_out, pnr_out, work_dir, lo=10.0, hi=400.0,
                        iters=7, timeout=300) -> tuple[float | None, float | None]:
    """Search for the highest constraint at which place-and-route still closes.

    Returns (closing_constraint, achieved_fmax).

    The constraint is what the search converges on, and it is quantized to the
    search tree's leaves -- with 7 iterations only ~2^7 distinct values are
    reachable, which is far too coarse to compare designs against each other.
    The achieved figure is nextpnr's own reported maximum frequency taken from
    the *constrained* run that closed, which is continuous and is what should be
    reported as a result. Running unconstrained would instead report whatever
    placement the tool happened to produce against its default target.
    """
    best_constraint = None
    best_fmax = None
    log_tmp = os.path.join(work_dir, "_fmax_probe.log")
    for _ in range(iters):
        mid = round((lo + hi) / 2, 1)
        try:
            rc, text = _nextpnr_run(cfg, json_out, pnr_out, work_dir, log_tmp,
                                    freq=mid, timeout=timeout)
        except subprocess.TimeoutExpired:
            rc, text = 1, ""
        if rc == 0:
            best_constraint = mid
            fm = re.findall(
                r"Max frequency for clock\s+'[^']+'\s*:\s*([\d.]+)\s*MHz", text)
            if fm:
                best_fmax = min(float(x) for x in fm)
            lo = mid
        else:
            hi = mid
        if hi - lo < 2.0:
            break
    return best_constraint, best_fmax


def _run_fpga_local(verilog_path: str, top_module: str, work_dir: str,
                    fpga_target: str = "ice40", io_harness: bool = False,
                    target_freq: float | None = None,
                    fmax_search: bool = False) -> dict:
    """Run Yosys + NextPNR directly (no SC). Returns metrics dict.

    io_harness   -- wrap the DUT in a fixed 5-pin scan harness so that
                    place-and-route measures synthesizability rather than
                    whether the benchmark's top-level ports fit the package.
    target_freq  -- constrain place-and-route to this MHz; the run counts as a
                    failure if timing does not close.
    fmax_search  -- additionally binary-search the highest closing frequency.
    """
    result = {"flow_ok": False, "last_ok_step": None, "error_msg": "",
              "fpga_target": fpga_target, "harness_applied": False}

    # Per-configuration subdirectory: iCE40 and ECP5 runs previously shared a
    # work directory and overwrote each other's logs, making failures
    # unattributable. Harnessed and bare runs must stay separate for the same
    # reason.
    work_dir = os.path.join(os.path.abspath(work_dir),
                            fpga_target + ("_harness" if io_harness else "_bare"))
    os.makedirs(work_dir, exist_ok=True)
    verilog_path = os.path.abspath(verilog_path)
    import glob as _glob, shutil as _shutil
    _mems = sorted(_glob.glob(os.path.join(os.path.dirname(verilog_path), "*.mem")))
    for _m in _mems:
        _shutil.copy(_m, work_dir)
    if _mems:
        # Bambu's memory modules default MEMORY_INIT_file to "array.mem" (two-port ones to
        # "array_a.mem"/"array_b.mem"), and Yosys reads those defaults when it parses the module,
        # although every instance names its own file.  Give each default a placeholder.
        import re as _re
        for _d in set(_re.findall(r'"(array(?:_[ab])?\.mem)"', open(verilog_path, errors="replace").read())) | {"array.mem"}:
            if not os.path.exists(os.path.join(work_dir, _d)):
                _shutil.copy(_mems[0], os.path.join(work_dir, _d))

    cfg = FPGA_TARGETS.get(fpga_target, FPGA_TARGETS["ice40"])
    log_syn = os.path.join(work_dir, "yosys.log")
    log_apr = os.path.join(work_dir, "nextpnr.log")

    # ── DUT-only resource stats (independent of the harness) ────────────────
    synth_top = top_module
    extra_sources: list[str] = []
    try:
        result.update(_ioh.dut_stats(verilog_path, top_module, work_dir,
                                     fpga_target, env=_LOCAL_TOOL_ENV))
    except Exception as e:
        result["dut_stats_error"] = f"{type(e).__name__}: {e}"[:200]

    if io_harness:
        try:
            ports = _ioh.get_ports(verilog_path, top_module, work_dir,
                                   env=_LOCAL_TOOL_ENV)
            src, info = _ioh.build_harness(top_module, ports)
            hpath = os.path.join(work_dir, "harness.v")
            with open(hpath, "w") as f:
                f.write(src)
            extra_sources.append(hpath)
            synth_top = _ioh.HARNESS_TOP
            result.update(info)
        except Exception as e:
            # Designs we cannot wrap (inout ports, unparseable header) fall back
            # to the bare flow; the reason is recorded so they can be excluded.
            result["harness_skipped"] = f"{type(e).__name__}: {e}"[:200]

    # ── Step 1: Yosys synthesis ─────────────────────────────────────────────
    json_out = os.path.join(work_dir, f"{synth_top}.json")
    yosys_tcl = os.path.join(work_dir, "synth.ys")
    with open(yosys_tcl, "w") as f:
        f.write(f"read_verilog -sv {verilog_path}\n")
        for s in extra_sources:
            f.write(f"read_verilog -sv {s}\n")
        f.write(f"{cfg['yosys_cmd']} -top {synth_top} -json {json_out}\n")
    r = subprocess.run(
        ["yosys", "-s", yosys_tcl],
        capture_output=True, text=True, timeout=120,
        cwd=work_dir, env=_LOCAL_TOOL_ENV)
    with open(log_syn, "w") as f:
        f.write(r.stdout + r.stderr)
    if r.returncode != 0 or not os.path.exists(json_out):
        result["error_msg"] = f"Yosys synthesis failed: {(r.stdout + r.stderr)[-500:]}"
        result["fpga_fail_kind"], result["fpga_fail_msg"] = \
            classify_fpga_error(log_syn, "")
        return result
    result["last_ok_step"] = "syn_fpga"

    # ── Step 2: NextPNR place-and-route ─────────────────────────────────────
    pnr_out = os.path.join(work_dir, f"{synth_top}.pnr_out")
    rc, text = _nextpnr_run(cfg, json_out, pnr_out, work_dir, log_apr,
                            freq=target_freq)
    if rc != 0:
        result["error_msg"] = f"NextPNR failed: {text[-500:]}"
        result["fpga_fail_kind"], result["fpga_fail_msg"] = \
            classify_fpga_error(log_syn, log_apr)
        return result

    result["flow_ok"] = True
    result["last_ok_step"] = "apr"
    result.update(parse_nextpnr_log_file(log_apr, fpga_target))
    if target_freq is not None:
        result["target_freq_mhz"] = target_freq
        result["timing_closed"] = True

    # ── Step 3: optional constrained-Fmax search ────────────────────────────
    if fmax_search:
        try:
            constraint, achieved = _fmax_binary_search(
                cfg, json_out, pnr_out, work_dir)
            result["fmax_closing_constraint_mhz"] = constraint
            result["fmax_constrained_mhz"] = achieved
        except Exception as e:
            result["fmax_search_error"] = str(e)[:200]

    return result


# Matches e.g. "Info: \t          TRELLIS_IO:       5/    365     1%"
_UTIL_RE = re.compile(
    r"^(?:Info:)?\s*([A-Z][A-Z0-9_]*):\s*(\d+)\s*/\s*(\d+)\s+(\d+)\s*%", re.M)


def parse_nextpnr_log_file(log_path: str, fpga_target: str = "ice40") -> dict:
    """Parse a NextPNR log into resource, timing, and Fmax metrics.

    The device-utilisation block is parsed generically and then mapped to
    target-independent `res_*` keys, so ECP5 (TRELLIS_*/DP16KD/MULT18X18D) is
    covered as well as iCE40. Legacy `ice_*` keys are still emitted for iCE40
    so existing result CSVs stay comparable.
    """
    data: dict = {}
    if not os.path.exists(log_path):
        return data
    with open(log_path, encoding="utf-8", errors="ignore") as f:
        text = f.read()

    cfg = FPGA_TARGETS.get(fpga_target, FPGA_TARGETS["ice40"])

    # iCE40 prints an LC role breakdown; ECP5 has no equivalent.
    for pat, key in [
        (r"(\d+)\s+LCs used as LUT4 only",       "lc_lut4_only"),
        (r"(\d+)\s+LCs used as LUT4 and DFF",    "lc_lut4_dff"),
        (r"(\d+)\s+LCs used as DFF only",        "lc_dff_only"),
        (r"(\d+)\s+LCs used as CARRY only",      "lc_carry_only"),
    ]:
        m = re.search(pat, text)
        if m:
            data[key] = int(m.group(1))

    raw = {m.group(1): (int(m.group(2)), int(m.group(3)))
           for m in _UTIL_RE.finditer(text)}

    def _emit(prefix: str, canon: str, used: int, total: int):
        data[f"{prefix}{canon}_used"] = used
        data[f"{prefix}{canon}_total"] = total
        data[f"{prefix}{canon}_pct"] = round(100 * used / total, 2) if total else 0

    for canon, devkey in cfg.get("res_map", {}).items():
        if devkey in raw:
            used, total = raw[devkey]
            _emit("res_", canon, used, total)
            if fpga_target == "ice40":
                _emit("ice_", {"lc": "lc", "bram": "ram", "io": "io", "pll": "pll",
                               "dsp": "dsp", "spram": "spram"}[canon], used, total)

    m = re.search(r"([\d.]+)\s*ns logic,\s*([\d.]+)\s*ns routing", text)
    if m:
        data["timing_logic_ns"] = float(m.group(1))
        data["timing_routing_ns"] = float(m.group(2))
        data["timing_total_ns"] = round(float(m.group(1)) + float(m.group(2)), 3)

    fm = re.findall(r"Max frequency for clock\s+'[^']+'\s*:\s*([\d.]+)\s*MHz", text)
    if fm:
        # Several clocks / several reports: the design is bounded by the slowest.
        data["nextpnr_fmax_mhz"] = min(float(x) for x in fm)

    return data


def run_design(task_id: str, source_code: str, workdir_base: str,
               row_index: int = -1, fmt: str = "verilog",
               target: str = "asic") -> dict:
    """
    Run one design through FPGA (Yosys + NextPNR, local) or ASIC (SC Docker) flow.
    Returns a flat dict of all collected data.
    """
    category = _IDX2CAT.get(row_index, "Unknown")
    is_sequential = category in SEQUENTIAL_CATEGORIES

    # Ensure local tools are in PATH
    os.environ.update(_LOCAL_TOOL_ENV)

    result = {
        "task_id":       task_id,
        "row_index":     row_index + 1,   # 1-based, matches category_mapping
        "category":      category,
        "is_sequential": is_sequential,
        "top_module":    None,
        "sim_pass":      None,   # None = no testbench, True/False = sim result
        "sim_detail":    "",
        "flow_ok":       False,
        "last_ok_step":  None,
        "error_msg":     "",
        "convert_sec":   0.0,    # time for format conversion (Chisel/BSC/Bambu/PyMTL3)
        "sim_sec":       0.0,    # time for iverilog simulation
        "fpga_sec":      0.0,    # time for SC FPGA flow (Yosys + NextPNR)
        "total_sec":     0.0,    # end-to-end wallclock
        "elapsed_sec":   0.0,    # kept for backward compat
        "manifest_path": None,
    }

    t_start = time.time()

    work_dir = os.path.join(workdir_base, task_id)
    os.makedirs(work_dir, exist_ok=True)

    t_conv = time.time()
    design_code, top_module, file_ext, pre_err = _preprocess(source_code, fmt, work_dir)
    result["convert_sec"] = round(time.time() - t_conv, 2)

    if pre_err:
        result["error_msg"] = pre_err
        result["total_sec"] = round(time.time() - t_start, 1)
        return result
    if not top_module:
        result["error_msg"] = f"Cannot extract top module from {fmt} code"
        result["total_sec"] = round(time.time() - t_start, 1)
        return result
    result["top_module"] = top_module

    # ── Simulation: run iverilog testbench on converted Verilog ──────────
    if design_code and file_ext == ".v":
        t_sim = time.time()
        sim_pass, sim_detail = run_simulation(design_code, task_id, top_module)
        result["sim_sec"] = round(time.time() - t_sim, 2)
        result["sim_pass"] = sim_pass
        result["sim_detail"] = sim_detail

    design_file = os.path.join(work_dir, f"{top_module}{file_ext}")
    if os.path.exists(design_file):
        try:
            os.remove(design_file)
        except OSError:
            pass
    with open(design_file, "w") as f:
        f.write(design_code)

    t0 = time.time()

    # ── FPGA: direct Yosys + NextPNR (no SC scheduler) ──────────────────
    if target in ("fpga", "fpga-ecp5"):
        fpga_target = "ecp5" if target == "fpga-ecp5" else "ice40"
        fpga_result = _run_fpga_local(design_file, top_module, work_dir,
                                       fpga_target=fpga_target)
        result["fpga_sec"] = round(time.time() - t0, 2)
        result["elapsed_sec"] = result["fpga_sec"]
        result["total_sec"] = round(time.time() - t_start, 2)
        result["flow_ok"] = fpga_result["flow_ok"]
        result["last_ok_step"] = fpga_result.get("last_ok_step")
        result["error_msg"] = fpga_result.get("error_msg", "")
        # Merge NextPNR metrics
        for k, v in fpga_result.items():
            if k not in result:
                result[k] = v
        return result

    # ── ASIC: use SC (Docker) ──────────────────────────────────────────
    build_dir = os.path.join(work_dir, "build")
    import shutil
    if os.path.exists(build_dir):
        shutil.rmtree(build_dir, ignore_errors=True)

    project = None
    try:
        from siliconcompiler import Design

        design = Design(top_module)
        design.set_dataroot(top_module, work_dir)
        design.set_topmodule(top_module, fileset="rtl")
        design.add_file(f"{top_module}{file_ext}", dataroot=top_module, fileset="rtl")

        if target.startswith("fpga"):
            from siliconcompiler import FPGA
            from siliconcompiler.fpgas.lattice_ice40 import ICE40Up5k_sg48
            from siliconcompiler.flows.fpgaflow import FPGANextPNRFlow

            project = FPGA(design)
            project.add_fileset(["rtl"])
            project.set_fpga(ICE40Up5k_sg48())

            if fmt == "vhdl":
                from siliconcompiler.flows.fpgaflow import VHDLFPGANextPNRFlow
                from siliconcompiler.tools.ghdl.convert import ConvertTask
                project.set_flow(VHDLFPGANextPNRFlow())
                ConvertTask.find_task(project).set_ghdl_usefsynopsys(True)
            else:
                project.set_flow(FPGANextPNRFlow())

            # Local execution (no Docker) — tools found via PATH
            project.set('option', 'builddir', build_dir)
        else:
            from siliconcompiler import ASIC
            from siliconcompiler.targets import skywater130_demo

            project = ASIC(design)
            project.add_fileset(["rtl"])
            skywater130_demo(project)

            # Use VHDLASICFlow for VHDL inputs (replaces elaborate with GHDL convert)
            if fmt == "vhdl":
                from siliconcompiler.flows.asicflow import VHDLASICFlow
                from siliconcompiler.tools.ghdl.convert import ConvertTask
                project.set_flow(VHDLASICFlow())
                ConvertTask.find_task(project).set_ghdl_usefsynopsys(True)

            project.set('option', 'scheduler', 'name', 'docker')
            project.option.add_to("cts.fillcell")
            project.set('option', 'builddir', build_dir)
            project.constraint.area.set_density(10)

        project.run()

    except SystemExit as e:
        result["error_msg"] = f"SystemExit({e.code})"
    except Exception as e:
        result["error_msg"] = str(e).splitlines()[0][:2000]
    finally:
        result["fpga_sec"] = round(time.time() - t0, 1)
        result["elapsed_sec"] = result["fpga_sec"]  # backward compat
        result["total_sec"] = round(time.time() - t_start, 1)

    # ── Determine manifest path (SC auto-saves as {design}.pkg.json)
    jobname = "job0"
    if project is not None:
        try:
            jobname = project.option.get_jobname()
        except Exception:
            pass
    # SC writes the manifest as "{design_name}.pkg.json" in the job directory
    manifest_path = os.path.join(build_dir, top_module, jobname, f"{top_module}.pkg.json")
    if os.path.exists(manifest_path):
        result["manifest_path"] = manifest_path

    # ── Collect metrics: prefer manifest file (reliable), fall back to in-memory
    if target.startswith("fpga"):
        steps = FPGA_FLOW_STEPS_VHDL if fmt == "vhdl" else FPGA_FLOW_STEPS
        step_metrics = FPGA_STEP_METRICS
        final_step = "apr"
    elif fmt == "vhdl":
        steps = FLOW_STEPS_VHDL
        step_metrics = STEP_METRICS
        final_step = "cts.fillcell"
    else:
        steps = FLOW_STEPS
        step_metrics = STEP_METRICS
        final_step = "cts.fillcell"

    if result["manifest_path"]:
        metrics = collect_metrics_from_manifest(result["manifest_path"],
                                                steps=steps, step_metrics=step_metrics)
    elif project is not None:
        metrics = collect_metrics_from_project(project, steps=steps,
                                               step_metrics=step_metrics)
    else:
        metrics = {}

    # ── Determine flow_ok and last_ok_step from status fields
    from siliconcompiler import NodeStatus

    def is_ok(step):
        s = metrics.get(f"{step.replace('.','_')}__status")
        return bool(s and NodeStatus.is_success(s))

    result["flow_ok"] = is_ok(final_step)

    for step in reversed(steps):
        if is_ok(step):
            result["last_ok_step"] = step
            break

    result.update(metrics)

    # ── FPGA: parse NextPNR log for detailed resource utilisation ────
    if target.startswith("fpga"):
        npnr = parse_nextpnr_log(build_dir, top_module)
        result.update(npnr)

    return result


def _timeout_result(task_id: str, row_idx: int) -> dict:
    cat = _IDX2CAT.get(row_idx, "Unknown")
    return {
        "task_id":       task_id,
        "row_index":     row_idx + 1,
        "category":      cat,
        "is_sequential": cat in SEQUENTIAL_CATEGORIES,
        "top_module":    None,
        "sim_pass":      None,
        "sim_detail":    "",
        "flow_ok":       False,
        "last_ok_step":  None,
        "error_msg":     f"TIMEOUT (>{DESIGN_TIMEOUT}s)",
        "elapsed_sec":   float(DESIGN_TIMEOUT),
        "manifest_path": None,
    }


def _design_worker(q: mp.Queue, task_id: str, source: str,
                   workdir_base: str, row_idx: int, fmt: str,
                   target: str = "asic") -> None:
    os.environ["DISPLAY"] = ""  # prevent any GUI step from blocking
    try:
        r = run_design(task_id, source, workdir_base, row_index=row_idx,
                       fmt=fmt, target=target)
    except Exception as e:
        r = _timeout_result(task_id, row_idx)
        r["error_msg"] = str(e)[:2000]
    q.put(r)


def build_fieldnames(sample_result: dict) -> list[str]:
    meta = ["task_id", "row_index", "category", "is_sequential",
            "top_module", "sim_pass", "sim_detail",
            "flow_ok", "last_ok_step",
            "error_msg", "elapsed_sec", "manifest_path"]
    step_cols = sorted(k for k in sample_result if k not in meta)
    return meta + step_cols


def main():
    parser = argparse.ArgumentParser(
        description="Batch ASIC/FPGA flow test for LLM-generated hardware designs")
    parser.add_argument("csv_path",  help="Input CSV with extracted_design column")
    parser.add_argument("--output",  default="cts_results.csv", help="Output CSV")
    parser.add_argument("--limit",   type=int, default=None,    help="Test first N designs")
    parser.add_argument("--filter-ids", default=None,
                        help="Path to file with task_ids (one per line); only run those designs")
    parser.add_argument("--jobs",    type=int, default=1,       help="Parallel jobs (default 1)")
    parser.add_argument("--workdir", default=None,
                        help="Root work/build directory (default: ./sc_cts_work)")
    parser.add_argument("--format",  default="verilog",
                        choices=["verilog", "vhdl", "pymtl3", "chisel", "bambu_c", "bluespec"],
                        help="Input HDL format (default: verilog)")
    parser.add_argument("--target",  default="fpga",
                        choices=["asic", "fpga", "fpga-ecp5"],
                        help="Target: fpga (iCE40UP5K), fpga-ecp5 (ECP5-85K), asic (Skywater130)")
    parser.add_argument("--db", default=None,
                        help="SQLite database path (enables resume + parallel-safe writes)")
    args = parser.parse_args()

    rows = []
    with open(args.csv_path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            rows.append(row)

    if args.filter_ids:
        with open(args.filter_ids) as f:
            valid_ids = set(line.strip() for line in f if line.strip())
        rows = [r for r in rows if r.get("task_id") in valid_ids]

    if args.limit:
        rows = rows[:args.limit]

    workdir_base = args.workdir or os.path.join(
        os.path.dirname(os.path.abspath(args.csv_path)), "sc_cts_work")
    os.makedirs(workdir_base, exist_ok=True)

    # SQLite database for parallel-safe writes + resume
    db = None
    csv_source = os.path.basename(args.csv_path)
    if args.db:
        from evaldb import EvalDB
        db = EvalDB(args.db)
        # Skip already-completed designs
        done_ids = db.get_completed_ids(csv_source, phase="fpga" if args.target.startswith("fpga") else "any")
        before = len(rows)
        rows = [r for r in rows if r.get("task_id") not in done_ids]
        if before > len(rows):
            print(f"Skipping {before - len(rows)} already-completed designs (resume)")

    print(f"Designs : {len(rows)}")
    print(f"Format  : {args.format}")
    print(f"Target  : {args.target}")
    print(f"Jobs    : {args.jobs}")
    print(f"Work dir: {workdir_base}")
    print(f"Output  : {args.output}")
    if db:
        print(f"DB      : {args.db}")
    print()

    results = []

    def run_one(row_idx_row):
        row_idx, row = row_idx_row
        task_id = row.get("task_id", "unknown")
        source  = row.get("extracted_design") or row.get("extracted_code", "")
        cat = _IDX2CAT.get(row_idx, "Unknown")
        print(f"  [{task_id}] ({cat}) starting...", flush=True)

        if args.target.startswith("fpga"):
            # FPGA: direct call in thread (no multiprocessing, no SC)
            try:
                r = run_design(task_id, source, workdir_base, row_index=row_idx,
                               fmt=args.format, target=args.target)
            except Exception as e:
                r = _timeout_result(task_id, row_idx)
                r["error_msg"] = str(e)[:2000]
        else:
            # ASIC: use multiprocessing for SC isolation
            q = mp.Queue()
            p = mp.Process(target=_design_worker,
                           args=(q, task_id, source, workdir_base, row_idx,
                                 args.format, args.target))
            p.start()
            p.join(DESIGN_TIMEOUT)
            if p.is_alive():
                p.terminate()
                p.join(5)
                if p.is_alive():
                    p.kill()
                    p.join()
                r = _timeout_result(task_id, row_idx)
            else:
                try:
                    r = q.get_nowait()
                except Exception:
                    r = _timeout_result(task_id, row_idx)
                    r["error_msg"] = "worker exited without result"

        status = "OK " if r["flow_ok"] else f"FAIL(last={r['last_ok_step'] or 'none'})"
        sim_tag = ""
        if r.get("sim_pass") is True:
            sim_tag = " sim=PASS"
        elif r.get("sim_pass") is False:
            sim_tag = " sim=FAIL"
        print(f"  [{task_id}] {status}{sim_tag}  {r.get('total_sec', r.get('elapsed_sec', 0))}s  {r['error_msg'][:80]}", flush=True)

        # Write to SQLite immediately (thread-safe)
        if db:
            db.upsert_result(csv_source, task_id, r)

        return r

    indexed_rows = list(enumerate(rows))  # (0-based index, row)

    with ThreadPoolExecutor(max_workers=args.jobs) as ex:
        futures = {ex.submit(run_one, item): item for item in indexed_rows}
        for fut in as_completed(futures):
            results.append(fut.result())

    # Build fieldnames from first richly-populated result
    fieldnames = None
    for r in results:
        if len(r) > 7:
            fieldnames = build_fieldnames(r)
            break
    if not fieldnames:
        fieldnames = ["task_id", "top_module", "flow_ok", "last_ok_step",
                      "error_msg", "elapsed_sec", "manifest_path"]

    os.makedirs(os.path.dirname(os.path.abspath(args.output)), exist_ok=True)
    with open(args.output, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(results)

    # Summary
    total  = len(results)
    passed = sum(1 for r in results if r["flow_ok"])
    sim_tested = sum(1 for r in results if r.get("sim_pass") is not None)
    sim_passed = sum(1 for r in results if r.get("sim_pass") is True)
    print(f"\n=== Summary ===")
    print(f"Total : {total}")
    if sim_tested:
        print(f"Simulation: {sim_passed}/{sim_tested} passed ({100*sim_passed/sim_tested:.1f}%)")
    flow_label = "FPGA APR" if args.target.startswith("fpga") else "full CTS"
    print(f"Passed ({flow_label}): {passed} ({100*passed/total:.1f}%)")
    print(f"Failed: {total-passed}")

    from collections import Counter, defaultdict
    step_counts = Counter(r["last_ok_step"] or "none" for r in results if not r["flow_ok"])
    if step_counts:
        print("Failure breakdown (last OK step):")
        for step, cnt in step_counts.most_common():
            print(f"  {step:<35} {cnt}")

    # Pass rate by category
    cat_total = defaultdict(int)
    cat_pass  = defaultdict(int)
    for r in results:
        c = r.get("category", "Unknown")
        cat_total[c] += 1
        if r["flow_ok"]:
            cat_pass[c] += 1
    print("\nPass rate by category:")
    for cat in sorted(cat_total):
        t = cat_total[cat]; p = cat_pass[cat]
        print(f"  {cat:<30} {p}/{t} ({100*p/t:.0f}%)")

    print(f"\nOutput   : {args.output}")
    if db:
        # Also export from DB (includes previously completed designs)
        db.export_csv(csv_source, args.output)
        print(f"DB       : {args.db}")
        db.print_summary()


if __name__ == "__main__":
    main()
