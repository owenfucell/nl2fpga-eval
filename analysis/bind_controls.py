#!/usr/bin/env python3
"""Instrument check for eval/bind.py: known-correct designs must pass, one-bug mutants must fail.

    python analysis/bind_controls.py <scratch dir>

Three tasks (VE_hadd combinational, VE_count15 sequential with synchronous reset, VE_dff sequential)
in all six IRs, each written to that IR's prompt contract, plus one mutant per design.  Then the
port rules that need a renamed or implicit port: VE_vector4 with ports renamed as the converted
prompts renamed them (VHDL in_sig/out_sig, PyMTL3 in_, Bluespec methods put(x)/result), and
RTL_counter_12, whose active-low rst_n drives Chisel's and PyMTL3's active-high implicit reset (the
testbench fails a design held in reset, unlike RTL_edge_detect's).
"""
import json, os, shutil, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "eval"))
import test_synth as ts  # noqa: E402
import bind  # noqa: E402

ts._LOCAL_TOOL_ENV["JAVA_HOME"] = os.environ.get("JAVA_HOME", ts._LOCAL_TOOL_ENV["JAVA_HOME"])
S = os.path.abspath(sys.argv[1])

D = {}
D["verilog", "VE_hadd"] = "module top_module(input a, input b, output sum, output cout);\n  assign sum = a ^ b;\n  assign cout = a & b;\nendmodule\n"
D["verilog", "VE_count15"] = "module top_module(input clk, input reset, output reg [3:0] q);\n  always @(posedge clk) if (reset) q <= 0; else q <= q + 1;\nendmodule\n"
D["verilog", "VE_dff"] = "module top_module(input clk, input d, output reg q);\n  always @(posedge clk) q <= d;\nendmodule\n"
VH = "library ieee;\nuse ieee.std_logic_1164.all;\nuse ieee.numeric_std.all;\n"
D["vhdl", "VE_hadd"] = VH + "entity top_module is port(a, b : in std_logic; sum, cout : out std_logic); end top_module;\narchitecture rtl of top_module is begin\n  sum <= a xor b;\n  cout <= a and b;\nend rtl;\n"
D["vhdl", "VE_count15"] = VH + "entity top_module is port(clk, reset : in std_logic; q : out std_logic_vector(3 downto 0)); end top_module;\narchitecture rtl of top_module is\n  signal c : unsigned(3 downto 0);\nbegin\n  process(clk) begin\n    if rising_edge(clk) then\n      if reset = '1' then c <= (others => '0'); else c <= c + 1; end if;\n    end if;\n  end process;\n  q <= std_logic_vector(c);\nend rtl;\n"
D["vhdl", "VE_dff"] = VH + "entity top_module is port(clk, d : in std_logic; q : out std_logic); end top_module;\narchitecture rtl of top_module is begin\n  process(clk) begin\n    if rising_edge(clk) then q <= d; end if;\n  end process;\nend rtl;\n"
D["chisel", "VE_hadd"] = "class TopModule extends Module {\n  val io = IO(new Bundle {\n    val a = Input(Bool())\n    val b = Input(Bool())\n    val sum = Output(Bool())\n    val cout = Output(Bool())\n  })\n  io.sum := io.a ^ io.b\n  io.cout := io.a & io.b\n}\n"
D["chisel", "VE_count15"] = "class TopModule extends Module {\n  val io = IO(new Bundle {\n    val q = Output(UInt(4.W))\n  })\n  val c = RegInit(0.U(4.W))\n  c := c + 1.U\n  io.q := c\n}\n"
D["chisel", "VE_dff"] = "class TopModule extends Module {\n  val io = IO(new Bundle {\n    val d = Input(Bool())\n    val q = Output(Bool())\n  })\n  io.q := RegNext(io.d)\n}\n"
D["bluespec", "VE_hadd"] = """package Top;
interface Top_Ifc;
  (* always_ready *) method Bit#(1) sum();
  (* always_ready *) method Bit#(1) cout();
  (* always_ready, always_enabled *) method Action set_inputs(Bit#(1) a, Bit#(1) b);
endinterface
(* synthesize *)
module mkTop(Top_Ifc);
  Reg#(Bit#(1)) ra <- mkReg(0);
  Reg#(Bit#(1)) rb <- mkReg(0);
  method Bit#(1) sum() = ra ^ rb;
  method Bit#(1) cout() = ra & rb;
  method Action set_inputs(Bit#(1) a, Bit#(1) b); ra <= a; rb <= b; endmethod
endmodule
endpackage
"""
D["bluespec", "VE_count15"] = """package Top;
interface Top_ifc;
  (* always_ready *) method Bit#(4) q();
  (* always_ready, always_enabled, prefix="" *) method Action reset_in(Bool rst);
endinterface
(* synthesize *)
module mkTop(Top_ifc);
  Reg#(Bit#(4)) c <- mkReg(0);
  Wire#(Bool) r <- mkBypassWire;
  rule step; if (r) c <= 0; else c <= c + 1; endrule
  method Bit#(4) q() = c;
  method Action reset_in(Bool rst); r <= rst; endmethod
endmodule
endpackage
"""
D["bluespec", "VE_dff"] = """package Top;
interface Top_ifc;
  (* always_ready *) method Bit#(1) q();
  (* always_ready, always_enabled, prefix="" *) method Action d_in(Bit#(1) d);
endinterface
(* synthesize *)
module mkTop(Top_ifc);
  Reg#(Bit#(1)) r <- mkReg(0);
  method Bit#(1) q() = r;
  method Action d_in(Bit#(1) d); r <= d; endmethod
endmodule
endpackage
"""
D["pymtl3", "VE_hadd"] = "from pymtl3 import *\nclass top_module(Component):\n  def construct(s):\n    s.a = InPort(1)\n    s.b = InPort(1)\n    s.sum = OutPort(1)\n    s.cout = OutPort(1)\n    @update\n    def up():\n      s.sum @= s.a ^ s.b\n      s.cout @= s.a & s.b\n"
D["pymtl3", "VE_count15"] = "from pymtl3 import *\nclass top_module(Component):\n  def construct(s):\n    s.q = OutPort(4)\n    @update_ff\n    def up():\n      if s.reset:\n        s.q <<= 0\n      else:\n        s.q <<= s.q + 1\n"
D["pymtl3", "VE_dff"] = "from pymtl3 import *\nclass top_module(Component):\n  def construct(s):\n    s.d = InPort(1)\n    s.q = OutPort(1)\n    @update_ff\n    def up():\n      s.q <<= s.d\n"
D["bambu_c", "VE_hadd"] = "#include <stdint.h>\nvoid top_module(uint8_t a, uint8_t b, uint8_t *sum, uint8_t *cout)\n{\n  *sum = (a ^ b) & 1;\n  *cout = (a & b) & 1;\n}\n"
D["bambu_c", "VE_count15"] = "#include <stdint.h>\nvoid top_module(uint8_t reset, uint8_t *q)\n{\n  static uint8_t c = 0;\n  if (reset) c = 0; else c = (c + 1) & 15;\n  *q = c;\n}\n"
D["bambu_c", "VE_dff"] = "#include <stdint.h>\nvoid top_module(uint8_t d, uint8_t *q)\n{\n  static uint8_t r = 0;\n  r = d & 1;\n  *q = r;\n}\n"

# renamed ports (reserved words, method names) and an active-low benchmark reset on implicit resets
D["vhdl", "VE_vector4"] = VH + "entity top_module is port(in_sig : in std_logic_vector(7 downto 0); out_sig : out std_logic_vector(31 downto 0)); end top_module;\narchitecture rtl of top_module is begin\n  out_sig <= std_logic_vector(resize(signed(in_sig), 32));\nend rtl;\n"
D["pymtl3", "VE_vector4"] = "from pymtl3 import *\nclass TopModule(Component):\n  def construct(s):\n    s.in_ = InPort(8)\n    s.out = OutPort(32)\n    @update\n    def up():\n      s.out @= sext(s.in_, 32)\n"
D["bluespec", "VE_vector4"] = """package Top;
interface Top_Ifc;
  (* always_ready *) method Bit#(32) result();
  (* always_ready, always_enabled *) method Action put(Bit#(8) x);
endinterface
(* synthesize *)
module mkTop(Top_Ifc);
  Wire#(Bit#(8)) w <- mkBypassWire;
  method Bit#(32) result() = signExtend(w);
  method Action put(Bit#(8) x); w <= x; endmethod
endmodule
endpackage
"""
D["chisel", "RTL_counter_12"] = "class TopModule extends Module {\n  val io = IO(new Bundle {\n    val valid_count = Input(Bool())\n    val out = Output(UInt(4.W))\n  })\n  val c = RegInit(0.U(4.W))\n  when (io.valid_count) { c := Mux(c === 11.U, 0.U, c + 1.U) }\n  io.out := c\n}\n"
D["pymtl3", "RTL_counter_12"] = "from pymtl3 import *\nclass TopModule(Component):\n  def construct(s):\n    s.valid_count = InPort(1)\n    s.out = OutPort(4)\n    @update_ff\n    def up():\n      if s.reset:\n        s.out <<= 0\n      elif s.valid_count:\n        s.out <<= 0 if s.out == 11 else s.out + 1\n"
D["bambu_c", "RTL_counter_12"] = "#include <stdint.h>\nvoid top_module(uint8_t rst_n, uint8_t valid_count, uint8_t *out)\n{\n  static uint8_t c = 0;\n  if (!rst_n) c = 0; else if (valid_count) c = (c == 11) ? 0 : c + 1;\n  *out = c;\n}\n"

MUT = {"VE_vector4": [("resize(signed(in_sig), 32)", "resize(unsigned(in_sig), 32)"), ("sext(s.in_, 32)", "zext(s.in_, 32)"),
                      ("signExtend(w)", "zeroExtend(w)")],
       "RTL_counter_12": [("c + 1.U", "c + 2.U"), ("s.out + 1", "s.out + 2"), ("c + 1;", "c + 2;")],
       "VE_hadd": [("a & b", "a | b"), ("a and b", "a or b"), ("io.a & io.b", "io.a | io.b"), ("ra & rb", "ra | rb"),
                   ("s.a & s.b", "s.a | s.b"), ("(a & b) & 1", "(a | b) & 1")],
       "VE_count15": [("q + 1", "q + 2"), ("c + 1", "c + 2"), ("s.q + 1", "s.q + 2")],
       "VE_dff": [("then q <= d;", "then q <= not d;"), ("q <= d", "q <= ~d"), ("RegNext(io.d)", "RegNext(!io.d)"),
                  ("r <= d", "r <= ~d"), ("s.q <<= s.d", "s.q <<= ~s.d"), ("r = d & 1", "r = ~d & 1")]}


def mutate(code, task):
    for a, b in MUT[task]:
        if a in code:
            return code.replace(a, b, 1)
    raise ValueError("no mutation applies")


def lower(code, fmt, wd):
    if fmt == "verilog":
        return code, None
    if fmt == "vhdl":
        top, v, err = ts._vhdl_to_verilog(code, wd)
    else:
        v, top, ext, err = ts._preprocess(code, fmt, wd)
    return v, err


res = []
for (fmt, task), code in sorted(D.items()):
    for kind, src in (("correct", code), ("mutant", mutate(code, task))):
        wd = os.path.join(S, fmt, task, kind)
        shutil.rmtree(wd, ignore_errors=True)
        os.makedirs(wd)
        v, err = lower(src, fmt, wd)
        if err or not v:
            r = {"status": "lowering failed", "detail": (err or "")[:200]}
        else:
            r = bind.bind_and_simulate(task, fmt, v, src, data_dir=wd)
        want = "pass" if kind == "correct" else "fail"
        res.append({"ir": fmt, "task": task, "kind": kind, "status": r["status"], "ok": r["status"] == want,
                    "detail": r.get("detail", "")[:160], "notes": r.get("notes")})
        print("%-9s %-11s %-8s %-10s %s  %s" % (fmt, task, kind, r["status"], "OK " if r["status"] == want else "BAD",
                                                r.get("detail", "")[:90]), flush=True)
bad = [x for x in res if not x["ok"]]
print("\n%d controls, %d as expected, %d not" % (len(res), len(res) - len(bad), len(bad)))
json.dump(res, open(os.path.join(S, "controls.json"), "w"), indent=1)
sys.exit(1 if bad else 0)
