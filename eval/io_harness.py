#!/usr/bin/env python3
"""
Scan-chain I/O harness for pin-limited FPGA evaluation.

Motivation
----------
The benchmark exposes wide vectors as top-level ports (e.g. VE_gatesv100 has a
100-bit input; VE_rule110 has a 476-bit output). On a pin-limited package such
as iCE40UP5K-SG48 (96 I/O) these designs cannot be placed *regardless of code
quality* -- 70% of observed FPGA failures were `Unable to find a placement
location for cell '<port>$sb_io'`, concentrated in 32 tasks that fail across
every model and IR. Measuring "FPGA pass rate" that way measures the benchmark's
port packaging, not the design.

The harness wraps each DUT so the top level presents a fixed 5-pin interface
(clk, rst, scan_in, scan_en, scan_out), serializing all data ports through a
shift register. This is what one would actually do to bring a core up on a
pin-limited board.

Side benefit: purely combinational DUTs gain a well-defined register-to-register
timing path (in_reg -> DUT cone -> out_reg), so a constrained Fmax becomes
meaningful. Without it nextpnr has no register path to report on.

Cost: the harness adds NIN+NOUT flip-flops. Resource metrics for the DUT itself
should be taken from `dut_stats()` (Yosys `stat` on the unwrapped DUT), not from
the harnessed place-and-route result.
"""

import json
import os
import re
import subprocess

HARNESS_TOP = "fpga_harness"
HARNESS_PINS = 5  # hclk, hrst, scan_in, scan_en, scan_out

_CLOCK_RE = re.compile(r"^(clk|clock|clk_in|sysclk|i_clk|clkin)$", re.I)
_RESET_RE = re.compile(r"^(rst|reset|rst_n|resetn|reset_n|areset|arst|nrst|i_rst)$", re.I)


class HarnessError(Exception):
    pass


def get_ports(verilog_path: str, top: str, work_dir: str, env=None) -> list[dict]:
    """Extract top-level ports via Yosys, which handles the syntax we can't.

    Returns [{"name": str, "dir": "input"|"output"|"inout", "width": int}, ...]
    in declaration order.
    """
    json_out = os.path.join(work_dir, "_ports.json")
    script = os.path.join(work_dir, "_ports.ys")
    with open(script, "w") as f:
        f.write(f"read_verilog -sv {os.path.abspath(verilog_path)}\n")
        f.write(f"hierarchy -top {top}\n")
        # The JSON backend rejects modules that still contain processes, which
        # is every design with an always block.
        f.write("proc\n")
        f.write(f"write_json {json_out}\n")

    r = subprocess.run(["yosys", "-s", script], capture_output=True, text=True,
                       timeout=120, cwd=work_dir, env=env)
    if r.returncode != 0 or not os.path.exists(json_out):
        raise HarnessError(f"port extraction failed: {(r.stdout + r.stderr)[-300:]}")

    with open(json_out) as f:
        data = json.load(f)
    mod = data.get("modules", {}).get(top)
    if mod is None:
        raise HarnessError(f"top module {top!r} not found in Yosys JSON")

    ports = []
    for name, info in mod.get("ports", {}).items():
        ports.append({
            "name": name,
            "dir": info.get("direction", "input"),
            "width": len(info.get("bits", [])),
        })
    return ports


def classify_ports(ports: list[dict]) -> dict:
    """Split ports into clock / reset / data-in / data-out."""
    clocks, resets, din, dout, inout = [], [], [], [], []
    for p in ports:
        if p["dir"] == "inout":
            inout.append(p)
        elif p["dir"] == "input" and p["width"] == 1 and _CLOCK_RE.match(p["name"]):
            clocks.append(p)
        elif p["dir"] == "input" and p["width"] == 1 and _RESET_RE.match(p["name"]):
            resets.append(p)
        elif p["dir"] == "input":
            din.append(p)
        else:
            dout.append(p)
    return {"clocks": clocks, "resets": resets, "din": din, "dout": dout,
            "inout": inout}


def _slice(vec: str, lo: int, width: int) -> str:
    return f"{vec}[{lo}]" if width == 1 else f"{vec}[{lo + width - 1}:{lo}]"


# Lowering from other IRs can produce port names that are Verilog keywords --
# GHDL happily emits a VHDL port literally named `input` -- which makes a
# connect-by-name `.input(...)` a syntax error even though the module itself
# parses. Such names are emitted as escaped identifiers instead.
_VERILOG_KEYWORDS = {
    "always", "and", "assign", "automatic", "begin", "buf", "bufif0", "bufif1",
    "case", "casex", "casez", "cell", "cmos", "config", "deassign", "default",
    "defparam", "design", "disable", "edge", "else", "end", "endcase",
    "endconfig", "endfunction", "endgenerate", "endmodule", "endprimitive",
    "endspecify", "endtable", "endtask", "event", "for", "force", "forever",
    "fork", "function", "generate", "genvar", "highz0", "highz1", "if",
    "ifnone", "incdir", "include", "initial", "inout", "input", "instance",
    "integer", "join", "large", "liblist", "library", "localparam",
    "macromodule", "medium", "module", "nand", "negedge", "nmos", "nor",
    "noshowcancelled", "not", "notif0", "notif1", "or", "output", "parameter",
    "pmos", "posedge", "primitive", "pull0", "pull1", "pulldown", "pullup",
    "rcmos", "real", "realtime", "reg", "release", "repeat", "rnmos", "rpmos",
    "rtran", "rtranif0", "rtranif1", "scalared", "showcancelled", "signed",
    "small", "specify", "specparam", "strong0", "strong1", "supply0",
    "supply1", "table", "task", "time", "tran", "tranif0", "tranif1", "tri",
    "tri0", "tri1", "triand", "trior", "trireg", "unsigned", "use", "vectored",
    "wait", "wand", "weak0", "weak1", "while", "wire", "wor", "xnor", "xor",
    # SystemVerilog additions Yosys recognises with -sv
    "logic", "bit", "byte", "int", "shortint", "longint", "always_comb",
    "always_ff", "always_latch", "typedef", "struct", "union", "enum",
    "interface", "modport", "package", "import", "export", "priority",
    "unique", "do", "final", "return", "break", "continue", "void",
}

_PLAIN_ID = re.compile(r"^[A-Za-z_][A-Za-z0-9_$]*$")


def _esc(name: str) -> str:
    """Render a port name safely on the left of a connect-by-name."""
    if _PLAIN_ID.match(name) and name not in _VERILOG_KEYWORDS:
        return name
    return f"\\{name} "


def build_harness(top: str, ports: list[dict]) -> tuple[str, dict]:
    """Generate the harness module wrapping `top`.

    Returns (verilog_source, info). `info` records the flip-flop overhead and
    the original pin count so the DUT's own resource usage can be recovered.
    """
    cls = classify_ports(ports)
    if cls["inout"]:
        # Bidirectional ports need real tri-state pads; serializing them would
        # change the circuit's meaning. Leave these designs unharnessed.
        raise HarnessError("design has inout ports; harness not applicable")

    nin = sum(p["width"] for p in cls["din"])
    nout = sum(p["width"] for p in cls["dout"])
    if nout == 0:
        raise HarnessError("design has no data outputs to observe")

    orig_pins = sum(p["width"] for p in ports)

    L = []
    L.append(f"// Auto-generated scan harness for {top}. See io_harness.py.")
    L.append(f"module {HARNESS_TOP} (")
    L.append("    input  wire hclk,")
    L.append("    input  wire hrst,")
    L.append("    input  wire scan_in,")
    L.append("    input  wire scan_en,")
    L.append("    output wire scan_out")
    L.append(");")

    # Input shift register: every bit is independently driven, so no part of the
    # DUT's input cone can be constant-folded away by synthesis.
    if nin > 0:
        L.append(f"    reg [{nin - 1}:0] ivec;")
        if nin == 1:
            L.append("    always @(posedge hclk) if (scan_en) ivec <= scan_in;")
        else:
            L.append(f"    always @(posedge hclk) if (scan_en) "
                     f"ivec <= {{ivec[{nin - 2}:0], scan_in}};")

    L.append(f"    wire [{nout - 1}:0] ovec;")
    L.append(f"    reg  [{nout - 1}:0] oreg;")
    # Capture when idle, shift out when scanning: keeps the DUT->oreg path a
    # real register-to-register path for timing analysis.
    if nout == 1:
        L.append("    always @(posedge hclk) oreg <= scan_en ? 1'b0 : ovec;")
    else:
        L.append(f"    always @(posedge hclk) oreg <= scan_en ? "
                 f"{{oreg[{nout - 2}:0], 1'b0}} : ovec;")
    L.append(f"    assign scan_out = oreg[{nout - 1}];")

    # DUT instantiation
    conns = []
    for p in cls["clocks"]:
        conns.append(f".{_esc(p['name'])}(hclk)")
    for p in cls["resets"]:
        # Active-low resets get the inverted harness reset.
        neg = p["name"].lower().endswith("_n") or p["name"].lower().startswith("n")
        conns.append(f".{_esc(p['name'])}({'~hrst' if neg else 'hrst'})")
    lo = 0
    for p in cls["din"]:
        conns.append(f".{_esc(p['name'])}({_slice('ivec', lo, p['width'])})")
        lo += p["width"]
    lo = 0
    for p in cls["dout"]:
        conns.append(f".{_esc(p['name'])}({_slice('ovec', lo, p['width'])})")
        lo += p["width"]

    L.append(f"    {top} u_dut (")
    L.append(",\n".join(f"        {c}" for c in conns))
    L.append("    );")
    L.append("endmodule")

    info = {
        "harness_applied": True,
        "harness_ff": nin + nout,
        "orig_pin_count": orig_pins,
        "harness_pin_count": HARNESS_PINS,
        "dut_has_clock": bool(cls["clocks"]),
    }
    return "\n".join(L) + "\n", info


# ── DUT-only resource statistics (harness-independent) ───────────────────────

_STAT_CELLS = {
    "ice40": {
        "SB_LUT4": "dut_lut", "SB_CARRY": "dut_carry",
        "SB_RAM40_4K": "dut_bram", "SB_MAC16": "dut_dsp",
        "SB_SPRAM256KA": "dut_spram",
    },
    "ecp5": {
        "LUT4": "dut_lut", "CCU2C": "dut_carry",
        "DP16KD": "dut_bram", "MULT18X18D": "dut_dsp",
    },
}
_DFF_RE = re.compile(r"^\s+(\d+)\s+(?:SB_DFF\w*|TRELLIS_FF|DFF\w*)\s*$", re.M)


def dut_stats(verilog_path: str, top: str, work_dir: str,
              fpga_target: str = "ice40", env=None) -> dict:
    """Synthesize the DUT alone and return its cell counts.

    Needed because the harness's shift registers otherwise dominate the
    flip-flop count of small designs.
    """
    from test_synth import FPGA_TARGETS
    cfg = FPGA_TARGETS.get(fpga_target, FPGA_TARGETS["ice40"])
    script = os.path.join(work_dir, "_stat.ys")
    with open(script, "w") as f:
        f.write(f"read_verilog -sv {os.path.abspath(verilog_path)}\n")
        f.write(f"{cfg['yosys_cmd']} -top {top}\n")
        f.write("stat\n")
    r = subprocess.run(["yosys", "-s", script], capture_output=True, text=True,
                       timeout=180, cwd=work_dir, env=env)
    if r.returncode != 0:
        return {}
    text = r.stdout + r.stderr

    # Yosys prints statistics twice (with and without submodules). Take the
    # final `=== <top> ===` block, which is the flattened local count.
    blocks = text.split(f"=== {top} ===")
    text = blocks[-1] if len(blocks) > 1 else text

    out: dict = {}
    for cell, key in _STAT_CELLS.get(fpga_target, {}).items():
        m = re.search(rf"^\s+(\d+)\s+{re.escape(cell)}\s*$", text, re.M)
        out[key] = int(m.group(1)) if m else 0
    out["dut_ff"] = sum(int(m.group(1)) for m in _DFF_RE.finditer(text))
    return out
