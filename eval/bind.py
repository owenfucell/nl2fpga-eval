"""Bind a lowered design to the benchmark's own, unmodified testbench, and simulate it.

The original evaluation asked an LLM to rewrite the testbench for every IR whose lowered ports
differ from the benchmark's (VHDL, Chisel, Bluespec, HLS C).  Those rewrites were not checked: some
defined their own copy of the design, some instantiated a Bambu library cell, some dropped the
testbench's summary line.  Here nothing in the testbench changes.  Instead a wrapper module, named
as the testbench expects, instantiates the lowered design and connects its ports to the
benchmark's ports by fixed rules for each IR:

  verilog, vhdl, pymtl3  same port names; lowered inputs the benchmark lacks (PyMTL3's clk/reset
                         on a combinational task) are tied to 0
  chisel                 io_<p> <- p; clock <- clk; implicit reset <- the benchmark's reset
  bluespec               CLK <- clk; output methods by name; input-method arguments
                         <method>_<p> or <p>; EN_<method> tied 1; RST_N <- ~reset unless the
                         interface takes the reset explicitly, then tied 1
  bambu_c                a call driver: one call per rising clock edge (sequential tasks) or per
                         input change (combinational), each run to done_port on a fast internal
                         clock; pointer arguments are served by a byte memory model

A benchmark port that the rules cannot place, or that two lowered ports would both claim, makes the
design `unbindable`; it is reported as such and scored as failing.  The verdict is
test_synth.sim_verdict on the testbench's own output.
"""
import json, os, re, subprocess, tempfile

import test_synth as ts

HERE = os.path.dirname(os.path.abspath(__file__))
RTL_DIR = os.path.join(HERE, "..", "bench", "rtllm")
RESETS = ("reset", "rst", "areset", "arst", "rst_n", "reset_n", "resetn", "rstn", "aresetn", "arst_n", "rst_b")
CLOCKS = ("clk", "clock", "CLK", "clk_in")


# ---------------------------------------------------------------- ports
def ports_of(verilog: str, top: str, params: dict | None = None) -> dict:
    """{name: (direction, width)} of module `top`, via Yosys (blackbox read, defaults for params;
    with `params`, the module is elaborated with those values)."""
    with tempfile.TemporaryDirectory() as d:
        f = os.path.join(d, "x.v")
        open(f, "w").write(verilog)
        j = os.path.join(d, "x.json")
        cmd = "read_verilog -sv -lib %s; write_json %s" % (f, j)
        if params:
            cmd = "read_verilog -sv %s; chparam %s %s; hierarchy -top %s; proc; write_json %s" % (
                f, " ".join("-set %s %d" % kv for kv in params.items()), top, top, j)
        r = subprocess.run(["yosys", "-q", "-p", cmd],
                           capture_output=True, text=True, timeout=120)
        if r.returncode != 0 or not os.path.exists(j):
            return _ports_by_declaration(verilog, top, (r.stderr or r.stdout)[-300:])
        mods = json.load(open(j))["modules"]
    m = mods.get(top) or mods.get("\\" + top)
    if m is None:
        raise ValueError("module %s not found" % top)
    return {n: (p["direction"], len(p["bits"])) for n, p in m["ports"].items()}


def _ports_by_declaration(verilog, top, why):
    """Ports from `input [a:b] name;` declarations, for modules with constant port ranges."""
    m = re.search(r"^\s*module\s+%s\b.*?^\s*endmodule" % re.escape(top), verilog, re.M | re.S)
    if not m:
        raise ValueError("yosys could not read the ports and module %s is absent: %s" % (top, why))
    out = {}
    for d, hi, lo, names in re.findall(r"^\s*(input|output|inout)\s+(?:wire\s+|reg\s+)?(?:\[\s*(\d+)\s*:\s*(\d+)\s*\]\s*)?([\w\s,]+);",
                                       m.group(0), re.M):
        for n in [x.strip() for x in names.split(",") if x.strip()]:
            out[n] = (d, abs(int(hi) - int(lo)) + 1 if hi else 1)
    if not out:
        raise ValueError("no ports found for %s: %s" % (top, why))
    return out


def tb_overrides(tb: str, expected: str) -> dict:
    """Parameters the testbench sets on the design instance: {name: integer value}."""
    m = re.search(r"\b%s\s*#\s*\((.*?)\)\s*\w+\s*\(" % re.escape(expected), tb, re.S)
    if not m:
        return {}
    consts = {k: int(v) for k, v in re.findall(r"\b(?:parameter|localparam)\s+(?:integer\s+)?(\w+)\s*=\s*(\d+)\s*[;,]", tb)}
    out = {}
    for name, expr in re.findall(r"\.(\w+)\s*\(\s*([^()]*?)\s*\)", m.group(1)):
        if expr.isdigit():
            out[name] = int(expr)
        elif expr in consts:
            out[name] = consts[expr]
        else:
            raise ValueError("cannot evaluate testbench parameter %s = %s" % (name, expr))
    return out


def bench_dir(task: str):
    """The RTLLM task folder; its testbench reads data files (expected values) by relative path."""
    if not task.startswith("RTL_"):
        return None
    _, expected = ts._get_testbenches()[task]
    for root, _, files in os.walk(RTL_DIR):
        if os.path.basename(root) == expected and "testbench.v" in files:
            return root
    return None


def benchmark_ports(task: str):
    """(expected module name, {port: (dir, width)}, testbench) from the benchmark's own reference."""
    tb, expected = ts._get_testbenches()[task]
    if task.startswith("VE_"):
        m = re.search(r"^\s*module\s+reference_module\b.*?^\s*endmodule", tb, re.M | re.S)
        if not m:
            raise ValueError("no reference_module in the VerilogEval testbench")
        return expected, ports_of(m.group(0), "reference_module"), tb
    for root, _, files in os.walk(RTL_DIR):
        if os.path.basename(root) == expected and "verified_%s.v" % expected in files:
            src = open(os.path.join(root, "verified_%s.v" % expected), errors="replace").read()
            mods = modules_in(src)
            name = next((n for n in (expected, "verified_" + expected) if n in mods), mods[0])
            return expected, ports_of(src, name, tb_overrides(tb, expected)), tb
    raise ValueError("no verified reference for %s" % task)


def modules_in(verilog: str):
    return re.findall(r"^\s*module\s+(\w+)", verilog, re.M)


def pick_top(verilog: str, fmt: str, expected: str, recorded: str | None) -> str:
    """The design's top: the contract name if the lowered design defines it, else the root module."""
    mods = modules_in(verilog)
    if not mods:
        raise ValueError("the lowered file contains no module")
    want = {"verilog": expected, "vhdl": expected, "pymtl3": None, "chisel": "TopModule", "bluespec": "mkTop",
            "bambu_c": None}[fmt]
    if want and want in mods:
        return want
    if fmt == "pymtl3":
        for m in mods:
            if m.startswith("top_module") or m == expected:
                return m
    if fmt == "bambu_c":
        return ts.bambu_top_module(verilog, "top_module")
    used = set()
    for m in re.finditer(r"^\s*module\s+(\w+)(.*?)^\s*endmodule", verilog, re.M | re.S):
        for other in mods:
            if other != m.group(1) and re.search(r"(?<![\w.$])%s\s*(#\s*\(.*?\))?\s*\w+\s*\(" % re.escape(other), m.group(2), re.S):
                used.add(other)
    roots = [m for m in mods if m not in used]
    return recorded if recorded in roots else (roots[-1] if roots else mods[0])


# ---------------------------------------------------------------- wrappers
def _decl(bench):
    lines = []
    for n, (d, w) in bench.items():
        rng = "" if w == 1 else "[%d:0] " % (w - 1)
        lines.append("  %s %s%s;" % ("input" if d == "input" else "output", rng, n))
    return "\n".join(lines)


class Unbindable(Exception):
    pass


def _connect(lp, lw, expr, ew, out):
    """Port connection with width adaptation: zero-extend inputs, take the low bits of outputs."""
    if out:
        return ".%s(__w_%s)" % (lp, lp), "  wire [%d:0] __w_%s;\n  assign %s = __w_%s[%d:0];" % (
            lw - 1, lp, expr, lp, min(lw, ew) - 1) + ("" if ew <= lw else "\n  // %s wider than %s" % (expr, lp))
    if lw == ew:
        return ".%s(%s)" % (lp, expr), ""
    if lw > ew:
        return ".%s({%d'b0, %s})" % (lp, lw - ew, expr), ""
    return ".%s(%s[%d:0])" % (lp, expr, lw - 1), ""


def structural_wrapper(fmt, expected, bench, top, low, params=None):
    """Wrapper for verilog / vhdl / pymtl3 / chisel / bluespec."""
    bench_clk = next((p for p in bench if p in CLOCKS and bench[p][0] == "input"), None)
    bench_rst = next((p for p in bench if p.lower() in RESETS and bench[p][0] == "input"), None)
    taken, conns, extra, notes = {}, [], [], []

    def claim(lp, bp):
        if lp in taken:
            raise Unbindable("%s claimed by %s and %s" % (lp, taken[lp], bp))
        taken[lp] = bp

    def find(bp, d):
        cands = []
        if fmt == "chisel":
            cands = ["io_" + bp, bp]
        elif fmt == "bluespec":
            if d == "output":
                cands = [bp]
            else:
                cands = [bp] + sorted(l for l in low if low[l][0] == "input" and l.endswith("_" + bp)
                                      and not l.startswith("EN_"))
        else:
            cands = [bp]
        cands = [c for c in cands if c in low and low[c][0] == d and c not in taken]
        return cands

    def bind_port(bp, lp, invert=False):
        claim(lp, bp)
        d, w = bench[bp]
        if invert:
            conns.append(".%s(~%s)" % (lp, bp))
            return
        conn, body = _connect(lp, low[lp][1], bp, w, d == "output")
        conns.append(conn)
        if body:
            extra.append(body)

    def active_low(bp):
        b = bp.lower()
        return b.endswith("n") or b.endswith("_b")

    pending = []
    for bp, (d, w) in bench.items():
        c = find(bp, d)
        if bp == bench_rst and not c:             # an explicit reset under another reset name
            c = [l for l in low if low[l][0] == "input" and l not in taken and l not in ("RST_N", "reset", "clock", "CLK")
                 and (l.lower() in RESETS or l.lower().split("_")[-1] in RESETS or l.lower().replace("io_", "") in RESETS)][:1]
        if bp == bench_clk and not c:
            c = [x for x in ("clock", "CLK", "clk") if x in low and low[x][0] == "input" and x not in taken][:1]
        if bp == bench_rst and not c:             # the IR's implicit reset (active high, or BSV's RST_N)
            if fmt == "bluespec" and "RST_N" in low:
                claim("RST_N", bp)
                conns.append(".RST_N(%s%s)" % ("" if active_low(bp) else "~", bp))
                continue
            if fmt in ("chisel", "pymtl3") and "reset" in low and "reset" not in taken:
                bind_port(bp, "reset", invert=active_low(bp))
                continue
        if len(c) > 1 and fmt == "bluespec":
            raise Unbindable("benchmark port %s matches %s" % (bp, c))
        if c:
            bind_port(bp, c[0])
        else:
            pending.append(bp)
    # Second pass: ports the prompt renamed (a reserved word such as in/out, a method name).  A
    # benchmark port takes the one unclaimed lowered port of its direction and width, preferring
    # names that contain it.  A wrong pairing can only cause mismatches, never a false pass.
    control = {"clock", "CLK", "clk", "reset", "RST_N"}

    def free_for(bp):
        d, w = bench[bp]
        return [l for l, (ld, lw) in low.items() if ld == d and lw == w and l not in taken and l not in control
                and not l.startswith(("EN_", "RDY_"))]
    for sweep in ("named", "leftover"):
        for bp in list(pending):
            free = free_for(bp)
            named = [l for l in free if bp.lower() in l.lower()]
            pick = named if sweep == "named" else free
            if len(pick) == 1:
                bind_port(bp, pick[0])
                notes.append("%s->%s" % (bp, pick[0]))
                pending.remove(bp)
    for bp in pending:
        if bench[bp][0] == "input":
            notes.append("benchmark input %s not used by the design" % bp)
        else:
            raise Unbindable("no lowered port for benchmark output %s (candidates %s)" % (bp, free_for(bp)[:6]))
    fast = None                                   # combinational task, clocked lowering
    if bench_clk is None:
        fast = next((l for l in ("clock", "CLK", "clk") if l in low and low[l][0] == "input" and l not in taken), None)
    drive = []
    for lp, (d, w) in low.items():
        if lp in taken or d != "input":
            continue
        if fmt == "bluespec" and lp.startswith("EN_"):
            conns.append(".%s(1'b1)" % lp)
        elif lp == fast:
            conns.append(".%s(__fclk)" % lp)
        elif fast and lp in ("RST_N", "reset"):
            conns.append(".%s(__frst)" % lp)
            drive.append(lp)
        elif fmt == "bluespec" and lp == "RST_N":
            conns.append(".RST_N(1'b1)")
        else:
            conns.append(".%s(%d'b0)" % (lp, w))
            notes.append("tied %s=0" % lp)
    body = "\n".join(extra)
    head = ""
    if fast:
        # up to 8 fast cycles after every input change; reset (if any) pulsed once at time 0
        ins = [p for p in bench if bench[p][0] == "input"]
        act = "1'b0" if "RST_N" in drive else "1'b1"
        snap = "{%s}" % ", ".join(ins) if ins else "1'b0"
        body += ("\n  reg __fclk = 0, __frst = %s;\n  reg [%d:0] __snap;\n  initial begin\n"
                 "    repeat (2) begin #1 __fclk = 1; #1 __fclk = 0; end\n    __frst = ~%s;\n    forever begin\n"
                 "      if (%s !== __snap) begin __snap = %s; repeat (8) begin #1 __fclk = 1; #1 __fclk = 0; end end\n"
                 "      else @(%s);\n    end\n  end") % (act, max(1, sum(bench[p][1] for p in ins)) - 1, act, snap, snap,
                                                    " or ".join(ins) if ins else "__fclk")
        head = "`timescale 1fs/1fs\n"
        notes.append("fast clock on %s" % fast)
    src = "%smodule %s%s(%s);\n%s\n%s\n  %s __dut(%s);\nendmodule\n" % (
        head, expected, _param_header(params), ", ".join(bench), _decl(bench), body, top, ", ".join(conns))
    return src, notes


def _param_header(params):
    """The testbench sets these on the instance; the lowered design was elaborated at the same values."""
    if not params:
        return ""
    return " #(%s)" % ", ".join("parameter %s = %d" % kv for kv in params.items())


C_TYPES = {"uint8_t": 8, "int8_t": 8, "char": 8, "unsigned char": 8, "signed char": 8, "bool": 8, "_Bool": 8,
           "uint16_t": 16, "int16_t": 16, "short": 16, "unsigned short": 16,
           "uint32_t": 32, "int32_t": 32, "int": 32, "unsigned": 32, "unsigned int": 32, "long": 64,
           "unsigned long": 64, "uint64_t": 64, "int64_t": 64, "long long": 64, "unsigned long long": 64}


def c_params(code: str, fn="top_module"):
    m = re.search(r"\b\w[\w\s]*?\b%s\s*\(([^)]*)\)\s*\{" % re.escape(fn), code)
    if not m:
        raise Unbindable("no definition of %s() in the C source" % fn)
    out = []
    for p in [x.strip() for x in m.group(1).split(",") if x.strip() and x.strip() != "void"]:
        a = re.match(r"(?:const\s+)?(?:volatile\s+)?([\w\s]+?)\s*(\*?)\s*(\w+)\s*(\[\s*(\d*)\s*\])?$", p)
        if not a:
            raise Unbindable("cannot parse C parameter %r" % p)
        t = " ".join(a.group(1).split())
        if t not in C_TYPES:
            raise Unbindable("C type %r" % t)
        n = int(a.group(5)) if a.group(5) else 1
        out.append({"name": a.group(3), "bits": C_TYPES[t], "pointer": bool(a.group(2) or a.group(4)), "count": n})
    return out


def bambu_wrapper(expected, bench, top, low, code, tb_params=None):
    """Call driver + byte memory for a Bambu design.  `timescale 1fs: a call finishes within ~1 ps."""
    params = c_params(code)
    bench_clk = next((p for p in bench if p in CLOCKS and bench[p][0] == "input"), None)
    # benchmark port -> C parameter: same name, else a parameter whose name contains it, else the one
    # unclaimed parameter that can carry it (outputs need a pointer); unused benchmark inputs are left out
    by, cmap = {p["name"]: p for p in params}, {}
    def fits(bp, p):
        d, w = bench[bp]
        return (p["pointer"] or d == "input") and p["bits"] * p["count"] >= w
    pend = []
    for bp in bench:
        if bp == bench_clk:
            continue
        if bp in by and fits(bp, by[bp]):
            cmap[bp] = bp
        else:
            pend.append(bp)
    for sweep in ("named", "leftover"):
        for bp in list(pend):
            free = [p["name"] for p in params if p["name"] not in cmap.values() and fits(bp, p)]
            pick = [n for n in free if bp.lower() in n.lower()] if sweep == "named" else free
            if len(pick) == 1:
                cmap[bp] = pick[0]
                pend.remove(bp)
    for bp in pend:
        if bench[bp][0] == "output":
            raise Unbindable("no C parameter for benchmark output %s" % bp)
    cname = {v: k for k, v in cmap.items()}        # C parameter -> benchmark port
    reserved = {"clock", "reset", "start_port", "done_port", "return_port", "M_Rdata_ram", "M_DataRdy", "Mout_oe_ram",
                "Mout_we_ram", "Mout_addr_ram", "Mout_Wdata_ram", "Mout_data_ram_size"}
    port = {}
    for p in params:                       # Bambu appends 0 to a parameter named like its own ports
        n = p["name"]
        port[n] = n + "0" if n in reserved else n
        if port[n] not in low:
            raise Unbindable("C parameter %s has no port %s" % (n, port[n]))
    ch = low.get("Mout_we_ram", ("output", 0))[1]
    mem = ch > 0
    aw = low["Mout_addr_ram"][1] // ch if mem else 32
    dw = low["Mout_Wdata_ram"][1] // ch if mem else 8
    sw = low["Mout_data_ram_size"][1] // ch if mem else 1
    inputs = [bp for bp, (d, w) in bench.items() if d == "input" and bp != bench_clk]
    L = ["`timescale 1fs/1fs", "module %s%s(%s);" % (expected, _param_header(tb_params), ", ".join(bench)), _decl(bench)]
    for bp, (d, w) in bench.items():
        if d == "output":
            L.append("  reg [%d:0] __o_%s; assign %s = __o_%s;" % (w - 1, bp, bp, bp))
    L += ["  reg __clock = 0, __reset = 0, __start = 0;", "  wire __done;"]
    conns = [".clock(__clock)", ".reset(__reset)", ".start_port(__start)", ".done_port(__done)"]
    addr = {}
    base = 256
    for p in params:
        if p["pointer"]:
            addr[p["name"]] = base
            base += max(16, (p["bits"] // 8) * p["count"] + 16)
            conns.append(".%s(%d'd%d)" % (port[p["name"]], low[port[p["name"]]][1], addr[p["name"]]))
        else:
            L.append("  reg [%d:0] __a_%s;" % (low[port[p["name"]]][1] - 1, p["name"]))
            conns.append(".%s(__a_%s)" % (port[p["name"]], p["name"]))
    if "return_port" in low:
        L.append("  wire [%d:0] __ret;" % (low["return_port"][1] - 1))
        conns.append(".return_port(__ret)")
    if mem:
        L += ["  wire [%d:0] __oe, __we;" % (ch - 1), "  wire [%d:0] __addr;" % (ch * aw - 1),
              "  wire [%d:0] __wdata;" % (ch * dw - 1), "  wire [%d:0] __size;" % (ch * sw - 1),
              "  reg [%d:0] __rdy = 0;" % (ch - 1), "  reg [%d:0] __rdata = 0;" % (ch * dw - 1),
              "  reg [7:0] __mem [0:65535];", "  integer __i, __b, __n;"]
        conns += [".Mout_oe_ram(__oe)", ".Mout_we_ram(__we)", ".Mout_addr_ram(__addr)", ".Mout_Wdata_ram(__wdata)",
                  ".Mout_data_ram_size(__size)", ".M_DataRdy(__rdy)", ".M_Rdata_ram(__rdata)"]
        L += ["  always @(posedge __clock) begin",
              "    for (__i = 0; __i < %d; __i = __i + 1) begin" % ch,
              "      if (__oe[__i] || __we[__i]) begin",   # Bambu issues one request per edge, acked next cycle
              "        __n = __size[__i*%d +: %d] / 8; if (__n < 1) __n = 1;" % (sw, sw),
              "        for (__b = 0; __b < __n; __b = __b + 1) begin",
              "          if (__we[__i]) __mem[(__addr[__i*%d +: %d] + __b) & 16'hffff] = __wdata[__i*%d + __b*8 +: 8];" % (aw, aw, dw),
              "          __rdata[__i*%d + __b*8 +: 8] <= __mem[(__addr[__i*%d +: %d] + __b) & 16'hffff];" % (dw, aw, aw),
              "        end",
              "        __rdy[__i] <= 1'b1;",
              "      end else __rdy[__i] <= 1'b0;",
              "    end",
              "  end"]
    elif any(p["pointer"] for p in params):
        raise Unbindable("pointer parameters but no memory interface")
    L.append("  %s __dut(%s);" % (top, ", ".join(conns)))
    # inputs as the call sees them: captured at the clock edge (sequential) or copied live
    for bp in inputs:
        L.append("  reg [%d:0] __e_%s;" % (bench[bp][1] - 1, bp))
    # one call: load inputs, pulse start, clock until done, read outputs
    L += ["  integer __c;", "  task __call;", "  begin"]
    for p in params:
        n, bp = p["name"], cname.get(p["name"])
        if bp is not None and bench[bp][0] == "output":
            continue
        src = "__e_%s" % bp if bp is not None else "0"      # a parameter the benchmark has no port for
        if p["pointer"]:
            for k in range((p["bits"] * p["count"] + 7) // 8):
                L.append("    __mem[%d] = %s >> %d;" % (addr[n] + k, src, 8 * k))
        else:
            L.append("    __a_%s = %s;" % (n, src))
    L += ["    __start = 1; #1 __clock = 1; #1 __clock = 0; __start = 0;",
          "    __c = 0;",
          "    while (!__done && __c < 4000) begin #1 __clock = 1; #1 __clock = 0; __c = __c + 1; end",
          "    #1 __clock = 1; #1 __clock = 0;"]
    for p in params:
        n, bp = p["name"], cname.get(p["name"])
        if bp is not None and p["pointer"] and bench[bp][0] == "output":
            nb = (bench[bp][1] + 7) // 8
            L.append("    if (__c >= 4000) __o_%s = 'bx; else __o_%s = {%s};" % (
                bp, bp, ", ".join("__mem[%d]" % (addr[n] + k) for k in reversed(range(nb)))))
    L += ["  end", "  endtask"]
    copy = " ".join("__e_%s = %s;" % (bp, bp) for bp in inputs)
    width = max(1, sum(bench[p][1] for p in inputs))
    snap = "{%s}" % ", ".join(inputs) if inputs else "1'b0"
    L += ["  reg [%d:0] __snap;" % (width - 1),
          "  initial begin",
          "    __reset = 0; #1 __clock = 1; #1 __clock = 0; #1 __clock = 1; #1 __clock = 0; __reset = 1;",
          "    forever begin"]
    if bench_clk:
        L += ["      @(posedge %s); %s" % (bench_clk, copy), "      #1; __call;"]
    else:
        L += ["      if (%s !== __snap) begin __snap = %s; %s __call; end" % (snap, snap, copy),
              "      else @(%s);" % " or ".join(inputs) if inputs else "      else #1000000;"]
    L += ["    end"]
    L += ["  end", "endmodule"]
    return "\n".join(L) + "\n", []


# ---------------------------------------------------------------- simulate
def simulate(design: str, wrapper: str | None, tb: str, timeout=60, data_dir=None, bench=None):
    import shutil
    with tempfile.TemporaryDirectory() as d:
        if data_dir:                       # the design's own memory images (Bambu, $readmem in RTL)
            for f in os.listdir(data_dir):
                if f.endswith((".mem", ".dat", ".hex", ".data")):
                    shutil.copy(os.path.join(data_dir, f), d)
        if bench:                          # the testbench's data files, read by relative path
            for f in os.listdir(bench):
                if f.endswith((".dat", ".txt")) and f != "design_description.txt":
                    shutil.copy(os.path.join(bench, f), d)
        files = []
        for n, s in (("design.v", design), ("wrapper.v", wrapper), ("tb.v", tb)):
            if s is None:
                continue
            open(os.path.join(d, n), "w").write(s)
            files.append(os.path.join(d, n))
        vvp = os.path.join(d, "sim.vvp")
        c = subprocess.run(["iverilog", "-g2012", "-o", vvp] + files, capture_output=True, text=True, cwd=d)
        if c.returncode != 0:
            return False, "compile error: " + (c.stderr or c.stdout)[:300]
        try:
            r = subprocess.run(["vvp", "-n", vvp], capture_output=True, text=True, timeout=timeout, cwd=d)
        except subprocess.TimeoutExpired:
            return False, "simulation timeout"
        return ts.sim_verdict(r.stdout + r.stderr)


def bind_and_simulate(task: str, fmt: str, verilog: str, source: str, recorded_top=None, data_dir=None, probe=True):
    """-> dict(status in {pass, fail, vacuous, unbindable, error}, detail, top, notes, probe)."""
    try:
        expected, bench, tb = benchmark_ports(task)
    except Exception as e:
        return {"status": "error", "detail": "benchmark ports: %s" % e}
    try:
        top = pick_top(verilog, fmt, expected, recorded_top)
        low = ports_of(verilog, top)
    except Exception as e:
        return {"status": "error", "detail": "lowered ports: %s" % e}
    try:
        if fmt == "bambu_c":
            if top == expected:
                verilog = re.sub(r"^(\s*module\s+)%s\b" % re.escape(top), r"\g<1>__lowered_top", verilog, count=1, flags=re.M)
                top = "__lowered_top"
            wrapper, notes = bambu_wrapper(expected, bench, top, low, source, tb_overrides(tb, expected))
        elif top == expected and fmt in ("verilog", "vhdl") and (fmt == "verilog" or set(low) == set(bench)):
            wrapper, notes = None, []
        else:
            if top == expected:                  # free the expected name for the wrapper
                verilog = re.sub(r"^(\s*module\s+)%s\b" % re.escape(top), r"\g<1>__lowered_top", verilog, count=1, flags=re.M)
                top = "__lowered_top"
            wrapper, notes = structural_wrapper(fmt, expected, bench, top, low, tb_overrides(tb, expected))
    except Unbindable as e:
        return {"status": "unbindable", "detail": str(e), "top": top}
    ok, det = simulate(verilog, wrapper, tb, data_dir=data_dir, bench=bench_dir(task))
    out = {"status": "pass" if ok else "fail", "detail": det, "top": top, "notes": notes}
    if ok and probe:
        # Sensitivity: the same design with bit 0 of every output inverted must fail.  If it still
        # passes, the testbench does not observe the outputs and the pass says nothing.
        pv, pw = _flip_probe(verilog, wrapper, expected, bench, tb_overrides(tb, expected))
        pok, pdet = simulate(pv, pw, tb, data_dir=data_dir, bench=bench_dir(task))
        out["probe"] = "blind" if pok else "sensitive"
        if pok:
            out.update(status="vacuous", detail="passes with every output bit 0 inverted: " + pdet)
    return out


def _flip_probe(design, wrapper, expected, bench, params):
    pat = r"^(\s*module\s+)%s\b" % re.escape(expected)
    if wrapper is not None and re.search(pat, wrapper, re.M):
        wrapper = re.sub(pat, r"\g<1>__probe_inner", wrapper, count=1, flags=re.M)
    else:
        design = re.sub(pat, r"\g<1>__probe_inner", design, count=1, flags=re.M)
    conns, body = [], []
    for n, (d, w) in bench.items():
        if d == "output":
            body.append("  wire [%d:0] __p_%s;\n  assign %s = __p_%s ^ %d'd1;" % (w - 1, n, n, n, w))
            conns.append(".%s(__p_%s)" % (n, n))
        else:
            conns.append(".%s(%s)" % (n, n))
    pass_through = " #(%s)" % ", ".join(".%s(%s)" % (k, k) for k in params) if params else ""
    probe = "module %s%s(%s);\n%s\n%s\n  __probe_inner%s __u(%s);\nendmodule\n" % (
        expected, _param_header(params), ", ".join(bench), _decl(bench), "\n".join(body), pass_through, ", ".join(conns))
    return design, (wrapper or "") + "\n" + probe
