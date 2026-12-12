// 
// Politecnico di Milano
// Code created using PandA - Version: PandA 2024.10 - Revision c2ba6936ca2ed63137095fea0b630a1c66e20e63-main - Date 2026-03-16T04:23:58
// Bambu executed with: /tmp/.mount_bambuDMNhYc/usr/bin/bambu --top-fname=top_module -Iwork/google_gemini-3-pro-preview_bambu_c__anthropic_claude-sonnet-4.6_fpga/VE_always_if2/_include top.c 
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
  in_port_cpu_overheated,
  in_port_shut_off_computer,
  in_port_arrived,
  in_port_gas_tank_empty,
  in_port_keep_driving,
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
  fuselector_BMEMORY_CTRLN_37_i0_LOAD,
  fuselector_BMEMORY_CTRLN_37_i0_STORE,
  selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0,
  selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0,
  wrenable_reg_0);
  // IN
  input clock;
  input reset;
  input [7:0] in_port_cpu_overheated;
  input [31:0] in_port_shut_off_computer;
  input [7:0] in_port_arrived;
  input [7:0] in_port_gas_tank_empty;
  input [31:0] in_port_keep_driving;
  input [15:0] M_Rdata_ram;
  input [1:0] M_DataRdy;
  input [1:0] Min_oe_ram;
  input [1:0] Min_we_ram;
  input [63:0] Min_addr_ram;
  input [15:0] Min_Wdata_ram;
  input [7:0] Min_data_ram_size;
  input fuselector_BMEMORY_CTRLN_37_i0_LOAD;
  input fuselector_BMEMORY_CTRLN_37_i0_STORE;
  input selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0;
  input selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0;
  input wrenable_reg_0;
  // OUT
  output [1:0] Mout_oe_ram;
  output [1:0] Mout_we_ram;
  output [63:0] Mout_addr_ram;
  output [15:0] Mout_Wdata_ram;
  output [7:0] Mout_data_ram_size;
  // Component and signal declarations
  wire null_out_signal_BMEMORY_CTRLN_37_i0_out1_0;
  wire null_out_signal_BMEMORY_CTRLN_37_i0_out1_1;
  wire [7:0] out_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0;
  wire [31:0] out_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0;
  wire out_UUdata_converter_FU_12_i0_fu_top_module_428528_428559;
  wire out_UUdata_converter_FU_13_i0_fu_top_module_428528_428560;
  wire out_UUdata_converter_FU_34_i0_fu_top_module_428528_428563;
  wire out_UUdata_converter_FU_35_i0_fu_top_module_428528_428564;
  wire out_const_0;
  wire [4:0] out_const_1;
  wire [2:0] out_const_10;
  wire [7:0] out_const_11;
  wire out_const_2;
  wire [1:0] out_const_3;
  wire [2:0] out_const_4;
  wire [16:0] out_const_5;
  wire [48:0] out_const_6;
  wire [2:0] out_const_7;
  wire [1:0] out_const_8;
  wire [2:0] out_const_9;
  wire [7:0] out_conv_out_UUdata_converter_FU_13_i0_fu_top_module_428528_428560_1_8;
  wire [3:0] out_conv_out_const_1_5_4;
  wire [7:0] out_conv_out_reg_0_reg_0_1_8;
  wire out_lut_expr_FU_10_i0_fu_top_module_428528_428754;
  wire out_lut_expr_FU_11_i0_fu_top_module_428528_428618;
  wire out_lut_expr_FU_30_i0_fu_top_module_428528_428759;
  wire out_lut_expr_FU_31_i0_fu_top_module_428528_428762;
  wire out_lut_expr_FU_32_i0_fu_top_module_428528_428766;
  wire out_lut_expr_FU_33_i0_fu_top_module_428528_428621;
  wire out_reg_0_reg_0;
  wire out_ui_extract_bit_expr_FU_14_i0_fu_top_module_428528_428698;
  wire out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428528_428701;
  wire out_ui_extract_bit_expr_FU_16_i0_fu_top_module_428528_428705;
  wire out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428528_428708;
  wire out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428528_428712;
  wire out_ui_extract_bit_expr_FU_19_i0_fu_top_module_428528_428715;
  wire out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428528_428719;
  wire out_ui_extract_bit_expr_FU_21_i0_fu_top_module_428528_428722;
  wire out_ui_extract_bit_expr_FU_22_i0_fu_top_module_428528_428726;
  wire out_ui_extract_bit_expr_FU_23_i0_fu_top_module_428528_428729;
  wire out_ui_extract_bit_expr_FU_24_i0_fu_top_module_428528_428733;
  wire out_ui_extract_bit_expr_FU_25_i0_fu_top_module_428528_428736;
  wire out_ui_extract_bit_expr_FU_26_i0_fu_top_module_428528_428740;
  wire out_ui_extract_bit_expr_FU_27_i0_fu_top_module_428528_428743;
  wire out_ui_extract_bit_expr_FU_28_i0_fu_top_module_428528_428747;
  wire out_ui_extract_bit_expr_FU_29_i0_fu_top_module_428528_428750;
  wire out_ui_extract_bit_expr_FU_2_i0_fu_top_module_428528_428634;
  wire out_ui_extract_bit_expr_FU_3_i0_fu_top_module_428528_428637;
  wire out_ui_extract_bit_expr_FU_4_i0_fu_top_module_428528_428641;
  wire out_ui_extract_bit_expr_FU_5_i0_fu_top_module_428528_428645;
  wire out_ui_extract_bit_expr_FU_6_i0_fu_top_module_428528_428653;
  wire out_ui_extract_bit_expr_FU_7_i0_fu_top_module_428528_428657;
  wire out_ui_extract_bit_expr_FU_8_i0_fu_top_module_428528_428661;
  wire out_ui_extract_bit_expr_FU_9_i0_fu_top_module_428528_428665;
  wire [7:0] out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0;
  wire [7:0] out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1;
  
  BMEMORY_CTRLN #(.BITSIZE_in1(8),
    .PORTSIZE_in1(2),
    .BITSIZE_in2(32),
    .PORTSIZE_in2(2),
    .BITSIZE_in3(4),
    .PORTSIZE_in3(2),
    .BITSIZE_in4(1),
    .PORTSIZE_in4(2),
    .BITSIZE_sel_LOAD(1),
    .PORTSIZE_sel_LOAD(2),
    .BITSIZE_sel_STORE(1),
    .PORTSIZE_sel_STORE(2),
    .BITSIZE_out1(1),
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
    .BITSIZE_M_Rdata_ram(8),
    .PORTSIZE_M_Rdata_ram(2),
    .BITSIZE_Min_Wdata_ram(8),
    .PORTSIZE_Min_Wdata_ram(2),
    .BITSIZE_Mout_Wdata_ram(8),
    .PORTSIZE_Mout_Wdata_ram(2),
    .BITSIZE_Min_data_ram_size(4),
    .PORTSIZE_Min_data_ram_size(2),
    .BITSIZE_Mout_data_ram_size(4),
    .PORTSIZE_Mout_data_ram_size(2)) BMEMORY_CTRLN_37_i0 (.out1({null_out_signal_BMEMORY_CTRLN_37_i0_out1_1,
      null_out_signal_BMEMORY_CTRLN_37_i0_out1_0}),
    .Mout_oe_ram(Mout_oe_ram),
    .Mout_we_ram(Mout_we_ram),
    .Mout_addr_ram(Mout_addr_ram),
    .Mout_Wdata_ram(Mout_Wdata_ram),
    .Mout_data_ram_size(Mout_data_ram_size),
    .clock(clock),
    .in1({8'b00000000,
      out_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0}),
    .in2({32'b00000000000000000000000000000000,
      out_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0}),
    .in3({4'b0000,
      out_conv_out_const_1_5_4}),
    .in4({1'b0,
      out_const_2}),
    .sel_LOAD({1'b0,
      fuselector_BMEMORY_CTRLN_37_i0_LOAD}),
    .sel_STORE({1'b0,
      fuselector_BMEMORY_CTRLN_37_i0_STORE}),
    .Min_oe_ram(Min_oe_ram),
    .Min_we_ram(Min_we_ram),
    .Min_addr_ram(Min_addr_ram),
    .M_Rdata_ram(M_Rdata_ram),
    .Min_Wdata_ram(Min_Wdata_ram),
    .Min_data_ram_size(Min_data_ram_size),
    .M_DataRdy(M_DataRdy));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_0_BMEMORY_CTRLN_37_i0_0_0_0 (.out1(out_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0),
    .sel(selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in2(out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_1_BMEMORY_CTRLN_37_i0_1_0_0 (.out1(out_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0),
    .sel(selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0),
    .in1(in_port_keep_driving),
    .in2(in_port_shut_off_computer));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_0 (.out1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in1(out_conv_out_UUdata_converter_FU_13_i0_fu_top_module_428528_428560_1_8));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_1 (.out1(out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1),
    .in1(out_conv_out_reg_0_reg_0_1_8));
  constant_value #(.BITSIZE_out1(1),
    .value(1'b0)) const_0 (.out1(out_const_0));
  constant_value #(.BITSIZE_out1(5),
    .value(5'b01000)) const_1 (.out1(out_const_1));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b111)) const_10 (.out1(out_const_10));
  constant_value #(.BITSIZE_out1(8),
    .value(8'b11101111)) const_11 (.out1(out_const_11));
  constant_value #(.BITSIZE_out1(1),
    .value(1'b1)) const_2 (.out1(out_const_2));
  constant_value #(.BITSIZE_out1(2),
    .value(2'b10)) const_3 (.out1(out_const_3));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b100)) const_4 (.out1(out_const_4));
  constant_value #(.BITSIZE_out1(17),
    .value(17'b10000000000000000)) const_5 (.out1(out_const_5));
  constant_value #(.BITSIZE_out1(49),
    .value(49'b1000000000000000000000000000000000000000000000000)) const_6 (.out1(out_const_6));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b101)) const_7 (.out1(out_const_7));
  constant_value #(.BITSIZE_out1(2),
    .value(2'b11)) const_8 (.out1(out_const_8));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b110)) const_9 (.out1(out_const_9));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(8)) conv_out_UUdata_converter_FU_13_i0_fu_top_module_428528_428560_1_8 (.out1(out_conv_out_UUdata_converter_FU_13_i0_fu_top_module_428528_428560_1_8),
    .in1(out_UUdata_converter_FU_13_i0_fu_top_module_428528_428560));
  UUdata_converter_FU #(.BITSIZE_in1(5),
    .BITSIZE_out1(4)) conv_out_const_1_5_4 (.out1(out_conv_out_const_1_5_4),
    .in1(out_const_1));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(8)) conv_out_reg_0_reg_0_1_8 (.out1(out_conv_out_reg_0_reg_0_1_8),
    .in1(out_reg_0_reg_0));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428559 (.out1(out_UUdata_converter_FU_12_i0_fu_top_module_428528_428559),
    .in1(out_lut_expr_FU_11_i0_fu_top_module_428528_428618));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428560 (.out1(out_UUdata_converter_FU_13_i0_fu_top_module_428528_428560),
    .in1(out_UUdata_converter_FU_12_i0_fu_top_module_428528_428559));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428563 (.out1(out_UUdata_converter_FU_34_i0_fu_top_module_428528_428563),
    .in1(out_lut_expr_FU_33_i0_fu_top_module_428528_428621));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428564 (.out1(out_UUdata_converter_FU_35_i0_fu_top_module_428528_428564),
    .in1(out_UUdata_converter_FU_34_i0_fu_top_module_428528_428563));
  lut_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(1)) fu_top_module_428528_428618 (.out1(out_lut_expr_FU_11_i0_fu_top_module_428528_428618),
    .in1(out_const_11),
    .in2(out_ui_extract_bit_expr_FU_6_i0_fu_top_module_428528_428653),
    .in3(out_ui_extract_bit_expr_FU_7_i0_fu_top_module_428528_428657),
    .in4(out_lut_expr_FU_10_i0_fu_top_module_428528_428754),
    .in5(1'b0),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(17),
    .BITSIZE_out1(1)) fu_top_module_428528_428621 (.out1(out_lut_expr_FU_33_i0_fu_top_module_428528_428621),
    .in1(out_const_5),
    .in2(out_ui_extract_bit_expr_FU_22_i0_fu_top_module_428528_428726),
    .in3(out_ui_extract_bit_expr_FU_23_i0_fu_top_module_428528_428729),
    .in4(out_ui_extract_bit_expr_FU_24_i0_fu_top_module_428528_428733),
    .in5(out_ui_extract_bit_expr_FU_25_i0_fu_top_module_428528_428736),
    .in6(out_lut_expr_FU_32_i0_fu_top_module_428528_428766),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428528_428634 (.out1(out_ui_extract_bit_expr_FU_2_i0_fu_top_module_428528_428634),
    .in1(in_port_cpu_overheated),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428528_428637 (.out1(out_ui_extract_bit_expr_FU_3_i0_fu_top_module_428528_428637),
    .in1(in_port_cpu_overheated),
    .in2(out_const_2));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428528_428641 (.out1(out_ui_extract_bit_expr_FU_4_i0_fu_top_module_428528_428641),
    .in1(in_port_cpu_overheated),
    .in2(out_const_3));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428528_428645 (.out1(out_ui_extract_bit_expr_FU_5_i0_fu_top_module_428528_428645),
    .in1(in_port_cpu_overheated),
    .in2(out_const_8));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428653 (.out1(out_ui_extract_bit_expr_FU_6_i0_fu_top_module_428528_428653),
    .in1(in_port_cpu_overheated),
    .in2(out_const_4));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428657 (.out1(out_ui_extract_bit_expr_FU_7_i0_fu_top_module_428528_428657),
    .in1(in_port_cpu_overheated),
    .in2(out_const_7));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428661 (.out1(out_ui_extract_bit_expr_FU_8_i0_fu_top_module_428528_428661),
    .in1(in_port_cpu_overheated),
    .in2(out_const_9));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428665 (.out1(out_ui_extract_bit_expr_FU_9_i0_fu_top_module_428528_428665),
    .in1(in_port_cpu_overheated),
    .in2(out_const_10));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428528_428698 (.out1(out_ui_extract_bit_expr_FU_14_i0_fu_top_module_428528_428698),
    .in1(in_port_gas_tank_empty),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428528_428701 (.out1(out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428528_428701),
    .in1(in_port_arrived),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428528_428705 (.out1(out_ui_extract_bit_expr_FU_16_i0_fu_top_module_428528_428705),
    .in1(in_port_gas_tank_empty),
    .in2(out_const_2));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428528_428708 (.out1(out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428528_428708),
    .in1(in_port_arrived),
    .in2(out_const_2));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428528_428712 (.out1(out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428528_428712),
    .in1(in_port_gas_tank_empty),
    .in2(out_const_3));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428528_428715 (.out1(out_ui_extract_bit_expr_FU_19_i0_fu_top_module_428528_428715),
    .in1(in_port_arrived),
    .in2(out_const_3));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428528_428719 (.out1(out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428528_428719),
    .in1(in_port_gas_tank_empty),
    .in2(out_const_8));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428528_428722 (.out1(out_ui_extract_bit_expr_FU_21_i0_fu_top_module_428528_428722),
    .in1(in_port_arrived),
    .in2(out_const_8));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428726 (.out1(out_ui_extract_bit_expr_FU_22_i0_fu_top_module_428528_428726),
    .in1(in_port_gas_tank_empty),
    .in2(out_const_4));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428729 (.out1(out_ui_extract_bit_expr_FU_23_i0_fu_top_module_428528_428729),
    .in1(in_port_arrived),
    .in2(out_const_4));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428733 (.out1(out_ui_extract_bit_expr_FU_24_i0_fu_top_module_428528_428733),
    .in1(in_port_gas_tank_empty),
    .in2(out_const_7));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428736 (.out1(out_ui_extract_bit_expr_FU_25_i0_fu_top_module_428528_428736),
    .in1(in_port_arrived),
    .in2(out_const_7));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428740 (.out1(out_ui_extract_bit_expr_FU_26_i0_fu_top_module_428528_428740),
    .in1(in_port_gas_tank_empty),
    .in2(out_const_9));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428743 (.out1(out_ui_extract_bit_expr_FU_27_i0_fu_top_module_428528_428743),
    .in1(in_port_arrived),
    .in2(out_const_9));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428747 (.out1(out_ui_extract_bit_expr_FU_28_i0_fu_top_module_428528_428747),
    .in1(in_port_gas_tank_empty),
    .in2(out_const_10));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_428750 (.out1(out_ui_extract_bit_expr_FU_29_i0_fu_top_module_428528_428750),
    .in1(in_port_arrived),
    .in2(out_const_10));
  lut_expr_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428754 (.out1(out_lut_expr_FU_10_i0_fu_top_module_428528_428754),
    .in1(out_const_2),
    .in2(out_ui_extract_bit_expr_FU_2_i0_fu_top_module_428528_428634),
    .in3(out_ui_extract_bit_expr_FU_3_i0_fu_top_module_428528_428637),
    .in4(out_ui_extract_bit_expr_FU_4_i0_fu_top_module_428528_428641),
    .in5(out_ui_extract_bit_expr_FU_5_i0_fu_top_module_428528_428645),
    .in6(out_ui_extract_bit_expr_FU_8_i0_fu_top_module_428528_428661),
    .in7(out_ui_extract_bit_expr_FU_9_i0_fu_top_module_428528_428665),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428759 (.out1(out_lut_expr_FU_30_i0_fu_top_module_428528_428759),
    .in1(out_const_2),
    .in2(out_ui_extract_bit_expr_FU_26_i0_fu_top_module_428528_428740),
    .in3(out_ui_extract_bit_expr_FU_27_i0_fu_top_module_428528_428743),
    .in4(1'b0),
    .in5(1'b0),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428762 (.out1(out_lut_expr_FU_31_i0_fu_top_module_428528_428762),
    .in1(out_const_2),
    .in2(out_ui_extract_bit_expr_FU_16_i0_fu_top_module_428528_428705),
    .in3(out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428528_428708),
    .in4(out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428528_428712),
    .in5(out_ui_extract_bit_expr_FU_19_i0_fu_top_module_428528_428715),
    .in6(out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428528_428719),
    .in7(out_ui_extract_bit_expr_FU_21_i0_fu_top_module_428528_428722),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(49),
    .BITSIZE_out1(1)) fu_top_module_428528_428766 (.out1(out_lut_expr_FU_32_i0_fu_top_module_428528_428766),
    .in1(out_const_6),
    .in2(out_ui_extract_bit_expr_FU_14_i0_fu_top_module_428528_428698),
    .in3(out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428528_428701),
    .in4(out_ui_extract_bit_expr_FU_28_i0_fu_top_module_428528_428747),
    .in5(out_ui_extract_bit_expr_FU_29_i0_fu_top_module_428528_428750),
    .in6(out_lut_expr_FU_30_i0_fu_top_module_428528_428759),
    .in7(out_lut_expr_FU_31_i0_fu_top_module_428528_428762),
    .in8(1'b0),
    .in9(1'b0));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_0 (.out1(out_reg_0_reg_0),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_35_i0_fu_top_module_428528_428564),
    .wenable(wrenable_reg_0));

endmodule

// FSM based controller description for top_module
// This component has been derived from the input source code and so it does not fall under the copyright of PandA framework, but it follows the input source code copyright, and may be aggregated with components of the BAMBU/PANDA IP LIBRARY.
// Author(s): Component automatically generated by bambu
// License: THIS COMPONENT IS PROVIDED "AS IS" AND WITHOUT ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, WITHOUT LIMITATION, THE IMPLIED WARRANTIES OF MERCHANTIBILITY AND FITNESS FOR A PARTICULAR PURPOSE.
`timescale 1ns / 1ps
module controller_top_module(done_port,
  fuselector_BMEMORY_CTRLN_37_i0_LOAD,
  fuselector_BMEMORY_CTRLN_37_i0_STORE,
  selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0,
  selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0,
  wrenable_reg_0,
  clock,
  reset,
  start_port);
  // IN
  input clock;
  input reset;
  input start_port;
  // OUT
  output done_port;
  output fuselector_BMEMORY_CTRLN_37_i0_LOAD;
  output fuselector_BMEMORY_CTRLN_37_i0_STORE;
  output selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0;
  output selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0;
  output wrenable_reg_0;
  parameter [2:0] S_0 = 3'b001,
    S_1 = 3'b010,
    S_2 = 3'b100;
  reg [2:0] _present_state=S_0, _next_state;
  reg done_port;
  reg fuselector_BMEMORY_CTRLN_37_i0_LOAD;
  reg fuselector_BMEMORY_CTRLN_37_i0_STORE;
  reg selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0;
  reg selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0;
  reg wrenable_reg_0;
  
  always @(posedge clock)
    if (reset == 1'b0) _present_state <= S_0;
    else _present_state <= _next_state;
  
  always @(*)
  begin
    done_port = 1'b0;
    fuselector_BMEMORY_CTRLN_37_i0_LOAD = 1'b0;
    fuselector_BMEMORY_CTRLN_37_i0_STORE = 1'b0;
    selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0 = 1'b0;
    selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0 = 1'b0;
    wrenable_reg_0 = 1'b0;
    case (_present_state)
      S_0 :
        if(start_port == 1'b1)
        begin
          fuselector_BMEMORY_CTRLN_37_i0_STORE = 1'b1;
          selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0 = 1'b1;
          wrenable_reg_0 = 1'b1;
          _next_state = S_1;
        end
        else
        begin
          _next_state = S_0;
        end
      S_1 :
        begin
          fuselector_BMEMORY_CTRLN_37_i0_STORE = 1'b1;
          selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0 = 1'b1;
          _next_state = S_2;
          done_port = 1'b1;
        end
      S_2 :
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
  cpu_overheated,
  shut_off_computer,
  arrived,
  gas_tank_empty,
  keep_driving,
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
  input [7:0] cpu_overheated;
  input [31:0] shut_off_computer;
  input [7:0] arrived;
  input [7:0] gas_tank_empty;
  input [31:0] keep_driving;
  input [15:0] M_Rdata_ram;
  input [1:0] M_DataRdy;
  input [1:0] Min_oe_ram;
  input [1:0] Min_we_ram;
  input [63:0] Min_addr_ram;
  input [15:0] Min_Wdata_ram;
  input [7:0] Min_data_ram_size;
  // OUT
  output done_port;
  output [1:0] Mout_oe_ram;
  output [1:0] Mout_we_ram;
  output [63:0] Mout_addr_ram;
  output [15:0] Mout_Wdata_ram;
  output [7:0] Mout_data_ram_size;
  // Component and signal declarations
  wire done_delayed_REG_signal_in;
  wire done_delayed_REG_signal_out;
  wire fuselector_BMEMORY_CTRLN_37_i0_LOAD;
  wire fuselector_BMEMORY_CTRLN_37_i0_STORE;
  wire selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0;
  wire selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0;
  wire wrenable_reg_0;
  
  controller_top_module Controller_i (.done_port(done_delayed_REG_signal_in),
    .fuselector_BMEMORY_CTRLN_37_i0_LOAD(fuselector_BMEMORY_CTRLN_37_i0_LOAD),
    .fuselector_BMEMORY_CTRLN_37_i0_STORE(fuselector_BMEMORY_CTRLN_37_i0_STORE),
    .selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0(selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0),
    .selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0(selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0),
    .wrenable_reg_0(wrenable_reg_0),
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
    .in_port_cpu_overheated(cpu_overheated),
    .in_port_shut_off_computer(shut_off_computer),
    .in_port_arrived(arrived),
    .in_port_gas_tank_empty(gas_tank_empty),
    .in_port_keep_driving(keep_driving),
    .M_Rdata_ram(M_Rdata_ram),
    .M_DataRdy(M_DataRdy),
    .Min_oe_ram(Min_oe_ram),
    .Min_we_ram(Min_we_ram),
    .Min_addr_ram(Min_addr_ram),
    .Min_Wdata_ram(Min_Wdata_ram),
    .Min_data_ram_size(Min_data_ram_size),
    .fuselector_BMEMORY_CTRLN_37_i0_LOAD(fuselector_BMEMORY_CTRLN_37_i0_LOAD),
    .fuselector_BMEMORY_CTRLN_37_i0_STORE(fuselector_BMEMORY_CTRLN_37_i0_STORE),
    .selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0(selector_MUX_0_BMEMORY_CTRLN_37_i0_0_0_0),
    .selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0(selector_MUX_1_BMEMORY_CTRLN_37_i0_1_0_0),
    .wrenable_reg_0(wrenable_reg_0));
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
  cpu_overheated,
  shut_off_computer,
  arrived,
  gas_tank_empty,
  keep_driving,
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
  input [7:0] cpu_overheated;
  input [31:0] shut_off_computer;
  input [7:0] arrived;
  input [7:0] gas_tank_empty;
  input [31:0] keep_driving;
  input [15:0] M_Rdata_ram;
  input [1:0] M_DataRdy;
  // OUT
  output done_port;
  output [1:0] Mout_oe_ram;
  output [1:0] Mout_we_ram;
  output [63:0] Mout_addr_ram;
  output [15:0] Mout_Wdata_ram;
  output [7:0] Mout_data_ram_size;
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
    .cpu_overheated(cpu_overheated),
    .shut_off_computer(shut_off_computer),
    .arrived(arrived),
    .gas_tank_empty(gas_tank_empty),
    .keep_driving(keep_driving),
    .M_Rdata_ram(M_Rdata_ram),
    .M_DataRdy(M_DataRdy),
    .Min_oe_ram({1'b0,
      1'b0}),
    .Min_we_ram({1'b0,
      1'b0}),
    .Min_addr_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .Min_Wdata_ram({8'b00000000,
      8'b00000000}),
    .Min_data_ram_size({4'b0000,
      4'b0000}));

endmodule


