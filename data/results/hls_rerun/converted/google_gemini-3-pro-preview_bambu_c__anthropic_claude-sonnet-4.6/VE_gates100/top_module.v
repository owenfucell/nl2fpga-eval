// 
// Politecnico di Milano
// Code created using PandA - Version: PandA 2024.10 - Revision c2ba6936ca2ed63137095fea0b630a1c66e20e63-main - Date 2026-03-16T04:24:52
// Bambu executed with: /tmp/.mount_bambuEUEBCk/usr/bin/bambu --top-fname=top_module -Iwork/google_gemini-3-pro-preview_bambu_c__anthropic_claude-sonnet-4.6_fpga/VE_gates100/_include top.c 
// 
// Send any bug to: panda-info@polimi.it
// ************************************************************************
// The following text holds for all the components tagged with PANDA_LGPLv3.
// They are all part of the BAMBU/PANDA IP LIBRARY.
// This library is free software; you can redistribute it and/or
// modify it under the terms of the GNU Lesser General Public
// License as published by the Free Software Foundation; either
// version 3 of the License, or (at your option) any later version.
// 
// This library is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
// Lesser General Public License for more details.
// 
// You should have received a copy of the GNU Lesser General Public
// License along with the PandA framework; see the files COPYING.LIB
// If not, see <http://www.gnu.org/licenses/>.
// ************************************************************************


`ifdef __ICARUS__
  `define _SIM_HAVE_CLOG2
`endif
`ifdef VERILATOR
  `define _SIM_HAVE_CLOG2
`endif
`ifdef MODEL_TECH
  `define _SIM_HAVE_CLOG2
`endif
`ifdef VCS
  `define _SIM_HAVE_CLOG2
`endif
`ifdef NCVERILOG
  `define _SIM_HAVE_CLOG2
`endif
`ifdef XILINX_SIMULATOR
  `define _SIM_HAVE_CLOG2
`endif
`ifdef XILINX_ISIM
  `define _SIM_HAVE_CLOG2
`endif

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>, Christian Pilato <christian.pilato@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module constant_value(out1);
  parameter BITSIZE_out1=1,
    value=1'b0;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  assign out1 = value;
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module register_STD(clock,
  reset,
  in1,
  wenable,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_out1=1;
  // IN
  input clock;
  input reset;
  input [BITSIZE_in1-1:0] in1;
  input wenable;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  reg [BITSIZE_out1-1:0] reg_out1 =0;
  assign out1 = reg_out1;
  always @(posedge clock)
    reg_out1 <= in1;

endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module register_SE(clock,
  reset,
  in1,
  wenable,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_out1=1;
  // IN
  input clock;
  input reset;
  input [BITSIZE_in1-1:0] in1;
  input wenable;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  
  reg [BITSIZE_out1-1:0] reg_out1 =0;
  assign out1 = reg_out1;
  always @(posedge clock)
    if (wenable)
      reg_out1 <= in1;
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2020-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module ui_extract_bit_expr_FU(in1,
  in2,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  // OUT
  output out1;
  assign out1 = (in1 >> in2)&1;
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2016-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module lut_expr_FU(in1,
  in2,
  in3,
  in4,
  in5,
  in6,
  in7,
  in8,
  in9,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_out1=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  input in2;
  input in3;
  input in4;
  input in5;
  input in6;
  input in7;
  input in8;
  input in9;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  reg[7:0] cleaned_in0;
  wire [7:0] in0;
  wire[BITSIZE_in1-1:0] shifted_s;
  assign in0 = {in9, in8, in7, in6, in5, in4, in3, in2};
  generate
    genvar i0;
    for (i0=0; i0<8; i0=i0+1)
    begin : L0
          always @(*)
          begin
             if (in0[i0] == 1'b1)
                cleaned_in0[i0] = 1'b1;
             else
                cleaned_in0[i0] = 1'b0;
          end
    end
  endgenerate
  assign shifted_s = in1 >> cleaned_in0;
  assign out1[0] = shifted_s[0];
  generate
     if(BITSIZE_out1 > 1)
       assign out1[BITSIZE_out1-1:1] = 0;
  endgenerate

endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module UUdata_converter_FU(in1,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_out1=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  generate
  if (BITSIZE_out1 <= BITSIZE_in1)
  begin
    assign out1 = in1[BITSIZE_out1-1:0];
  end
  else
  begin
    assign out1 = {{(BITSIZE_out1-BITSIZE_in1){1'b0}},in1};
  end
  endgenerate
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module BMEMORY_CTRLN(clock,
  in1,
  in2,
  in3,
  in4,
  sel_LOAD,
  sel_STORE,
  out1,
  Min_oe_ram,
  Mout_oe_ram,
  Min_we_ram,
  Mout_we_ram,
  Min_addr_ram,
  Mout_addr_ram,
  M_Rdata_ram,
  Min_Wdata_ram,
  Mout_Wdata_ram,
  Min_data_ram_size,
  Mout_data_ram_size,
  M_DataRdy);
  parameter BITSIZE_in1=1, PORTSIZE_in1=2,
    BITSIZE_in2=1, PORTSIZE_in2=2,
    BITSIZE_in3=1, PORTSIZE_in3=2,
    BITSIZE_in4=1, PORTSIZE_in4=2,
    BITSIZE_sel_LOAD=1, PORTSIZE_sel_LOAD=2,
    BITSIZE_sel_STORE=1, PORTSIZE_sel_STORE=2,
    BITSIZE_out1=1, PORTSIZE_out1=2,
    BITSIZE_Min_oe_ram=1, PORTSIZE_Min_oe_ram=2,
    BITSIZE_Min_we_ram=1, PORTSIZE_Min_we_ram=2,
    BITSIZE_Mout_oe_ram=1, PORTSIZE_Mout_oe_ram=2,
    BITSIZE_Mout_we_ram=1, PORTSIZE_Mout_we_ram=2,
    BITSIZE_M_DataRdy=1, PORTSIZE_M_DataRdy=2,
    BITSIZE_Min_addr_ram=1, PORTSIZE_Min_addr_ram=2,
    BITSIZE_Mout_addr_ram=1, PORTSIZE_Mout_addr_ram=2,
    BITSIZE_M_Rdata_ram=8, PORTSIZE_M_Rdata_ram=2,
    BITSIZE_Min_Wdata_ram=8, PORTSIZE_Min_Wdata_ram=2,
    BITSIZE_Mout_Wdata_ram=8, PORTSIZE_Mout_Wdata_ram=2,
    BITSIZE_Min_data_ram_size=1, PORTSIZE_Min_data_ram_size=2,
    BITSIZE_Mout_data_ram_size=1, PORTSIZE_Mout_data_ram_size=2;
  // IN
  input clock;
  input [(PORTSIZE_in1*BITSIZE_in1)+(-1):0] in1;
  input [(PORTSIZE_in2*BITSIZE_in2)+(-1):0] in2;
  input [(PORTSIZE_in3*BITSIZE_in3)+(-1):0] in3;
  input [PORTSIZE_in4-1:0] in4;
  input [PORTSIZE_sel_LOAD-1:0] sel_LOAD;
  input [PORTSIZE_sel_STORE-1:0] sel_STORE;
  input [PORTSIZE_Min_oe_ram-1:0] Min_oe_ram;
  input [PORTSIZE_Min_we_ram-1:0] Min_we_ram;
  input [(PORTSIZE_Min_addr_ram*BITSIZE_Min_addr_ram)+(-1):0] Min_addr_ram;
  input [(PORTSIZE_M_Rdata_ram*BITSIZE_M_Rdata_ram)+(-1):0] M_Rdata_ram;
  input [(PORTSIZE_Min_Wdata_ram*BITSIZE_Min_Wdata_ram)+(-1):0] Min_Wdata_ram;
  input [(PORTSIZE_Min_data_ram_size*BITSIZE_Min_data_ram_size)+(-1):0] Min_data_ram_size;
  input [PORTSIZE_M_DataRdy-1:0] M_DataRdy;
  // OUT
  output [(PORTSIZE_out1*BITSIZE_out1)+(-1):0] out1;
  output [PORTSIZE_Mout_oe_ram-1:0] Mout_oe_ram;
  output [PORTSIZE_Mout_we_ram-1:0] Mout_we_ram;
  output [(PORTSIZE_Mout_addr_ram*BITSIZE_Mout_addr_ram)+(-1):0] Mout_addr_ram;
  output [(PORTSIZE_Mout_Wdata_ram*BITSIZE_Mout_Wdata_ram)+(-1):0] Mout_Wdata_ram;
  output [(PORTSIZE_Mout_data_ram_size*BITSIZE_Mout_data_ram_size)+(-1):0] Mout_data_ram_size;
  
  parameter max_n_writes = PORTSIZE_sel_STORE > PORTSIZE_Mout_we_ram ? PORTSIZE_sel_STORE : PORTSIZE_Mout_we_ram;
  parameter max_n_reads = PORTSIZE_sel_LOAD > PORTSIZE_Mout_oe_ram ? PORTSIZE_sel_STORE : PORTSIZE_Mout_oe_ram;
  parameter max_n_rw = max_n_writes > max_n_reads ? max_n_writes : max_n_reads;
  wire  [(PORTSIZE_in2*BITSIZE_in2)-1:0] tmp_addr;
  wire [PORTSIZE_sel_LOAD-1:0] int_sel_LOAD;
  wire [PORTSIZE_sel_STORE-1:0] int_sel_STORE;
  assign int_sel_LOAD = sel_LOAD & in4;
  assign int_sel_STORE = sel_STORE & in4;
  assign tmp_addr = in2;
  generate
  genvar i;
    for (i=0; i<max_n_rw; i=i+1)
    begin : L0
      assign Mout_addr_ram[(i+1)*BITSIZE_Mout_addr_ram-1:i*BITSIZE_Mout_addr_ram] = ((i < PORTSIZE_sel_LOAD && int_sel_LOAD[i]) || (i < PORTSIZE_sel_STORE && int_sel_STORE[i])) ? (tmp_addr[(i+1)*BITSIZE_in2-1:i*BITSIZE_in2]) : Min_addr_ram[(i+1)*BITSIZE_Min_addr_ram-1:i*BITSIZE_Min_addr_ram];
    end
    endgenerate
  assign Mout_oe_ram = int_sel_LOAD | Min_oe_ram;
  assign Mout_we_ram = int_sel_STORE | Min_we_ram;
  generate
    for (i=0; i<max_n_reads; i=i+1)
    begin : L1
      assign out1[(i+1)*BITSIZE_out1-1:i*BITSIZE_out1] = M_Rdata_ram[i*BITSIZE_M_Rdata_ram+BITSIZE_out1-1:i*BITSIZE_M_Rdata_ram];
  end
  endgenerate
  generate
    for (i=0; i<max_n_rw; i=i+1)
    begin : L2
      assign Mout_Wdata_ram[(i+1)*BITSIZE_Mout_Wdata_ram-1:i*BITSIZE_Mout_Wdata_ram] = int_sel_STORE[i] ? in1[(i+1)*BITSIZE_in1-1:i*BITSIZE_in1] : Min_Wdata_ram[(i+1)*BITSIZE_Min_Wdata_ram-1:i*BITSIZE_Min_Wdata_ram];
  end
  endgenerate
  generate
    for (i=0; i<max_n_rw; i=i+1)
    begin : L3
      assign Mout_data_ram_size[(i+1)*BITSIZE_Mout_data_ram_size-1:i*BITSIZE_Mout_data_ram_size] = ((i < PORTSIZE_sel_LOAD && int_sel_LOAD[i]) || (i < PORTSIZE_sel_STORE && int_sel_STORE[i])) ? (in3[(i+1)*BITSIZE_in3-1:i*BITSIZE_in3]) : Min_data_ram_size[(i+1)*BITSIZE_Min_data_ram_size-1:i*BITSIZE_Min_data_ram_size];
    end
    endgenerate

endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module ui_bit_and_expr_FU(in1,
  in2,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1,
    BITSIZE_out1=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  assign out1 = in1 & in2;
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module ui_bit_ior_expr_FU(in1,
  in2,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1,
    BITSIZE_out1=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  assign out1 = in1 | in2;
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module ui_eq_expr_FU(in1,
  in2,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1,
    BITSIZE_out1=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  assign out1 = in1 == in2;
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module ui_ne_expr_FU(in1,
  in2,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1,
    BITSIZE_out1=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  assign out1 = in1 != in2;
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module ui_pointer_plus_expr_FU(in1,
  in2,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1,
    BITSIZE_out1=1,
    LSB_PARAMETER=-1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  wire [BITSIZE_out1-1:0] in1_tmp;
  wire [BITSIZE_out1-1:0] in2_tmp;
  assign in1_tmp = in1;
  assign in2_tmp = in2;generate if (BITSIZE_out1 > LSB_PARAMETER) assign out1[BITSIZE_out1-1:LSB_PARAMETER] = (in1_tmp[BITSIZE_out1-1:LSB_PARAMETER] + in2_tmp[BITSIZE_out1-1:LSB_PARAMETER]); else assign out1 = 0; endgenerate
  generate if (LSB_PARAMETER != 0 && BITSIZE_out1 > LSB_PARAMETER) assign out1[LSB_PARAMETER-1:0] = 0; endgenerate
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>, Christian Pilato <christian.pilato@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module MUX_GATE(sel,
  in1,
  in2,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1,
    BITSIZE_out1=1;
  // IN
  input sel;
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  assign out1 = sel ? in1 : in2;
endmodule

// Datapath RTL description for top_module
// This component has been derived from the input source code and so it does not fall under the copyright of PandA framework, but it follows the input source code copyright, and may be aggregated with components of the BAMBU/PANDA IP LIBRARY.
// Author(s): Component automatically generated by bambu
// License: THIS COMPONENT IS PROVIDED "AS IS" AND WITHOUT ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, WITHOUT LIMITATION, THE IMPLIED WARRANTIES OF MERCHANTIBILITY AND FITNESS FOR A PARTICULAR PURPOSE.
`timescale 1ns / 1ps
module datapath_top_module(clock,
  reset,
  in_port_in,
  in_port_out_and,
  in_port_out_or,
  in_port_out_xor,
  M_Rdata_ram,
  M_DataRdy,
  Min_oe_ram,
  Min_we_ram,
  Min_addr_ram,
  Min_Wdata_ram,
  Min_data_ram_size,
  Mout_oe_ram,
  Mout_we_ram,
  Mout_addr_ram,
  Mout_Wdata_ram,
  Mout_data_ram_size,
  fuselector_BMEMORY_CTRLN_36_i0_LOAD,
  fuselector_BMEMORY_CTRLN_36_i0_STORE,
  fuselector_BMEMORY_CTRLN_36_i1_LOAD,
  fuselector_BMEMORY_CTRLN_36_i1_STORE,
  selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0,
  selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0,
  selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1,
  selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0,
  selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0,
  selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0,
  selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1,
  selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0,
  wrenable_reg_0,
  wrenable_reg_1,
  wrenable_reg_10,
  wrenable_reg_11,
  wrenable_reg_12,
  wrenable_reg_13,
  wrenable_reg_14,
  wrenable_reg_2,
  wrenable_reg_3,
  wrenable_reg_4,
  wrenable_reg_5,
  wrenable_reg_6,
  wrenable_reg_7,
  wrenable_reg_8,
  wrenable_reg_9);
  // IN
  input clock;
  input reset;
  input [31:0] in_port_in;
  input [31:0] in_port_out_and;
  input [31:0] in_port_out_or;
  input [31:0] in_port_out_xor;
  input [63:0] M_Rdata_ram;
  input [1:0] M_DataRdy;
  input [1:0] Min_oe_ram;
  input [1:0] Min_we_ram;
  input [63:0] Min_addr_ram;
  input [63:0] Min_Wdata_ram;
  input [11:0] Min_data_ram_size;
  input fuselector_BMEMORY_CTRLN_36_i0_LOAD;
  input fuselector_BMEMORY_CTRLN_36_i0_STORE;
  input fuselector_BMEMORY_CTRLN_36_i1_LOAD;
  input fuselector_BMEMORY_CTRLN_36_i1_STORE;
  input selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0;
  input selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0;
  input selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1;
  input selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0;
  input selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0;
  input selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0;
  input selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1;
  input selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0;
  input wrenable_reg_0;
  input wrenable_reg_1;
  input wrenable_reg_10;
  input wrenable_reg_11;
  input wrenable_reg_12;
  input wrenable_reg_13;
  input wrenable_reg_14;
  input wrenable_reg_2;
  input wrenable_reg_3;
  input wrenable_reg_4;
  input wrenable_reg_5;
  input wrenable_reg_6;
  input wrenable_reg_7;
  input wrenable_reg_8;
  input wrenable_reg_9;
  // OUT
  output [1:0] Mout_oe_ram;
  output [1:0] Mout_we_ram;
  output [63:0] Mout_addr_ram;
  output [63:0] Mout_Wdata_ram;
  output [11:0] Mout_data_ram_size;
  // Component and signal declarations
  wire [31:0] out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0;
  wire [31:0] out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0;
  wire [7:0] out_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0;
  wire [31:0] out_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0;
  wire [31:0] out_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1;
  wire [31:0] out_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0;
  wire [6:0] out_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0;
  wire [31:0] out_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0;
  wire [31:0] out_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1;
  wire [6:0] out_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0;
  wire out_UUdata_converter_FU_10_i0_fu_top_module_428530_428574;
  wire out_UUdata_converter_FU_11_i0_fu_top_module_428530_428575;
  wire out_UUdata_converter_FU_34_i0_fu_top_module_428530_428614;
  wire out_UUdata_converter_FU_8_i0_fu_top_module_428530_428569;
  wire out_UUdata_converter_FU_9_i0_fu_top_module_428530_428570;
  wire out_const_0;
  wire [4:0] out_const_1;
  wire [1:0] out_const_10;
  wire [3:0] out_const_11;
  wire [3:0] out_const_12;
  wire [31:0] out_const_13;
  wire [6:0] out_const_2;
  wire out_const_3;
  wire [1:0] out_const_4;
  wire [2:0] out_const_5;
  wire [3:0] out_const_6;
  wire [4:0] out_const_7;
  wire [63:0] out_const_8;
  wire [63:0] out_const_9;
  wire [3:0] out_conv_out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0_32_4;
  wire [5:0] out_conv_out_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0_7_6;
  wire [5:0] out_conv_out_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0_7_6;
  wire [6:0] out_conv_out_const_1_5_7;
  wire [7:0] out_conv_out_reg_12_reg_12_1_8;
  wire [7:0] out_conv_out_reg_13_reg_13_1_8;
  wire [7:0] out_conv_out_reg_14_reg_14_1_8;
  wire out_lut_expr_FU_30_i0_fu_top_module_428530_429079;
  wire out_lut_expr_FU_31_i0_fu_top_module_428530_429082;
  wire out_lut_expr_FU_32_i0_fu_top_module_428530_429085;
  wire out_lut_expr_FU_33_i0_fu_top_module_428530_428948;
  wire out_lut_expr_FU_6_i0_fu_top_module_428530_429075;
  wire out_lut_expr_FU_7_i0_fu_top_module_428530_428878;
  wire [31:0] out_reg_0_reg_0;
  wire out_reg_10_reg_10;
  wire out_reg_11_reg_11;
  wire out_reg_12_reg_12;
  wire out_reg_13_reg_13;
  wire out_reg_14_reg_14;
  wire [31:0] out_reg_1_reg_1;
  wire [31:0] out_reg_2_reg_2;
  wire out_reg_3_reg_3;
  wire out_reg_4_reg_4;
  wire out_reg_5_reg_5;
  wire out_reg_6_reg_6;
  wire out_reg_7_reg_7;
  wire out_reg_8_reg_8;
  wire out_reg_9_reg_9;
  wire [3:0] out_ui_bit_and_expr_FU_8_0_8_37_i0_fu_top_module_428530_428562;
  wire [31:0] out_ui_bit_ior_expr_FU_32_32_32_38_i0_fu_top_module_428530_428571;
  wire [31:0] out_ui_bit_ior_expr_FU_32_32_32_38_i1_fu_top_module_428530_428572;
  wire [31:0] out_ui_bit_ior_expr_FU_32_32_32_38_i2_fu_top_module_428530_428573;
  wire out_ui_eq_expr_FU_32_0_32_39_i0_fu_top_module_428530_428795;
  wire out_ui_eq_expr_FU_32_0_32_39_i1_fu_top_module_428530_428798;
  wire out_ui_eq_expr_FU_32_0_32_39_i2_fu_top_module_428530_428806;
  wire out_ui_extract_bit_expr_FU_12_i0_fu_top_module_428530_428971;
  wire out_ui_extract_bit_expr_FU_13_i0_fu_top_module_428530_428976;
  wire out_ui_extract_bit_expr_FU_14_i0_fu_top_module_428530_428981;
  wire out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428530_428985;
  wire out_ui_extract_bit_expr_FU_16_i0_fu_top_module_428530_428989;
  wire out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428530_428993;
  wire out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428530_428997;
  wire out_ui_extract_bit_expr_FU_19_i0_fu_top_module_428530_429001;
  wire out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428530_429005;
  wire out_ui_extract_bit_expr_FU_21_i0_fu_top_module_428530_429009;
  wire out_ui_extract_bit_expr_FU_22_i0_fu_top_module_428530_429013;
  wire out_ui_extract_bit_expr_FU_23_i0_fu_top_module_428530_429017;
  wire out_ui_extract_bit_expr_FU_24_i0_fu_top_module_428530_429021;
  wire out_ui_extract_bit_expr_FU_25_i0_fu_top_module_428530_429025;
  wire out_ui_extract_bit_expr_FU_26_i0_fu_top_module_428530_429029;
  wire out_ui_extract_bit_expr_FU_27_i0_fu_top_module_428530_429069;
  wire out_ui_extract_bit_expr_FU_28_i0_fu_top_module_428530_429062;
  wire out_ui_extract_bit_expr_FU_29_i0_fu_top_module_428530_429055;
  wire out_ui_extract_bit_expr_FU_2_i0_fu_top_module_428530_428952;
  wire out_ui_extract_bit_expr_FU_3_i0_fu_top_module_428530_428956;
  wire out_ui_extract_bit_expr_FU_4_i0_fu_top_module_428530_428960;
  wire out_ui_extract_bit_expr_FU_5_i0_fu_top_module_428530_428964;
  wire out_ui_ne_expr_FU_32_0_32_40_i0_fu_top_module_428530_428818;
  wire [31:0] out_ui_pointer_plus_expr_FU_32_0_32_41_i0_fu_top_module_428530_428556;
  wire [31:0] out_ui_pointer_plus_expr_FU_32_0_32_42_i0_fu_top_module_428530_428558;
  wire [31:0] out_ui_pointer_plus_expr_FU_32_0_32_43_i0_fu_top_module_428530_428560;
  wire [7:0] out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0;
  wire [7:0] out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1;
  wire [7:0] out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_2;
  
  BMEMORY_CTRLN #(.BITSIZE_in1(8),
    .PORTSIZE_in1(2),
    .BITSIZE_in2(32),
    .PORTSIZE_in2(2),
    .BITSIZE_in3(6),
    .PORTSIZE_in3(2),
    .BITSIZE_in4(1),
    .PORTSIZE_in4(2),
    .BITSIZE_sel_LOAD(1),
    .PORTSIZE_sel_LOAD(2),
    .BITSIZE_sel_STORE(1),
    .PORTSIZE_sel_STORE(2),
    .BITSIZE_out1(32),
    .PORTSIZE_out1(2),
    .BITSIZE_Min_oe_ram(1),
    .PORTSIZE_Min_oe_ram(2),
    .BITSIZE_Min_we_ram(1),
    .PORTSIZE_Min_we_ram(2),
    .BITSIZE_Mout_oe_ram(1),
    .PORTSIZE_Mout_oe_ram(2),
    .BITSIZE_Mout_we_ram(1),
    .PORTSIZE_Mout_we_ram(2),
    .BITSIZE_M_DataRdy(1),
    .PORTSIZE_M_DataRdy(2),
    .BITSIZE_Min_addr_ram(32),
    .PORTSIZE_Min_addr_ram(2),
    .BITSIZE_Mout_addr_ram(32),
    .PORTSIZE_Mout_addr_ram(2),
    .BITSIZE_M_Rdata_ram(32),
    .PORTSIZE_M_Rdata_ram(2),
    .BITSIZE_Min_Wdata_ram(32),
    .PORTSIZE_Min_Wdata_ram(2),
    .BITSIZE_Mout_Wdata_ram(32),
    .PORTSIZE_Mout_Wdata_ram(2),
    .BITSIZE_Min_data_ram_size(6),
    .PORTSIZE_Min_data_ram_size(2),
    .BITSIZE_Mout_data_ram_size(6),
    .PORTSIZE_Mout_data_ram_size(2)) BMEMORY_CTRLN_36_i0 (.out1({out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0,
      out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0}),
    .Mout_oe_ram(Mout_oe_ram),
    .Mout_we_ram(Mout_we_ram),
    .Mout_addr_ram(Mout_addr_ram),
    .Mout_Wdata_ram(Mout_Wdata_ram),
    .Mout_data_ram_size(Mout_data_ram_size),
    .clock(clock),
    .in1({out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1,
      out_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0}),
    .in2({out_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1,
      out_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0}),
    .in3({out_conv_out_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0_7_6,
      out_conv_out_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0_7_6}),
    .in4({out_const_3,
      out_const_3}),
    .sel_LOAD({fuselector_BMEMORY_CTRLN_36_i1_LOAD,
      fuselector_BMEMORY_CTRLN_36_i0_LOAD}),
    .sel_STORE({fuselector_BMEMORY_CTRLN_36_i1_STORE,
      fuselector_BMEMORY_CTRLN_36_i0_STORE}),
    .Min_oe_ram(Min_oe_ram),
    .Min_we_ram(Min_we_ram),
    .Min_addr_ram(Min_addr_ram),
    .M_Rdata_ram(M_Rdata_ram),
    .Min_Wdata_ram(Min_Wdata_ram),
    .Min_data_ram_size(Min_data_ram_size),
    .M_DataRdy(M_DataRdy));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_0_BMEMORY_CTRLN_36_i0_0_0_0 (.out1(out_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0),
    .sel(selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in2(out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_2));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_1_BMEMORY_CTRLN_36_i0_1_0_0 (.out1(out_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0),
    .sel(selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0),
    .in1(out_reg_0_reg_0),
    .in2(in_port_in));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_1_BMEMORY_CTRLN_36_i0_1_0_1 (.out1(out_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1),
    .sel(selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1),
    .in1(in_port_out_and),
    .in2(in_port_out_xor));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_1_BMEMORY_CTRLN_36_i0_1_1_0 (.out1(out_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0),
    .sel(selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0),
    .in1(out_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0),
    .in2(out_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1));
  MUX_GATE #(.BITSIZE_in1(7),
    .BITSIZE_in2(7),
    .BITSIZE_out1(7)) MUX_2_BMEMORY_CTRLN_36_i0_2_0_0 (.out1(out_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0),
    .sel(selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0),
    .in1(out_conv_out_const_1_5_7),
    .in2(out_const_2));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_5_BMEMORY_CTRLN_36_i1_1_0_0 (.out1(out_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0),
    .sel(selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0),
    .in1(out_reg_1_reg_1),
    .in2(in_port_out_or));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_5_BMEMORY_CTRLN_36_i1_1_0_1 (.out1(out_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1),
    .sel(selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1),
    .in1(out_ui_pointer_plus_expr_FU_32_0_32_41_i0_fu_top_module_428530_428556),
    .in2(out_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0));
  MUX_GATE #(.BITSIZE_in1(7),
    .BITSIZE_in2(7),
    .BITSIZE_out1(7)) MUX_6_BMEMORY_CTRLN_36_i1_2_0_0 (.out1(out_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0),
    .sel(selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0),
    .in1(out_conv_out_const_1_5_7),
    .in2(out_const_2));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_0 (.out1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in1(out_conv_out_reg_12_reg_12_1_8));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_1 (.out1(out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1),
    .in1(out_conv_out_reg_13_reg_13_1_8));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_2 (.out1(out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_2),
    .in1(out_conv_out_reg_14_reg_14_1_8));
  constant_value #(.BITSIZE_out1(1),
    .value(1'b0)) const_0 (.out1(out_const_0));
  constant_value #(.BITSIZE_out1(5),
    .value(5'b01000)) const_1 (.out1(out_const_1));
  constant_value #(.BITSIZE_out1(2),
    .value(2'b11)) const_10 (.out1(out_const_10));
  constant_value #(.BITSIZE_out1(4),
    .value(4'b1100)) const_11 (.out1(out_const_11));
  constant_value #(.BITSIZE_out1(4),
    .value(4'b1111)) const_12 (.out1(out_const_12));
  constant_value #(.BITSIZE_out1(32),
    .value(32'b11111111111111111111111111111111)) const_13 (.out1(out_const_13));
  constant_value #(.BITSIZE_out1(7),
    .value(7'b0100000)) const_2 (.out1(out_const_2));
  constant_value #(.BITSIZE_out1(1),
    .value(1'b1)) const_3 (.out1(out_const_3));
  constant_value #(.BITSIZE_out1(2),
    .value(2'b10)) const_4 (.out1(out_const_4));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b100)) const_5 (.out1(out_const_5));
  constant_value #(.BITSIZE_out1(4),
    .value(4'b1000)) const_6 (.out1(out_const_6));
  constant_value #(.BITSIZE_out1(5),
    .value(5'b10000)) const_7 (.out1(out_const_7));
  constant_value #(.BITSIZE_out1(64),
    .value(64'b1000000000000000000000000000000000000000000000000000000000000000)) const_8 (.out1(out_const_8));
  constant_value #(.BITSIZE_out1(64),
    .value(64'b1001011001101001011010011001011001101001100101101001011001101001)) const_9 (.out1(out_const_9));
  UUdata_converter_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(4)) conv_out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0_32_4 (.out1(out_conv_out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0_32_4),
    .in1(out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0));
  UUdata_converter_FU #(.BITSIZE_in1(7),
    .BITSIZE_out1(6)) conv_out_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0_7_6 (.out1(out_conv_out_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0_7_6),
    .in1(out_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0));
  UUdata_converter_FU #(.BITSIZE_in1(7),
    .BITSIZE_out1(6)) conv_out_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0_7_6 (.out1(out_conv_out_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0_7_6),
    .in1(out_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0));
  UUdata_converter_FU #(.BITSIZE_in1(5),
    .BITSIZE_out1(7)) conv_out_const_1_5_7 (.out1(out_conv_out_const_1_5_7),
    .in1(out_const_1));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(8)) conv_out_reg_12_reg_12_1_8 (.out1(out_conv_out_reg_12_reg_12_1_8),
    .in1(out_reg_12_reg_12));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(8)) conv_out_reg_13_reg_13_1_8 (.out1(out_conv_out_reg_13_reg_13_1_8),
    .in1(out_reg_13_reg_13));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(8)) conv_out_reg_14_reg_14_1_8 (.out1(out_conv_out_reg_14_reg_14_1_8),
    .in1(out_reg_14_reg_14));
  ui_pointer_plus_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(3),
    .BITSIZE_out1(32),
    .LSB_PARAMETER(0)) fu_top_module_428530_428556 (.out1(out_ui_pointer_plus_expr_FU_32_0_32_41_i0_fu_top_module_428530_428556),
    .in1(in_port_in),
    .in2(out_const_5));
  ui_pointer_plus_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(4),
    .BITSIZE_out1(32),
    .LSB_PARAMETER(0)) fu_top_module_428530_428558 (.out1(out_ui_pointer_plus_expr_FU_32_0_32_42_i0_fu_top_module_428530_428558),
    .in1(in_port_in),
    .in2(out_const_6));
  ui_pointer_plus_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(4),
    .BITSIZE_out1(32),
    .LSB_PARAMETER(0)) fu_top_module_428530_428560 (.out1(out_ui_pointer_plus_expr_FU_32_0_32_43_i0_fu_top_module_428530_428560),
    .in1(in_port_in),
    .in2(out_const_11));
  ui_bit_and_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_in2(4),
    .BITSIZE_out1(4)) fu_top_module_428530_428562 (.out1(out_ui_bit_and_expr_FU_8_0_8_37_i0_fu_top_module_428530_428562),
    .in1(out_conv_out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0_32_4),
    .in2(out_const_12));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428530_428569 (.out1(out_UUdata_converter_FU_8_i0_fu_top_module_428530_428569),
    .in1(out_lut_expr_FU_7_i0_fu_top_module_428530_428878));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428530_428570 (.out1(out_UUdata_converter_FU_9_i0_fu_top_module_428530_428570),
    .in1(out_UUdata_converter_FU_8_i0_fu_top_module_428530_428569));
  ui_bit_ior_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) fu_top_module_428530_428571 (.out1(out_ui_bit_ior_expr_FU_32_32_32_38_i0_fu_top_module_428530_428571),
    .in1(out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0),
    .in2(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0));
  ui_bit_ior_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) fu_top_module_428530_428572 (.out1(out_ui_bit_ior_expr_FU_32_32_32_38_i1_fu_top_module_428530_428572),
    .in1(out_reg_2_reg_2),
    .in2(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0));
  ui_bit_ior_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(4),
    .BITSIZE_out1(32)) fu_top_module_428530_428573 (.out1(out_ui_bit_ior_expr_FU_32_32_32_38_i2_fu_top_module_428530_428573),
    .in1(out_ui_bit_ior_expr_FU_32_32_32_38_i1_fu_top_module_428530_428572),
    .in2(out_ui_bit_and_expr_FU_8_0_8_37_i0_fu_top_module_428530_428562));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428530_428574 (.out1(out_UUdata_converter_FU_10_i0_fu_top_module_428530_428574),
    .in1(out_ui_ne_expr_FU_32_0_32_40_i0_fu_top_module_428530_428818));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428530_428575 (.out1(out_UUdata_converter_FU_11_i0_fu_top_module_428530_428575),
    .in1(out_UUdata_converter_FU_10_i0_fu_top_module_428530_428574));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428530_428614 (.out1(out_UUdata_converter_FU_34_i0_fu_top_module_428530_428614),
    .in1(out_lut_expr_FU_33_i0_fu_top_module_428530_428948));
  ui_eq_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(1)) fu_top_module_428530_428795 (.out1(out_ui_eq_expr_FU_32_0_32_39_i0_fu_top_module_428530_428795),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_13));
  ui_eq_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(1)) fu_top_module_428530_428798 (.out1(out_ui_eq_expr_FU_32_0_32_39_i1_fu_top_module_428530_428798),
    .in1(out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0),
    .in2(out_const_13));
  ui_eq_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(1)) fu_top_module_428530_428806 (.out1(out_ui_eq_expr_FU_32_0_32_39_i2_fu_top_module_428530_428806),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_13));
  ui_ne_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(1),
    .BITSIZE_out1(1)) fu_top_module_428530_428818 (.out1(out_ui_ne_expr_FU_32_0_32_40_i0_fu_top_module_428530_428818),
    .in1(out_ui_bit_ior_expr_FU_32_32_32_38_i2_fu_top_module_428530_428573),
    .in2(out_const_0));
  lut_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_out1(1)) fu_top_module_428530_428878 (.out1(out_lut_expr_FU_7_i0_fu_top_module_428530_428878),
    .in1(out_const_6),
    .in2(out_reg_3_reg_3),
    .in3(out_lut_expr_FU_6_i0_fu_top_module_428530_429075),
    .in4(1'b0),
    .in5(1'b0),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(64),
    .BITSIZE_out1(1)) fu_top_module_428530_428948 (.out1(out_lut_expr_FU_33_i0_fu_top_module_428530_428948),
    .in1(out_const_9),
    .in2(out_ui_extract_bit_expr_FU_2_i0_fu_top_module_428530_428952),
    .in3(out_ui_extract_bit_expr_FU_4_i0_fu_top_module_428530_428960),
    .in4(out_reg_10_reg_10),
    .in5(out_reg_9_reg_9),
    .in6(out_ui_extract_bit_expr_FU_29_i0_fu_top_module_428530_429055),
    .in7(out_lut_expr_FU_32_i0_fu_top_module_428530_429085),
    .in8(1'b0),
    .in9(1'b0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_in2(1)) fu_top_module_428530_428952 (.out1(out_ui_extract_bit_expr_FU_2_i0_fu_top_module_428530_428952),
    .in1(out_conv_out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0_32_4),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_in2(1)) fu_top_module_428530_428956 (.out1(out_ui_extract_bit_expr_FU_3_i0_fu_top_module_428530_428956),
    .in1(out_conv_out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0_32_4),
    .in2(out_const_3));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_in2(2)) fu_top_module_428530_428960 (.out1(out_ui_extract_bit_expr_FU_4_i0_fu_top_module_428530_428960),
    .in1(out_conv_out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0_32_4),
    .in2(out_const_4));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_in2(2)) fu_top_module_428530_428964 (.out1(out_ui_extract_bit_expr_FU_5_i0_fu_top_module_428530_428964),
    .in1(out_conv_out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0_32_4),
    .in2(out_const_10));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(4)) fu_top_module_428530_428971 (.out1(out_ui_extract_bit_expr_FU_12_i0_fu_top_module_428530_428971),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_6));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(5)) fu_top_module_428530_428976 (.out1(out_ui_extract_bit_expr_FU_13_i0_fu_top_module_428530_428976),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_7));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(3)) fu_top_module_428530_428981 (.out1(out_ui_extract_bit_expr_FU_14_i0_fu_top_module_428530_428981),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_5));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(2)) fu_top_module_428530_428985 (.out1(out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428530_428985),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_4));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(1)) fu_top_module_428530_428989 (.out1(out_ui_extract_bit_expr_FU_16_i0_fu_top_module_428530_428989),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_3));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(4)) fu_top_module_428530_428993 (.out1(out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428530_428993),
    .in1(out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0),
    .in2(out_const_6));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(5)) fu_top_module_428530_428997 (.out1(out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428530_428997),
    .in1(out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0),
    .in2(out_const_7));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(3)) fu_top_module_428530_429001 (.out1(out_ui_extract_bit_expr_FU_19_i0_fu_top_module_428530_429001),
    .in1(out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0),
    .in2(out_const_5));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(2)) fu_top_module_428530_429005 (.out1(out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428530_429005),
    .in1(out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0),
    .in2(out_const_4));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(1)) fu_top_module_428530_429009 (.out1(out_ui_extract_bit_expr_FU_21_i0_fu_top_module_428530_429009),
    .in1(out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0),
    .in2(out_const_3));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(4)) fu_top_module_428530_429013 (.out1(out_ui_extract_bit_expr_FU_22_i0_fu_top_module_428530_429013),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_6));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(5)) fu_top_module_428530_429017 (.out1(out_ui_extract_bit_expr_FU_23_i0_fu_top_module_428530_429017),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_7));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(3)) fu_top_module_428530_429021 (.out1(out_ui_extract_bit_expr_FU_24_i0_fu_top_module_428530_429021),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_5));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(2)) fu_top_module_428530_429025 (.out1(out_ui_extract_bit_expr_FU_25_i0_fu_top_module_428530_429025),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_4));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(1)) fu_top_module_428530_429029 (.out1(out_ui_extract_bit_expr_FU_26_i0_fu_top_module_428530_429029),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_3));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(1)) fu_top_module_428530_429055 (.out1(out_ui_extract_bit_expr_FU_29_i0_fu_top_module_428530_429055),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(1)) fu_top_module_428530_429062 (.out1(out_ui_extract_bit_expr_FU_28_i0_fu_top_module_428530_429062),
    .in1(out_BMEMORY_CTRLN_36_i1_BMEMORY_CTRLN_36_i0),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(1)) fu_top_module_428530_429069 (.out1(out_ui_extract_bit_expr_FU_27_i0_fu_top_module_428530_429069),
    .in1(out_BMEMORY_CTRLN_36_i0_BMEMORY_CTRLN_36_i0),
    .in2(out_const_0));
  lut_expr_FU #(.BITSIZE_in1(64),
    .BITSIZE_out1(1)) fu_top_module_428530_429075 (.out1(out_lut_expr_FU_6_i0_fu_top_module_428530_429075),
    .in1(out_const_8),
    .in2(out_ui_extract_bit_expr_FU_2_i0_fu_top_module_428530_428952),
    .in3(out_ui_extract_bit_expr_FU_3_i0_fu_top_module_428530_428956),
    .in4(out_ui_extract_bit_expr_FU_4_i0_fu_top_module_428530_428960),
    .in5(out_ui_extract_bit_expr_FU_5_i0_fu_top_module_428530_428964),
    .in6(out_reg_4_reg_4),
    .in7(out_ui_eq_expr_FU_32_0_32_39_i2_fu_top_module_428530_428806),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(64),
    .BITSIZE_out1(1)) fu_top_module_428530_429079 (.out1(out_lut_expr_FU_30_i0_fu_top_module_428530_429079),
    .in1(out_const_9),
    .in2(out_ui_extract_bit_expr_FU_12_i0_fu_top_module_428530_428971),
    .in3(out_ui_extract_bit_expr_FU_13_i0_fu_top_module_428530_428976),
    .in4(out_ui_extract_bit_expr_FU_14_i0_fu_top_module_428530_428981),
    .in5(out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428530_428985),
    .in6(out_ui_extract_bit_expr_FU_16_i0_fu_top_module_428530_428989),
    .in7(out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428530_428993),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(64),
    .BITSIZE_out1(1)) fu_top_module_428530_429082 (.out1(out_lut_expr_FU_31_i0_fu_top_module_428530_429082),
    .in1(out_const_9),
    .in2(out_reg_5_reg_5),
    .in3(out_reg_6_reg_6),
    .in4(out_reg_7_reg_7),
    .in5(out_reg_8_reg_8),
    .in6(out_ui_extract_bit_expr_FU_22_i0_fu_top_module_428530_429013),
    .in7(out_reg_11_reg_11),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(64),
    .BITSIZE_out1(1)) fu_top_module_428530_429085 (.out1(out_lut_expr_FU_32_i0_fu_top_module_428530_429085),
    .in1(out_const_9),
    .in2(out_ui_extract_bit_expr_FU_3_i0_fu_top_module_428530_428956),
    .in3(out_ui_extract_bit_expr_FU_23_i0_fu_top_module_428530_429017),
    .in4(out_ui_extract_bit_expr_FU_24_i0_fu_top_module_428530_429021),
    .in5(out_ui_extract_bit_expr_FU_25_i0_fu_top_module_428530_429025),
    .in6(out_ui_extract_bit_expr_FU_26_i0_fu_top_module_428530_429029),
    .in7(out_lut_expr_FU_31_i0_fu_top_module_428530_429082),
    .in8(1'b0),
    .in9(1'b0));
  register_STD #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_0 (.out1(out_reg_0_reg_0),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_pointer_plus_expr_FU_32_0_32_42_i0_fu_top_module_428530_428558),
    .wenable(wrenable_reg_0));
  register_STD #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_1 (.out1(out_reg_1_reg_1),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_pointer_plus_expr_FU_32_0_32_43_i0_fu_top_module_428530_428560),
    .wenable(wrenable_reg_1));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_10 (.out1(out_reg_10_reg_10),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_extract_bit_expr_FU_27_i0_fu_top_module_428530_429069),
    .wenable(wrenable_reg_10));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_11 (.out1(out_reg_11_reg_11),
    .clock(clock),
    .reset(reset),
    .in1(out_lut_expr_FU_30_i0_fu_top_module_428530_429079),
    .wenable(wrenable_reg_11));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_12 (.out1(out_reg_12_reg_12),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_9_i0_fu_top_module_428530_428570),
    .wenable(wrenable_reg_12));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_13 (.out1(out_reg_13_reg_13),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_11_i0_fu_top_module_428530_428575),
    .wenable(wrenable_reg_13));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_14 (.out1(out_reg_14_reg_14),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_34_i0_fu_top_module_428530_428614),
    .wenable(wrenable_reg_14));
  register_STD #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_2 (.out1(out_reg_2_reg_2),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_bit_ior_expr_FU_32_32_32_38_i0_fu_top_module_428530_428571),
    .wenable(wrenable_reg_2));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_3 (.out1(out_reg_3_reg_3),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_eq_expr_FU_32_0_32_39_i0_fu_top_module_428530_428795),
    .wenable(wrenable_reg_3));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_4 (.out1(out_reg_4_reg_4),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_eq_expr_FU_32_0_32_39_i1_fu_top_module_428530_428798),
    .wenable(wrenable_reg_4));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_5 (.out1(out_reg_5_reg_5),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428530_428997),
    .wenable(wrenable_reg_5));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_6 (.out1(out_reg_6_reg_6),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_extract_bit_expr_FU_19_i0_fu_top_module_428530_429001),
    .wenable(wrenable_reg_6));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_7 (.out1(out_reg_7_reg_7),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428530_429005),
    .wenable(wrenable_reg_7));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_8 (.out1(out_reg_8_reg_8),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_extract_bit_expr_FU_21_i0_fu_top_module_428530_429009),
    .wenable(wrenable_reg_8));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_9 (.out1(out_reg_9_reg_9),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_extract_bit_expr_FU_28_i0_fu_top_module_428530_429062),
    .wenable(wrenable_reg_9));

endmodule

// FSM based controller description for top_module
// This component has been derived from the input source code and so it does not fall under the copyright of PandA framework, but it follows the input source code copyright, and may be aggregated with components of the BAMBU/PANDA IP LIBRARY.
// Author(s): Component automatically generated by bambu
// License: THIS COMPONENT IS PROVIDED "AS IS" AND WITHOUT ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, WITHOUT LIMITATION, THE IMPLIED WARRANTIES OF MERCHANTIBILITY AND FITNESS FOR A PARTICULAR PURPOSE.
`timescale 1ns / 1ps
module controller_top_module(done_port,
  fuselector_BMEMORY_CTRLN_36_i0_LOAD,
  fuselector_BMEMORY_CTRLN_36_i0_STORE,
  fuselector_BMEMORY_CTRLN_36_i1_LOAD,
  fuselector_BMEMORY_CTRLN_36_i1_STORE,
  selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0,
  selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0,
  selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1,
  selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0,
  selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0,
  selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0,
  selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1,
  selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0,
  wrenable_reg_0,
  wrenable_reg_1,
  wrenable_reg_10,
  wrenable_reg_11,
  wrenable_reg_12,
  wrenable_reg_13,
  wrenable_reg_14,
  wrenable_reg_2,
  wrenable_reg_3,
  wrenable_reg_4,
  wrenable_reg_5,
  wrenable_reg_6,
  wrenable_reg_7,
  wrenable_reg_8,
  wrenable_reg_9,
  clock,
  reset,
  start_port);
  // IN
  input clock;
  input reset;
  input start_port;
  // OUT
  output done_port;
  output fuselector_BMEMORY_CTRLN_36_i0_LOAD;
  output fuselector_BMEMORY_CTRLN_36_i0_STORE;
  output fuselector_BMEMORY_CTRLN_36_i1_LOAD;
  output fuselector_BMEMORY_CTRLN_36_i1_STORE;
  output selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0;
  output selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0;
  output selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1;
  output selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0;
  output selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0;
  output selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0;
  output selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1;
  output selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0;
  output wrenable_reg_0;
  output wrenable_reg_1;
  output wrenable_reg_10;
  output wrenable_reg_11;
  output wrenable_reg_12;
  output wrenable_reg_13;
  output wrenable_reg_14;
  output wrenable_reg_2;
  output wrenable_reg_3;
  output wrenable_reg_4;
  output wrenable_reg_5;
  output wrenable_reg_6;
  output wrenable_reg_7;
  output wrenable_reg_8;
  output wrenable_reg_9;
  parameter [6:0] S_0 = 7'b0000001,
    S_1 = 7'b0000010,
    S_2 = 7'b0000100,
    S_3 = 7'b0001000,
    S_4 = 7'b0010000,
    S_5 = 7'b0100000,
    S_6 = 7'b1000000;
  reg [6:0] _present_state=S_0, _next_state;
  reg done_port;
  reg fuselector_BMEMORY_CTRLN_36_i0_LOAD;
  reg fuselector_BMEMORY_CTRLN_36_i0_STORE;
  reg fuselector_BMEMORY_CTRLN_36_i1_LOAD;
  reg fuselector_BMEMORY_CTRLN_36_i1_STORE;
  reg selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0;
  reg selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0;
  reg selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1;
  reg selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0;
  reg selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0;
  reg selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0;
  reg selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1;
  reg selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0;
  reg wrenable_reg_0;
  reg wrenable_reg_1;
  reg wrenable_reg_10;
  reg wrenable_reg_11;
  reg wrenable_reg_12;
  reg wrenable_reg_13;
  reg wrenable_reg_14;
  reg wrenable_reg_2;
  reg wrenable_reg_3;
  reg wrenable_reg_4;
  reg wrenable_reg_5;
  reg wrenable_reg_6;
  reg wrenable_reg_7;
  reg wrenable_reg_8;
  reg wrenable_reg_9;
  
  always @(posedge clock)
    if (reset == 1'b0) _present_state <= S_0;
    else _present_state <= _next_state;
  
  always @(*)
  begin
    done_port = 1'b0;
    fuselector_BMEMORY_CTRLN_36_i0_LOAD = 1'b0;
    fuselector_BMEMORY_CTRLN_36_i0_STORE = 1'b0;
    fuselector_BMEMORY_CTRLN_36_i1_LOAD = 1'b0;
    fuselector_BMEMORY_CTRLN_36_i1_STORE = 1'b0;
    selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0 = 1'b0;
    selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0 = 1'b0;
    selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1 = 1'b0;
    selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0 = 1'b0;
    selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0 = 1'b0;
    selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0 = 1'b0;
    selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1 = 1'b0;
    selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0 = 1'b0;
    wrenable_reg_0 = 1'b0;
    wrenable_reg_1 = 1'b0;
    wrenable_reg_10 = 1'b0;
    wrenable_reg_11 = 1'b0;
    wrenable_reg_12 = 1'b0;
    wrenable_reg_13 = 1'b0;
    wrenable_reg_14 = 1'b0;
    wrenable_reg_2 = 1'b0;
    wrenable_reg_3 = 1'b0;
    wrenable_reg_4 = 1'b0;
    wrenable_reg_5 = 1'b0;
    wrenable_reg_6 = 1'b0;
    wrenable_reg_7 = 1'b0;
    wrenable_reg_8 = 1'b0;
    wrenable_reg_9 = 1'b0;
    case (_present_state)
      S_0 :
        if(start_port == 1'b1)
        begin
          fuselector_BMEMORY_CTRLN_36_i0_LOAD = 1'b1;
          fuselector_BMEMORY_CTRLN_36_i1_LOAD = 1'b1;
          selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0 = 1'b1;
          selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1 = 1'b1;
          wrenable_reg_0 = 1'b1;
          wrenable_reg_1 = 1'b1;
          _next_state = S_1;
        end
        else
        begin
          _next_state = S_0;
        end
      S_1 :
        begin
          fuselector_BMEMORY_CTRLN_36_i0_LOAD = 1'b1;
          fuselector_BMEMORY_CTRLN_36_i1_LOAD = 1'b1;
          selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0 = 1'b1;
          selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0 = 1'b1;
          selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0 = 1'b1;
          wrenable_reg_10 = 1'b1;
          wrenable_reg_11 = 1'b1;
          wrenable_reg_2 = 1'b1;
          wrenable_reg_3 = 1'b1;
          wrenable_reg_4 = 1'b1;
          wrenable_reg_5 = 1'b1;
          wrenable_reg_6 = 1'b1;
          wrenable_reg_7 = 1'b1;
          wrenable_reg_8 = 1'b1;
          wrenable_reg_9 = 1'b1;
          _next_state = S_2;
        end
      S_2 :
        begin
          wrenable_reg_12 = 1'b1;
          wrenable_reg_13 = 1'b1;
          wrenable_reg_14 = 1'b1;
          _next_state = S_3;
        end
      S_3 :
        begin
          fuselector_BMEMORY_CTRLN_36_i0_STORE = 1'b1;
          selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0 = 1'b1;
          selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1 = 1'b1;
          selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0 = 1'b1;
          _next_state = S_4;
        end
      S_4 :
        begin
          fuselector_BMEMORY_CTRLN_36_i1_STORE = 1'b1;
          selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0 = 1'b1;
          _next_state = S_5;
        end
      S_5 :
        begin
          fuselector_BMEMORY_CTRLN_36_i0_STORE = 1'b1;
          selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0 = 1'b1;
          _next_state = S_6;
          done_port = 1'b1;
        end
      S_6 :
        begin
          _next_state = S_0;
        end
      default :
        begin
          _next_state = S_0;
        end
    endcase
  end
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Marco Lattuada <marco.lattuada@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module flipflop_AR(clock,
  reset,
  in1,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_out1=1;
  // IN
  input clock;
  input reset;
  input in1;
  // OUT
  output out1;
  
  reg reg_out1 =0;
  assign out1 = reg_out1;
  always @(posedge clock or negedge reset)
    if (reset == 1'b0)
      reg_out1 <= {BITSIZE_out1{1'b0}};
    else
      reg_out1 <= in1;
endmodule

// Top component for top_module
// This component has been derived from the input source code and so it does not fall under the copyright of PandA framework, but it follows the input source code copyright, and may be aggregated with components of the BAMBU/PANDA IP LIBRARY.
// Author(s): Component automatically generated by bambu
// License: THIS COMPONENT IS PROVIDED "AS IS" AND WITHOUT ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, WITHOUT LIMITATION, THE IMPLIED WARRANTIES OF MERCHANTIBILITY AND FITNESS FOR A PARTICULAR PURPOSE.
`timescale 1ns / 1ps
module _top_module(clock,
  reset,
  start_port,
  done_port,
  in,
  out_and,
  out_or,
  out_xor,
  M_Rdata_ram,
  M_DataRdy,
  Min_oe_ram,
  Min_we_ram,
  Min_addr_ram,
  Min_Wdata_ram,
  Min_data_ram_size,
  Mout_oe_ram,
  Mout_we_ram,
  Mout_addr_ram,
  Mout_Wdata_ram,
  Mout_data_ram_size);
  // IN
  input clock;
  input reset;
  input start_port;
  input [31:0] in;
  input [31:0] out_and;
  input [31:0] out_or;
  input [31:0] out_xor;
  input [63:0] M_Rdata_ram;
  input [1:0] M_DataRdy;
  input [1:0] Min_oe_ram;
  input [1:0] Min_we_ram;
  input [63:0] Min_addr_ram;
  input [63:0] Min_Wdata_ram;
  input [11:0] Min_data_ram_size;
  // OUT
  output done_port;
  output [1:0] Mout_oe_ram;
  output [1:0] Mout_we_ram;
  output [63:0] Mout_addr_ram;
  output [63:0] Mout_Wdata_ram;
  output [11:0] Mout_data_ram_size;
  // Component and signal declarations
  wire done_delayed_REG_signal_in;
  wire done_delayed_REG_signal_out;
  wire fuselector_BMEMORY_CTRLN_36_i0_LOAD;
  wire fuselector_BMEMORY_CTRLN_36_i0_STORE;
  wire fuselector_BMEMORY_CTRLN_36_i1_LOAD;
  wire fuselector_BMEMORY_CTRLN_36_i1_STORE;
  wire selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0;
  wire selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0;
  wire selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1;
  wire selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0;
  wire selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0;
  wire selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0;
  wire selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1;
  wire selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0;
  wire wrenable_reg_0;
  wire wrenable_reg_1;
  wire wrenable_reg_10;
  wire wrenable_reg_11;
  wire wrenable_reg_12;
  wire wrenable_reg_13;
  wire wrenable_reg_14;
  wire wrenable_reg_2;
  wire wrenable_reg_3;
  wire wrenable_reg_4;
  wire wrenable_reg_5;
  wire wrenable_reg_6;
  wire wrenable_reg_7;
  wire wrenable_reg_8;
  wire wrenable_reg_9;
  
  controller_top_module Controller_i (.done_port(done_delayed_REG_signal_in),
    .fuselector_BMEMORY_CTRLN_36_i0_LOAD(fuselector_BMEMORY_CTRLN_36_i0_LOAD),
    .fuselector_BMEMORY_CTRLN_36_i0_STORE(fuselector_BMEMORY_CTRLN_36_i0_STORE),
    .fuselector_BMEMORY_CTRLN_36_i1_LOAD(fuselector_BMEMORY_CTRLN_36_i1_LOAD),
    .fuselector_BMEMORY_CTRLN_36_i1_STORE(fuselector_BMEMORY_CTRLN_36_i1_STORE),
    .selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0(selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0),
    .selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0(selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0),
    .selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1(selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1),
    .selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0(selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0),
    .selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0(selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0),
    .selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0(selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0),
    .selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1(selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1),
    .selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0(selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0),
    .wrenable_reg_0(wrenable_reg_0),
    .wrenable_reg_1(wrenable_reg_1),
    .wrenable_reg_10(wrenable_reg_10),
    .wrenable_reg_11(wrenable_reg_11),
    .wrenable_reg_12(wrenable_reg_12),
    .wrenable_reg_13(wrenable_reg_13),
    .wrenable_reg_14(wrenable_reg_14),
    .wrenable_reg_2(wrenable_reg_2),
    .wrenable_reg_3(wrenable_reg_3),
    .wrenable_reg_4(wrenable_reg_4),
    .wrenable_reg_5(wrenable_reg_5),
    .wrenable_reg_6(wrenable_reg_6),
    .wrenable_reg_7(wrenable_reg_7),
    .wrenable_reg_8(wrenable_reg_8),
    .wrenable_reg_9(wrenable_reg_9),
    .clock(clock),
    .reset(reset),
    .start_port(start_port));
  datapath_top_module Datapath_i (.Mout_oe_ram(Mout_oe_ram),
    .Mout_we_ram(Mout_we_ram),
    .Mout_addr_ram(Mout_addr_ram),
    .Mout_Wdata_ram(Mout_Wdata_ram),
    .Mout_data_ram_size(Mout_data_ram_size),
    .clock(clock),
    .reset(reset),
    .in_port_in(in),
    .in_port_out_and(out_and),
    .in_port_out_or(out_or),
    .in_port_out_xor(out_xor),
    .M_Rdata_ram(M_Rdata_ram),
    .M_DataRdy(M_DataRdy),
    .Min_oe_ram(Min_oe_ram),
    .Min_we_ram(Min_we_ram),
    .Min_addr_ram(Min_addr_ram),
    .Min_Wdata_ram(Min_Wdata_ram),
    .Min_data_ram_size(Min_data_ram_size),
    .fuselector_BMEMORY_CTRLN_36_i0_LOAD(fuselector_BMEMORY_CTRLN_36_i0_LOAD),
    .fuselector_BMEMORY_CTRLN_36_i0_STORE(fuselector_BMEMORY_CTRLN_36_i0_STORE),
    .fuselector_BMEMORY_CTRLN_36_i1_LOAD(fuselector_BMEMORY_CTRLN_36_i1_LOAD),
    .fuselector_BMEMORY_CTRLN_36_i1_STORE(fuselector_BMEMORY_CTRLN_36_i1_STORE),
    .selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0(selector_MUX_0_BMEMORY_CTRLN_36_i0_0_0_0),
    .selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0(selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_0),
    .selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1(selector_MUX_1_BMEMORY_CTRLN_36_i0_1_0_1),
    .selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0(selector_MUX_1_BMEMORY_CTRLN_36_i0_1_1_0),
    .selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0(selector_MUX_2_BMEMORY_CTRLN_36_i0_2_0_0),
    .selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0(selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_0),
    .selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1(selector_MUX_5_BMEMORY_CTRLN_36_i1_1_0_1),
    .selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0(selector_MUX_6_BMEMORY_CTRLN_36_i1_2_0_0),
    .wrenable_reg_0(wrenable_reg_0),
    .wrenable_reg_1(wrenable_reg_1),
    .wrenable_reg_10(wrenable_reg_10),
    .wrenable_reg_11(wrenable_reg_11),
    .wrenable_reg_12(wrenable_reg_12),
    .wrenable_reg_13(wrenable_reg_13),
    .wrenable_reg_14(wrenable_reg_14),
    .wrenable_reg_2(wrenable_reg_2),
    .wrenable_reg_3(wrenable_reg_3),
    .wrenable_reg_4(wrenable_reg_4),
    .wrenable_reg_5(wrenable_reg_5),
    .wrenable_reg_6(wrenable_reg_6),
    .wrenable_reg_7(wrenable_reg_7),
    .wrenable_reg_8(wrenable_reg_8),
    .wrenable_reg_9(wrenable_reg_9));
  flipflop_AR #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) done_delayed_REG (.out1(done_delayed_REG_signal_out),
    .clock(clock),
    .reset(reset),
    .in1(done_delayed_REG_signal_in));
  // io-signal post fix
  assign done_port = done_delayed_REG_signal_out;

endmodule

// Minimal interface for function: top_module
// This component has been derived from the input source code and so it does not fall under the copyright of PandA framework, but it follows the input source code copyright, and may be aggregated with components of the BAMBU/PANDA IP LIBRARY.
// Author(s): Component automatically generated by bambu
// License: THIS COMPONENT IS PROVIDED "AS IS" AND WITHOUT ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, WITHOUT LIMITATION, THE IMPLIED WARRANTIES OF MERCHANTIBILITY AND FITNESS FOR A PARTICULAR PURPOSE.
`timescale 1ns / 1ps
module top_module(clock,
  reset,
  start_port,
  in,
  out_and,
  out_or,
  out_xor,
  M_Rdata_ram,
  M_DataRdy,
  done_port,
  Mout_oe_ram,
  Mout_we_ram,
  Mout_addr_ram,
  Mout_Wdata_ram,
  Mout_data_ram_size);
  // IN
  input clock;
  input reset;
  input start_port;
  input [31:0] in;
  input [31:0] out_and;
  input [31:0] out_or;
  input [31:0] out_xor;
  input [63:0] M_Rdata_ram;
  input [1:0] M_DataRdy;
  // OUT
  output done_port;
  output [1:0] Mout_oe_ram;
  output [1:0] Mout_we_ram;
  output [63:0] Mout_addr_ram;
  output [63:0] Mout_Wdata_ram;
  output [11:0] Mout_data_ram_size;
  // Component and signal declarations
  
  _top_module _top_module_i0 (.done_port(done_port),
    .Mout_oe_ram(Mout_oe_ram),
    .Mout_we_ram(Mout_we_ram),
    .Mout_addr_ram(Mout_addr_ram),
    .Mout_Wdata_ram(Mout_Wdata_ram),
    .Mout_data_ram_size(Mout_data_ram_size),
    .clock(clock),
    .reset(reset),
    .start_port(start_port),
    .in(in),
    .out_and(out_and),
    .out_or(out_or),
    .out_xor(out_xor),
    .M_Rdata_ram(M_Rdata_ram),
    .M_DataRdy(M_DataRdy),
    .Min_oe_ram({1'b0,
      1'b0}),
    .Min_we_ram({1'b0,
      1'b0}),
    .Min_addr_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .Min_Wdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .Min_data_ram_size({6'b000000,
      6'b000000}));

endmodule


