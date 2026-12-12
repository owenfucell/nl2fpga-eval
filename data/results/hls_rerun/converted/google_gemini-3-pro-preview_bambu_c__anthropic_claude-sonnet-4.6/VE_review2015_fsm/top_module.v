// 
// Politecnico di Milano
// Code created using PandA - Version: PandA 2024.10 - Revision c2ba6936ca2ed63137095fea0b630a1c66e20e63-main - Date 2026-03-16T04:24:28
// Bambu executed with: /tmp/.mount_bambufmJsNs/usr/bin/bambu --top-fname=top_module -Iwork/google_gemini-3-pro-preview_bambu_c__anthropic_claude-sonnet-4.6_fpga/VE_review2015_fsm/_include top.c 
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
module ARRAY_1D_STD_DISTRAM_NN_SDS(clock,
  reset,
  in1,
  in2r,
  in2w,
  in3r,
  in3w,
  in4r,
  in4w,
  out1,
  sel_LOAD,
  sel_STORE,
  S_oe_ram,
  S_we_ram,
  S_addr_ram,
  S_Wdata_ram,
  Sin_Rdata_ram,
  Sout_Rdata_ram,
  S_data_ram_size,
  Sin_DataRdy,
  Sout_DataRdy,
  proxy_in1,
  proxy_in2r,
  proxy_in2w,
  proxy_in3r,
  proxy_in3w,
  proxy_in4r,
  proxy_in4w,
  proxy_sel_LOAD,
  proxy_sel_STORE,
  proxy_out1);
  parameter BITSIZE_in1=1, PORTSIZE_in1=2,
    BITSIZE_in2r=1, PORTSIZE_in2r=2,
    BITSIZE_in2w=1, PORTSIZE_in2w=2,
    BITSIZE_in3r=1, PORTSIZE_in3r=2,
    BITSIZE_in3w=1, PORTSIZE_in3w=2,
    BITSIZE_in4r=1, PORTSIZE_in4r=2,
    BITSIZE_in4w=1, PORTSIZE_in4w=2,
    BITSIZE_sel_LOAD=1, PORTSIZE_sel_LOAD=2,
    BITSIZE_sel_STORE=1, PORTSIZE_sel_STORE=2,
    BITSIZE_S_oe_ram=1, PORTSIZE_S_oe_ram=2,
    BITSIZE_S_we_ram=1, PORTSIZE_S_we_ram=2,
    BITSIZE_out1=1, PORTSIZE_out1=2,
    BITSIZE_S_addr_ram=1, PORTSIZE_S_addr_ram=2,
    BITSIZE_S_Wdata_ram=8, PORTSIZE_S_Wdata_ram=2,
    BITSIZE_Sin_Rdata_ram=8, PORTSIZE_Sin_Rdata_ram=2,
    BITSIZE_Sout_Rdata_ram=8, PORTSIZE_Sout_Rdata_ram=2,
    BITSIZE_S_data_ram_size=1, PORTSIZE_S_data_ram_size=2,
    BITSIZE_Sin_DataRdy=1, PORTSIZE_Sin_DataRdy=2,
    BITSIZE_Sout_DataRdy=1, PORTSIZE_Sout_DataRdy=2,
    MEMORY_INIT_file="array.mem",
    n_elements=1,
    data_size=32,
    address_space_begin=0,
    address_space_rangesize=4,
    BUS_PIPELINED=1,
    PRIVATE_MEMORY=0,
    READ_ONLY_MEMORY=0,
    USE_SPARSE_MEMORY=1,
    ALIGNMENT=32,
    BITSIZE_proxy_in1=1, PORTSIZE_proxy_in1=2,
    BITSIZE_proxy_in2r=1, PORTSIZE_proxy_in2r=2,
    BITSIZE_proxy_in2w=1, PORTSIZE_proxy_in2w=2,
    BITSIZE_proxy_in3r=1, PORTSIZE_proxy_in3r=2,
    BITSIZE_proxy_in3w=1, PORTSIZE_proxy_in3w=2,
    BITSIZE_proxy_in4r=1, PORTSIZE_proxy_in4r=2,
    BITSIZE_proxy_in4w=1, PORTSIZE_proxy_in4w=2,
    BITSIZE_proxy_sel_LOAD=1, PORTSIZE_proxy_sel_LOAD=2,
    BITSIZE_proxy_sel_STORE=1, PORTSIZE_proxy_sel_STORE=2,
    BITSIZE_proxy_out1=1, PORTSIZE_proxy_out1=2;
  // IN
  input clock;
  input reset;
  input [(PORTSIZE_in1*BITSIZE_in1)+(-1):0] in1;
  input [(PORTSIZE_in2r*BITSIZE_in2r)+(-1):0] in2r;
  input [(PORTSIZE_in2w*BITSIZE_in2w)+(-1):0] in2w;
  input [(PORTSIZE_in3r*BITSIZE_in3r)+(-1):0] in3r;
  input [(PORTSIZE_in3w*BITSIZE_in3w)+(-1):0] in3w;
  input [PORTSIZE_in4r-1:0] in4r;
  input [PORTSIZE_in4w-1:0] in4w;
  input [PORTSIZE_sel_LOAD-1:0] sel_LOAD;
  input [PORTSIZE_sel_STORE-1:0] sel_STORE;
  input [PORTSIZE_S_oe_ram-1:0] S_oe_ram;
  input [PORTSIZE_S_we_ram-1:0] S_we_ram;
  input [(PORTSIZE_S_addr_ram*BITSIZE_S_addr_ram)+(-1):0] S_addr_ram;
  input [(PORTSIZE_S_Wdata_ram*BITSIZE_S_Wdata_ram)+(-1):0] S_Wdata_ram;
  input [(PORTSIZE_Sin_Rdata_ram*BITSIZE_Sin_Rdata_ram)+(-1):0] Sin_Rdata_ram;
  input [(PORTSIZE_S_data_ram_size*BITSIZE_S_data_ram_size)+(-1):0] S_data_ram_size;
  input [PORTSIZE_Sin_DataRdy-1:0] Sin_DataRdy;
  input [(PORTSIZE_proxy_in1*BITSIZE_proxy_in1)+(-1):0] proxy_in1;
  input [(PORTSIZE_proxy_in2r*BITSIZE_proxy_in2r)+(-1):0] proxy_in2r;
  input [(PORTSIZE_proxy_in2w*BITSIZE_proxy_in2w)+(-1):0] proxy_in2w;
  input [(PORTSIZE_proxy_in3r*BITSIZE_proxy_in3r)+(-1):0] proxy_in3r;
  input [(PORTSIZE_proxy_in3w*BITSIZE_proxy_in3w)+(-1):0] proxy_in3w;
  input [(PORTSIZE_proxy_in4r*BITSIZE_proxy_in4r)+(-1):0] proxy_in4r;
  input [(PORTSIZE_proxy_in4w*BITSIZE_proxy_in4w)+(-1):0] proxy_in4w;
  input [PORTSIZE_proxy_sel_LOAD-1:0] proxy_sel_LOAD;
  input [PORTSIZE_proxy_sel_STORE-1:0] proxy_sel_STORE;
  // OUT
  output [(PORTSIZE_out1*BITSIZE_out1)+(-1):0] out1;
  output [(PORTSIZE_Sout_Rdata_ram*BITSIZE_Sout_Rdata_ram)+(-1):0] Sout_Rdata_ram;
  output [PORTSIZE_Sout_DataRdy-1:0] Sout_DataRdy;
  output [(PORTSIZE_proxy_out1*BITSIZE_proxy_out1)+(-1):0] proxy_out1;
  
  `ifndef _SIM_HAVE_CLOG2
      function integer log2;
        input integer value;
        integer temp_value;
        begin
        temp_value = value-1;
        for (log2=0; temp_value>0; log2=log2+1)
          temp_value = temp_value>>1;
        end
      endfunction
  `endif
  parameter n_byte_on_databus = ALIGNMENT/8;
  parameter nbit_addr_r = BITSIZE_in2r > BITSIZE_proxy_in2r ? BITSIZE_in2r : BITSIZE_proxy_in2r;
  parameter nbit_addr_w = BITSIZE_in2w > BITSIZE_proxy_in2w ? BITSIZE_in2w : BITSIZE_proxy_in2w;
  `ifdef _SIM_HAVE_CLOG2
    localparam nbit_read_addr = n_elements == 1 ? 1 : $clog2(n_elements);
    localparam nbits_byte_offset = n_byte_on_databus<=1 ? 0 : $clog2(n_byte_on_databus);
  `else
    localparam nbit_read_addr = n_elements == 1 ? 1 : log2(n_elements);
    localparam nbits_byte_offset = n_byte_on_databus<=1 ? 0 : log2(n_byte_on_databus);
  `endif
  parameter max_n_writes = PORTSIZE_sel_STORE;
  parameter max_n_reads = PORTSIZE_sel_LOAD;
  
  wire [max_n_writes-1:0] bram_write;
  
  wire [nbit_read_addr*max_n_reads-1:0] memory_addr_a_r;
  wire [nbit_read_addr*max_n_writes-1:0] memory_addr_a_w;
  
  wire [data_size*max_n_writes-1:0] din_value_aggregated;
  wire [data_size*max_n_reads-1:0] dout_a;
  wire [nbit_addr_r*max_n_reads-1:0] tmp_addr_r;
  wire [nbit_addr_w*max_n_writes-1:0] tmp_addr_w;
  wire [nbit_addr_r*max_n_reads-1:0] relative_addr_r;
  wire [nbit_addr_w*max_n_writes-1:0] relative_addr_w;
  integer index2;
  
  reg [data_size-1:0] memory [0:n_elements-1] /* synthesis syn_ramstyle = "no_rw_check" */;
  
  initial
  begin
    $readmemb(MEMORY_INIT_file,memory,0,n_elements-1);
  end
  
  generate
  genvar ind2_r;
  for (ind2_r=0; ind2_r<max_n_reads; ind2_r=ind2_r+1)
    begin : Lind2_r
      assign tmp_addr_r[(ind2_r+1)*nbit_addr_r-1:ind2_r*nbit_addr_r] = (proxy_sel_LOAD[ind2_r] && proxy_in4r[ind2_r]) ? proxy_in2r[(ind2_r+1)*BITSIZE_proxy_in2r-1:ind2_r*BITSIZE_proxy_in2r] : in2r[(ind2_r+1)*BITSIZE_in2r-1:ind2_r*BITSIZE_in2r];
    end
  endgenerate
  
  generate
  genvar ind2_w;
  for (ind2_w=0; ind2_w<max_n_writes; ind2_w=ind2_w+1)
    begin : Lind2_w
      assign tmp_addr_w[(ind2_w+1)*nbit_addr_w-1:ind2_w*nbit_addr_w] = (proxy_sel_STORE[ind2_w] && proxy_in4w[ind2_w]) ? proxy_in2w[(ind2_w+1)*BITSIZE_proxy_in2w-1:ind2_w*BITSIZE_proxy_in2w] : in2w[(ind2_w+1)*BITSIZE_in2w-1:ind2_w*BITSIZE_in2w];
    end
  endgenerate
  
  generate
  genvar i6_r;
    for (i6_r=0; i6_r<max_n_reads; i6_r=i6_r+1)
    begin : L6_r
      if(USE_SPARSE_MEMORY==1)
        assign relative_addr_r[(i6_r+1)*nbit_addr_r-1:i6_r*nbit_addr_r] = tmp_addr_r[(i6_r+1)*nbit_addr_r-1:i6_r*nbit_addr_r];
      else
        assign relative_addr_r[(i6_r+1)*nbit_addr_r-1:i6_r*nbit_addr_r] = tmp_addr_r[(i6_r+1)*nbit_addr_r-1:i6_r*nbit_addr_r]-address_space_begin;
    end
  endgenerate
  
  generate
  genvar i6_w;
    for (i6_w=0; i6_w<max_n_writes; i6_w=i6_w+1)
    begin : L6_w
      if(USE_SPARSE_MEMORY==1)
        assign relative_addr_w[(i6_w+1)*nbit_addr_w-1:i6_w*nbit_addr_w] = tmp_addr_w[(i6_w+1)*nbit_addr_w-1:i6_w*nbit_addr_w];
      else
        assign relative_addr_w[(i6_w+1)*nbit_addr_w-1:i6_w*nbit_addr_w] = tmp_addr_w[(i6_w+1)*nbit_addr_w-1:i6_w*nbit_addr_w]-address_space_begin;
    end
  endgenerate
  
  generate
  genvar i7_r;
    for (i7_r=0; i7_r<max_n_reads; i7_r=i7_r+1)
    begin : L7_A_r
      if (n_elements==1)
        assign memory_addr_a_r[(i7_r+1)*nbit_read_addr-1:i7_r*nbit_read_addr] = {nbit_read_addr{1'b0}};
      else
        assign memory_addr_a_r[(i7_r+1)*nbit_read_addr-1:i7_r*nbit_read_addr] = relative_addr_r[nbit_read_addr+nbits_byte_offset-1+i7_r*nbit_addr_r:nbits_byte_offset+i7_r*nbit_addr_r];
    end
  endgenerate
  
  generate
  genvar i7_w;
    for (i7_w=0; i7_w<max_n_writes; i7_w=i7_w+1)
    begin : L7_A_w
      if (n_elements==1)
        assign memory_addr_a_w[(i7_w+1)*nbit_read_addr-1:i7_w*nbit_read_addr] = {nbit_read_addr{1'b0}};
      else
        assign memory_addr_a_w[(i7_w+1)*nbit_read_addr-1:i7_w*nbit_read_addr] = relative_addr_w[nbit_read_addr+nbits_byte_offset-1+i7_w*nbit_addr_w:nbits_byte_offset+i7_w*nbit_addr_w];
    end
  endgenerate
  
  generate
  genvar i14;
    for (i14=0; i14<max_n_writes; i14=i14+1)
    begin : L14
      assign din_value_aggregated[(i14+1)*data_size-1:i14*data_size] = (proxy_sel_STORE[i14] && proxy_in4w[i14]) ? proxy_in1[(i14+1)*BITSIZE_proxy_in1-1:i14*BITSIZE_proxy_in1] : in1[(i14+1)*BITSIZE_in1-1:i14*BITSIZE_in1];
    end
  endgenerate
  
  generate
  genvar i11;
    for (i11=0; i11<max_n_reads; i11=i11+1)
    begin : asynchronous_read
      assign dout_a[data_size*i11+:data_size] = memory[memory_addr_a_r[nbit_read_addr*i11+:nbit_read_addr]];
    end
  endgenerate
  
  generate if(READ_ONLY_MEMORY==0)
    always @(posedge clock)
    begin
      for (index2=0; index2<max_n_writes; index2=index2+1)
      begin
        if(bram_write[index2])
          memory[memory_addr_a_w[nbit_read_addr*index2+:nbit_read_addr]] <= din_value_aggregated[data_size*index2+:data_size];
      end
    end
  endgenerate
  
  generate
  genvar i21;
    for (i21=0; i21<max_n_writes; i21=i21+1)
    begin : L21
        assign bram_write[i21] = (sel_STORE[i21] && in4w[i21]) || (proxy_sel_STORE[i21] && proxy_in4w[i21]);
    end
  endgenerate
  
  generate
  genvar i20;
    for (i20=0; i20<max_n_reads; i20=i20+1)
    begin : L20
      assign out1[(i20+1)*BITSIZE_out1-1:i20*BITSIZE_out1] = dout_a[(i20+1)*data_size-1:i20*data_size];
      assign proxy_out1[(i20+1)*BITSIZE_proxy_out1-1:i20*BITSIZE_proxy_out1] = dout_a[(i20+1)*data_size-1:i20*data_size];
    end
  endgenerate
  assign Sout_Rdata_ram =Sin_Rdata_ram;
  assign Sout_DataRdy = Sin_DataRdy;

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
module read_cond_FU(in1,
  out1);
  parameter BITSIZE_in1=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  // OUT
  output out1;
  assign out1 = in1 != {BITSIZE_in1{1'b0}};
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module addr_expr_FU(in1,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_out1=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  assign out1 = in1;
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module multi_read_cond_FU(in1,
  out1);
  parameter BITSIZE_in1=1, PORTSIZE_in1=2,
    BITSIZE_out1=1;
  // IN
  input [(PORTSIZE_in1*BITSIZE_in1)+(-1):0] in1;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  assign out1 = in1;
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
module ui_lshift_expr_FU(in1,
  in2,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1,
    BITSIZE_out1=1,
    PRECISION=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  `ifndef _SIM_HAVE_CLOG2
    function integer log2;
       input integer value;
       integer temp_value;
      begin
        temp_value = value-1;
        for (log2=0; temp_value>0; log2=log2+1)
          temp_value = temp_value>>1;
      end
    endfunction
  `endif
  `ifdef _SIM_HAVE_CLOG2
    localparam arg2_bitsize = $clog2(PRECISION);
  `else
    localparam arg2_bitsize = log2(PRECISION);
  `endif
  generate
    if(BITSIZE_in2 > arg2_bitsize)
      assign out1 = in1 << in2[arg2_bitsize-1:0];
    else
      assign out1 = in1 << in2;
  endgenerate
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module ui_plus_expr_FU(in1,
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
  assign out1 = in1 + in2;
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module ui_rshift_expr_FU(in1,
  in2,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1,
    BITSIZE_out1=1,
    PRECISION=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  `ifndef _SIM_HAVE_CLOG2
    function integer log2;
       input integer value;
       integer temp_value;
      begin
        temp_value = value-1;
        for (log2=0; temp_value>0; log2=log2+1)
          temp_value = temp_value>>1;
      end
    endfunction
  `endif
  `ifdef _SIM_HAVE_CLOG2
    localparam arg2_bitsize = $clog2(PRECISION);
  `else
    localparam arg2_bitsize = log2(PRECISION);
  `endif
  generate
    if(BITSIZE_in2 > arg2_bitsize)
      assign out1 = in1 >> (in2[arg2_bitsize-1:0]);
    else
      assign out1 = in1 >> in2;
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
  in_port_data,
  in_port_shift_ena,
  in_port_counting,
  in_port_done_counting,
  in_port_done,
  in_port_ack,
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
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE,
  fuselector_BMEMORY_CTRLN_67_i0_LOAD,
  fuselector_BMEMORY_CTRLN_67_i0_STORE,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0,
  selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0,
  selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0,
  selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0,
  selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1,
  selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0,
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
  OUT_CONDITION_top_module_428532_428602,
  OUT_CONDITION_top_module_428532_428638,
  OUT_CONDITION_top_module_428532_428658,
  OUT_CONDITION_top_module_428532_428669,
  OUT_MULTIIF_top_module_428532_428733);
  parameter MEM_var_428592_428532=1024,
    MEM_var_428607_428532=1024,
    MEM_var_428645_428532=1024;
  // IN
  input clock;
  input reset;
  input [7:0] in_port_data;
  input [31:0] in_port_shift_ena;
  input [31:0] in_port_counting;
  input [7:0] in_port_done_counting;
  input [31:0] in_port_done;
  input [7:0] in_port_ack;
  input [15:0] M_Rdata_ram;
  input [1:0] M_DataRdy;
  input [1:0] Min_oe_ram;
  input [1:0] Min_we_ram;
  input [63:0] Min_addr_ram;
  input [15:0] Min_Wdata_ram;
  input [7:0] Min_data_ram_size;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE;
  input fuselector_BMEMORY_CTRLN_67_i0_LOAD;
  input fuselector_BMEMORY_CTRLN_67_i0_STORE;
  input selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0;
  input selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1;
  input selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0;
  input selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0;
  input selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0;
  input selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0;
  input selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1;
  input selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0;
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
  output [15:0] Mout_Wdata_ram;
  output [7:0] Mout_data_ram_size;
  output OUT_CONDITION_top_module_428532_428602;
  output OUT_CONDITION_top_module_428532_428638;
  output OUT_CONDITION_top_module_428532_428658;
  output OUT_CONDITION_top_module_428532_428669;
  output [3:0] OUT_MULTIIF_top_module_428532_428733;
  // Component and signal declarations
  wire null_out_signal_BMEMORY_CTRLN_67_i0_out1_0;
  wire null_out_signal_BMEMORY_CTRLN_67_i0_out1_1;
  wire null_out_signal_array_428592_0_Sout_DataRdy_0;
  wire null_out_signal_array_428592_0_Sout_DataRdy_1;
  wire [7:0] null_out_signal_array_428592_0_Sout_Rdata_ram_0;
  wire [7:0] null_out_signal_array_428592_0_Sout_Rdata_ram_1;
  wire [7:0] null_out_signal_array_428592_0_out1_1;
  wire [7:0] null_out_signal_array_428592_0_proxy_out1_0;
  wire [7:0] null_out_signal_array_428592_0_proxy_out1_1;
  wire null_out_signal_array_428607_0_Sout_DataRdy_0;
  wire null_out_signal_array_428607_0_Sout_DataRdy_1;
  wire [7:0] null_out_signal_array_428607_0_Sout_Rdata_ram_0;
  wire [7:0] null_out_signal_array_428607_0_Sout_Rdata_ram_1;
  wire [7:0] null_out_signal_array_428607_0_out1_1;
  wire [7:0] null_out_signal_array_428607_0_proxy_out1_0;
  wire [7:0] null_out_signal_array_428607_0_proxy_out1_1;
  wire null_out_signal_array_428645_0_Sout_DataRdy_0;
  wire null_out_signal_array_428645_0_Sout_DataRdy_1;
  wire [7:0] null_out_signal_array_428645_0_Sout_Rdata_ram_0;
  wire [7:0] null_out_signal_array_428645_0_Sout_Rdata_ram_1;
  wire [7:0] null_out_signal_array_428645_0_out1_1;
  wire [7:0] null_out_signal_array_428645_0_proxy_out1_0;
  wire [7:0] null_out_signal_array_428645_0_proxy_out1_1;
  wire [7:0] out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428592_0;
  wire [7:0] out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428607_0;
  wire [7:0] out_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_array_428645_0;
  wire [7:0] out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0;
  wire [7:0] out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1;
  wire [7:0] out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0;
  wire [7:0] out_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0;
  wire [7:0] out_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0;
  wire [31:0] out_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0;
  wire [31:0] out_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1;
  wire [7:0] out_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0;
  wire out_UUdata_converter_FU_10_i0_fu_top_module_428532_428601;
  wire out_UUdata_converter_FU_22_i0_fu_top_module_428532_428637;
  wire out_UUdata_converter_FU_50_i0_fu_top_module_428532_428668;
  wire out_UUdata_converter_FU_62_i0_fu_top_module_428532_428657;
  wire out_UUdata_converter_FU_65_i0_fu_top_module_428532_428597;
  wire [31:0] out_addr_expr_FU_26_i0_fu_top_module_428532_428805;
  wire [31:0] out_addr_expr_FU_51_i0_fu_top_module_428532_428847;
  wire [31:0] out_addr_expr_FU_63_i0_fu_top_module_428532_428788;
  wire out_const_0;
  wire [7:0] out_const_1;
  wire [5:0] out_const_10;
  wire [6:0] out_const_11;
  wire [7:0] out_const_12;
  wire [14:0] out_const_13;
  wire [16:0] out_const_14;
  wire [2:0] out_const_15;
  wire [10:0] out_const_16;
  wire [10:0] out_const_17;
  wire [10:0] out_const_18;
  wire [1:0] out_const_19;
  wire [7:0] out_const_2;
  wire [2:0] out_const_20;
  wire [2:0] out_const_21;
  wire [7:0] out_const_3;
  wire [7:0] out_const_4;
  wire [4:0] out_const_5;
  wire out_const_6;
  wire [1:0] out_const_7;
  wire [2:0] out_const_8;
  wire [4:0] out_const_9;
  wire out_conv_in_port_data_8_1;
  wire [2:0] out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428607_0_8_3;
  wire [31:0] out_conv_out_const_16_11_32;
  wire [31:0] out_conv_out_const_17_11_32;
  wire [31:0] out_conv_out_const_18_11_32;
  wire [3:0] out_conv_out_const_5_5_4;
  wire [7:0] out_conv_out_reg_13_reg_13_4_8;
  wire out_lut_expr_FU_16_i0_fu_top_module_428532_428911;
  wire out_lut_expr_FU_21_i0_fu_top_module_428532_428784;
  wire out_lut_expr_FU_35_i0_fu_top_module_428532_429141;
  wire out_lut_expr_FU_36_i0_fu_top_module_428532_428742;
  wire out_lut_expr_FU_37_i0_fu_top_module_428532_428745;
  wire out_lut_expr_FU_38_i0_fu_top_module_428532_428748;
  wire out_lut_expr_FU_39_i0_fu_top_module_428532_428751;
  wire out_lut_expr_FU_48_i0_fu_top_module_428532_429151;
  wire out_lut_expr_FU_49_i0_fu_top_module_428532_428798;
  wire out_lut_expr_FU_60_i0_fu_top_module_428532_429155;
  wire out_lut_expr_FU_61_i0_fu_top_module_428532_428795;
  wire out_lut_expr_FU_9_i0_fu_top_module_428532_428767;
  wire [3:0] out_multi_read_cond_FU_66_i0_fu_top_module_428532_428733;
  wire out_read_cond_FU_11_i0_fu_top_module_428532_428602;
  wire out_read_cond_FU_23_i0_fu_top_module_428532_428638;
  wire out_read_cond_FU_24_i0_fu_top_module_428532_428658;
  wire out_read_cond_FU_25_i0_fu_top_module_428532_428669;
  wire out_reg_0_reg_0;
  wire out_reg_10_reg_10;
  wire [7:0] out_reg_11_reg_11;
  wire out_reg_12_reg_12;
  wire [3:0] out_reg_13_reg_13;
  wire out_reg_14_reg_14;
  wire out_reg_1_reg_1;
  wire out_reg_2_reg_2;
  wire out_reg_3_reg_3;
  wire out_reg_4_reg_4;
  wire out_reg_5_reg_5;
  wire out_reg_6_reg_6;
  wire [31:0] out_reg_7_reg_7;
  wire [31:0] out_reg_8_reg_8;
  wire [31:0] out_reg_9_reg_9;
  wire [2:0] out_ui_bit_and_expr_FU_8_0_8_68_i0_fu_top_module_428532_428598;
  wire [3:0] out_ui_bit_ior_expr_FU_0_8_8_69_i0_fu_top_module_428532_428599;
  wire out_ui_extract_bit_expr_FU_12_i0_fu_top_module_428532_428899;
  wire out_ui_extract_bit_expr_FU_13_i0_fu_top_module_428532_428902;
  wire out_ui_extract_bit_expr_FU_14_i0_fu_top_module_428532_428905;
  wire out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428532_428908;
  wire out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428532_428916;
  wire out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428532_428920;
  wire out_ui_extract_bit_expr_FU_19_i0_fu_top_module_428532_428924;
  wire out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428532_428928;
  wire out_ui_extract_bit_expr_FU_27_i0_fu_top_module_428532_428932;
  wire out_ui_extract_bit_expr_FU_28_i0_fu_top_module_428532_428935;
  wire out_ui_extract_bit_expr_FU_29_i0_fu_top_module_428532_428938;
  wire out_ui_extract_bit_expr_FU_30_i0_fu_top_module_428532_428941;
  wire out_ui_extract_bit_expr_FU_31_i0_fu_top_module_428532_428947;
  wire out_ui_extract_bit_expr_FU_32_i0_fu_top_module_428532_428950;
  wire out_ui_extract_bit_expr_FU_33_i0_fu_top_module_428532_428953;
  wire out_ui_extract_bit_expr_FU_34_i0_fu_top_module_428532_428956;
  wire out_ui_extract_bit_expr_FU_40_i0_fu_top_module_428532_429002;
  wire out_ui_extract_bit_expr_FU_41_i0_fu_top_module_428532_429005;
  wire out_ui_extract_bit_expr_FU_42_i0_fu_top_module_428532_429008;
  wire out_ui_extract_bit_expr_FU_43_i0_fu_top_module_428532_429011;
  wire out_ui_extract_bit_expr_FU_44_i0_fu_top_module_428532_429017;
  wire out_ui_extract_bit_expr_FU_45_i0_fu_top_module_428532_429020;
  wire out_ui_extract_bit_expr_FU_46_i0_fu_top_module_428532_429023;
  wire out_ui_extract_bit_expr_FU_47_i0_fu_top_module_428532_429026;
  wire out_ui_extract_bit_expr_FU_52_i0_fu_top_module_428532_429030;
  wire out_ui_extract_bit_expr_FU_53_i0_fu_top_module_428532_429033;
  wire out_ui_extract_bit_expr_FU_54_i0_fu_top_module_428532_429036;
  wire out_ui_extract_bit_expr_FU_55_i0_fu_top_module_428532_429039;
  wire out_ui_extract_bit_expr_FU_56_i0_fu_top_module_428532_429045;
  wire out_ui_extract_bit_expr_FU_57_i0_fu_top_module_428532_429048;
  wire out_ui_extract_bit_expr_FU_58_i0_fu_top_module_428532_429051;
  wire out_ui_extract_bit_expr_FU_59_i0_fu_top_module_428532_429054;
  wire out_ui_extract_bit_expr_FU_64_i0_fu_top_module_428532_429058;
  wire out_ui_extract_bit_expr_FU_6_i0_fu_top_module_428532_429127;
  wire out_ui_extract_bit_expr_FU_7_i0_fu_top_module_428532_429131;
  wire out_ui_extract_bit_expr_FU_8_i0_fu_top_module_428532_429135;
  wire [3:0] out_ui_lshift_expr_FU_8_0_8_70_i0_fu_top_module_428532_428596;
  wire [3:0] out_ui_lshift_expr_FU_8_0_8_71_i0_fu_top_module_428532_428872;
  wire [7:0] out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635;
  wire [2:0] out_ui_rshift_expr_FU_8_0_8_73_i0_fu_top_module_428532_428865;
  wire [7:0] out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0;
  wire [7:0] out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1;
  wire [7:0] out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_2;
  wire [7:0] out_uu_conv_conn_obj_3_UUdata_converter_FU_uu_conv_3;
  wire [7:0] out_uu_conv_conn_obj_4_UUdata_converter_FU_uu_conv_4;
  wire [7:0] out_uu_conv_conn_obj_5_UUdata_converter_FU_uu_conv_5;
  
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
    .PORTSIZE_Mout_data_ram_size(2)) BMEMORY_CTRLN_67_i0 (.out1({null_out_signal_BMEMORY_CTRLN_67_i0_out1_1,
      null_out_signal_BMEMORY_CTRLN_67_i0_out1_0}),
    .Mout_oe_ram(Mout_oe_ram),
    .Mout_we_ram(Mout_we_ram),
    .Mout_addr_ram(Mout_addr_ram),
    .Mout_Wdata_ram(Mout_Wdata_ram),
    .Mout_data_ram_size(Mout_data_ram_size),
    .clock(clock),
    .in1({8'b00000000,
      out_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0}),
    .in2({32'b00000000000000000000000000000000,
      out_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1}),
    .in3({4'b0000,
      out_conv_out_const_5_5_4}),
    .in4({1'b0,
      out_const_6}),
    .sel_LOAD({1'b0,
      fuselector_BMEMORY_CTRLN_67_i0_LOAD}),
    .sel_STORE({1'b0,
      fuselector_BMEMORY_CTRLN_67_i0_STORE}),
    .Min_oe_ram(Min_oe_ram),
    .Min_we_ram(Min_we_ram),
    .Min_addr_ram(Min_addr_ram),
    .M_Rdata_ram(M_Rdata_ram),
    .Min_Wdata_ram(Min_Wdata_ram),
    .Min_data_ram_size(Min_data_ram_size),
    .M_DataRdy(M_DataRdy));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0 (.out1(out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0),
    .sel(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in2(out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_2));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1 (.out1(out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1),
    .sel(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1),
    .in1(out_uu_conv_conn_obj_4_UUdata_converter_FU_uu_conv_4),
    .in2(out_uu_conv_conn_obj_5_UUdata_converter_FU_uu_conv_5));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0 (.out1(out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0),
    .sel(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0),
    .in1(out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0),
    .in2(out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0 (.out1(out_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0),
    .sel(selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in2(out_uu_conv_conn_obj_3_UUdata_converter_FU_uu_conv_3));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_21_BMEMORY_CTRLN_67_i0_0_0_0 (.out1(out_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0),
    .sel(selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in2(out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_2));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_22_BMEMORY_CTRLN_67_i0_1_0_0 (.out1(out_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0),
    .sel(selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0),
    .in1(in_port_counting),
    .in2(in_port_done));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_22_BMEMORY_CTRLN_67_i0_1_0_1 (.out1(out_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1),
    .sel(selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1),
    .in1(in_port_shift_ena),
    .in2(out_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0 (.out1(out_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0),
    .sel(selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in2(out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_0 (.out1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in1(out_const_1));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_1 (.out1(out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1),
    .in1(out_conv_out_reg_13_reg_13_4_8));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_2 (.out1(out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_2),
    .in1(out_const_2));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_3 (.out1(out_uu_conv_conn_obj_3_UUdata_converter_FU_uu_conv_3),
    .in1(out_reg_11_reg_11));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_4 (.out1(out_uu_conv_conn_obj_4_UUdata_converter_FU_uu_conv_4),
    .in1(out_const_3));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_5 (.out1(out_uu_conv_conn_obj_5_UUdata_converter_FU_uu_conv_5),
    .in1(out_const_4));
  ARRAY_1D_STD_DISTRAM_NN_SDS #(.BITSIZE_in1(8),
    .PORTSIZE_in1(2),
    .BITSIZE_in2r(32),
    .PORTSIZE_in2r(2),
    .BITSIZE_in2w(32),
    .PORTSIZE_in2w(2),
    .BITSIZE_in3r(4),
    .PORTSIZE_in3r(2),
    .BITSIZE_in3w(4),
    .PORTSIZE_in3w(2),
    .BITSIZE_in4r(1),
    .PORTSIZE_in4r(2),
    .BITSIZE_in4w(1),
    .PORTSIZE_in4w(2),
    .BITSIZE_sel_LOAD(1),
    .PORTSIZE_sel_LOAD(2),
    .BITSIZE_sel_STORE(1),
    .PORTSIZE_sel_STORE(2),
    .BITSIZE_S_oe_ram(1),
    .PORTSIZE_S_oe_ram(2),
    .BITSIZE_S_we_ram(1),
    .PORTSIZE_S_we_ram(2),
    .BITSIZE_out1(8),
    .PORTSIZE_out1(2),
    .BITSIZE_S_addr_ram(32),
    .PORTSIZE_S_addr_ram(2),
    .BITSIZE_S_Wdata_ram(8),
    .PORTSIZE_S_Wdata_ram(2),
    .BITSIZE_Sin_Rdata_ram(8),
    .PORTSIZE_Sin_Rdata_ram(2),
    .BITSIZE_Sout_Rdata_ram(8),
    .PORTSIZE_Sout_Rdata_ram(2),
    .BITSIZE_S_data_ram_size(4),
    .PORTSIZE_S_data_ram_size(2),
    .BITSIZE_Sin_DataRdy(1),
    .PORTSIZE_Sin_DataRdy(2),
    .BITSIZE_Sout_DataRdy(1),
    .PORTSIZE_Sout_DataRdy(2),
    .MEMORY_INIT_file("array_ref_428592.mem"),
    .n_elements(1),
    .data_size(8),
    .address_space_begin(MEM_var_428592_428532),
    .address_space_rangesize(1024),
    .BUS_PIPELINED(1),
    .PRIVATE_MEMORY(1),
    .READ_ONLY_MEMORY(0),
    .USE_SPARSE_MEMORY(1),
    .ALIGNMENT(8),
    .BITSIZE_proxy_in1(8),
    .PORTSIZE_proxy_in1(2),
    .BITSIZE_proxy_in2r(32),
    .PORTSIZE_proxy_in2r(2),
    .BITSIZE_proxy_in2w(32),
    .PORTSIZE_proxy_in2w(2),
    .BITSIZE_proxy_in3r(4),
    .PORTSIZE_proxy_in3r(2),
    .BITSIZE_proxy_in3w(4),
    .PORTSIZE_proxy_in3w(2),
    .BITSIZE_proxy_in4r(1),
    .PORTSIZE_proxy_in4r(2),
    .BITSIZE_proxy_in4w(1),
    .PORTSIZE_proxy_in4w(2),
    .BITSIZE_proxy_sel_LOAD(1),
    .PORTSIZE_proxy_sel_LOAD(2),
    .BITSIZE_proxy_sel_STORE(1),
    .PORTSIZE_proxy_sel_STORE(2),
    .BITSIZE_proxy_out1(8),
    .PORTSIZE_proxy_out1(2)) array_428592_0 (.out1({null_out_signal_array_428592_0_out1_1,
      out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428592_0}),
    .Sout_Rdata_ram({null_out_signal_array_428592_0_Sout_Rdata_ram_1,
      null_out_signal_array_428592_0_Sout_Rdata_ram_0}),
    .Sout_DataRdy({null_out_signal_array_428592_0_Sout_DataRdy_1,
      null_out_signal_array_428592_0_Sout_DataRdy_0}),
    .proxy_out1({null_out_signal_array_428592_0_proxy_out1_1,
      null_out_signal_array_428592_0_proxy_out1_0}),
    .clock(clock),
    .reset(reset),
    .in1({8'b00000000,
      out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0}),
    .in2r({32'b00000000000000000000000000000000,
      out_addr_expr_FU_26_i0_fu_top_module_428532_428805}),
    .in2w({32'b00000000000000000000000000000000,
      out_reg_8_reg_8}),
    .in3r({4'b0000,
      out_conv_out_const_5_5_4}),
    .in3w({4'b0000,
      out_conv_out_const_5_5_4}),
    .in4r({1'b0,
      out_const_6}),
    .in4w({1'b0,
      out_const_6}),
    .sel_LOAD({1'b0,
      fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD}),
    .sel_STORE({1'b0,
      fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE}),
    .S_oe_ram({1'b0,
      1'b0}),
    .S_we_ram({1'b0,
      1'b0}),
    .S_addr_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .S_Wdata_ram({8'b00000000,
      8'b00000000}),
    .Sin_Rdata_ram({8'b00000000,
      8'b00000000}),
    .S_data_ram_size({4'b0000,
      4'b0000}),
    .Sin_DataRdy({1'b0,
      1'b0}),
    .proxy_in1({8'b00000000,
      8'b00000000}),
    .proxy_in2r({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2w({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in3r({4'b0000,
      4'b0000}),
    .proxy_in3w({4'b0000,
      4'b0000}),
    .proxy_in4r({1'b0,
      1'b0}),
    .proxy_in4w({1'b0,
      1'b0}),
    .proxy_sel_LOAD({1'b0,
      1'b0}),
    .proxy_sel_STORE({1'b0,
      1'b0}));
  ARRAY_1D_STD_DISTRAM_NN_SDS #(.BITSIZE_in1(8),
    .PORTSIZE_in1(2),
    .BITSIZE_in2r(32),
    .PORTSIZE_in2r(2),
    .BITSIZE_in2w(32),
    .PORTSIZE_in2w(2),
    .BITSIZE_in3r(4),
    .PORTSIZE_in3r(2),
    .BITSIZE_in3w(4),
    .PORTSIZE_in3w(2),
    .BITSIZE_in4r(1),
    .PORTSIZE_in4r(2),
    .BITSIZE_in4w(1),
    .PORTSIZE_in4w(2),
    .BITSIZE_sel_LOAD(1),
    .PORTSIZE_sel_LOAD(2),
    .BITSIZE_sel_STORE(1),
    .PORTSIZE_sel_STORE(2),
    .BITSIZE_S_oe_ram(1),
    .PORTSIZE_S_oe_ram(2),
    .BITSIZE_S_we_ram(1),
    .PORTSIZE_S_we_ram(2),
    .BITSIZE_out1(8),
    .PORTSIZE_out1(2),
    .BITSIZE_S_addr_ram(32),
    .PORTSIZE_S_addr_ram(2),
    .BITSIZE_S_Wdata_ram(8),
    .PORTSIZE_S_Wdata_ram(2),
    .BITSIZE_Sin_Rdata_ram(8),
    .PORTSIZE_Sin_Rdata_ram(2),
    .BITSIZE_Sout_Rdata_ram(8),
    .PORTSIZE_Sout_Rdata_ram(2),
    .BITSIZE_S_data_ram_size(4),
    .PORTSIZE_S_data_ram_size(2),
    .BITSIZE_Sin_DataRdy(1),
    .PORTSIZE_Sin_DataRdy(2),
    .BITSIZE_Sout_DataRdy(1),
    .PORTSIZE_Sout_DataRdy(2),
    .MEMORY_INIT_file("array_ref_428607.mem"),
    .n_elements(1),
    .data_size(8),
    .address_space_begin(MEM_var_428607_428532),
    .address_space_rangesize(1024),
    .BUS_PIPELINED(1),
    .PRIVATE_MEMORY(1),
    .READ_ONLY_MEMORY(0),
    .USE_SPARSE_MEMORY(1),
    .ALIGNMENT(8),
    .BITSIZE_proxy_in1(8),
    .PORTSIZE_proxy_in1(2),
    .BITSIZE_proxy_in2r(32),
    .PORTSIZE_proxy_in2r(2),
    .BITSIZE_proxy_in2w(32),
    .PORTSIZE_proxy_in2w(2),
    .BITSIZE_proxy_in3r(4),
    .PORTSIZE_proxy_in3r(2),
    .BITSIZE_proxy_in3w(4),
    .PORTSIZE_proxy_in3w(2),
    .BITSIZE_proxy_in4r(1),
    .PORTSIZE_proxy_in4r(2),
    .BITSIZE_proxy_in4w(1),
    .PORTSIZE_proxy_in4w(2),
    .BITSIZE_proxy_sel_LOAD(1),
    .PORTSIZE_proxy_sel_LOAD(2),
    .BITSIZE_proxy_sel_STORE(1),
    .PORTSIZE_proxy_sel_STORE(2),
    .BITSIZE_proxy_out1(8),
    .PORTSIZE_proxy_out1(2)) array_428607_0 (.out1({null_out_signal_array_428607_0_out1_1,
      out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428607_0}),
    .Sout_Rdata_ram({null_out_signal_array_428607_0_Sout_Rdata_ram_1,
      null_out_signal_array_428607_0_Sout_Rdata_ram_0}),
    .Sout_DataRdy({null_out_signal_array_428607_0_Sout_DataRdy_1,
      null_out_signal_array_428607_0_Sout_DataRdy_0}),
    .proxy_out1({null_out_signal_array_428607_0_proxy_out1_1,
      null_out_signal_array_428607_0_proxy_out1_0}),
    .clock(clock),
    .reset(reset),
    .in1({8'b00000000,
      out_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0}),
    .in2r({32'b00000000000000000000000000000000,
      out_reg_9_reg_9}),
    .in2w({32'b00000000000000000000000000000000,
      out_reg_9_reg_9}),
    .in3r({4'b0000,
      out_conv_out_const_5_5_4}),
    .in3w({4'b0000,
      out_conv_out_const_5_5_4}),
    .in4r({1'b0,
      out_const_6}),
    .in4w({1'b0,
      out_const_6}),
    .sel_LOAD({1'b0,
      fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD}),
    .sel_STORE({1'b0,
      fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE}),
    .S_oe_ram({1'b0,
      1'b0}),
    .S_we_ram({1'b0,
      1'b0}),
    .S_addr_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .S_Wdata_ram({8'b00000000,
      8'b00000000}),
    .Sin_Rdata_ram({8'b00000000,
      8'b00000000}),
    .S_data_ram_size({4'b0000,
      4'b0000}),
    .Sin_DataRdy({1'b0,
      1'b0}),
    .proxy_in1({8'b00000000,
      8'b00000000}),
    .proxy_in2r({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2w({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in3r({4'b0000,
      4'b0000}),
    .proxy_in3w({4'b0000,
      4'b0000}),
    .proxy_in4r({1'b0,
      1'b0}),
    .proxy_in4w({1'b0,
      1'b0}),
    .proxy_sel_LOAD({1'b0,
      1'b0}),
    .proxy_sel_STORE({1'b0,
      1'b0}));
  ARRAY_1D_STD_DISTRAM_NN_SDS #(.BITSIZE_in1(8),
    .PORTSIZE_in1(2),
    .BITSIZE_in2r(32),
    .PORTSIZE_in2r(2),
    .BITSIZE_in2w(32),
    .PORTSIZE_in2w(2),
    .BITSIZE_in3r(4),
    .PORTSIZE_in3r(2),
    .BITSIZE_in3w(4),
    .PORTSIZE_in3w(2),
    .BITSIZE_in4r(1),
    .PORTSIZE_in4r(2),
    .BITSIZE_in4w(1),
    .PORTSIZE_in4w(2),
    .BITSIZE_sel_LOAD(1),
    .PORTSIZE_sel_LOAD(2),
    .BITSIZE_sel_STORE(1),
    .PORTSIZE_sel_STORE(2),
    .BITSIZE_S_oe_ram(1),
    .PORTSIZE_S_oe_ram(2),
    .BITSIZE_S_we_ram(1),
    .PORTSIZE_S_we_ram(2),
    .BITSIZE_out1(8),
    .PORTSIZE_out1(2),
    .BITSIZE_S_addr_ram(32),
    .PORTSIZE_S_addr_ram(2),
    .BITSIZE_S_Wdata_ram(8),
    .PORTSIZE_S_Wdata_ram(2),
    .BITSIZE_Sin_Rdata_ram(8),
    .PORTSIZE_Sin_Rdata_ram(2),
    .BITSIZE_Sout_Rdata_ram(8),
    .PORTSIZE_Sout_Rdata_ram(2),
    .BITSIZE_S_data_ram_size(4),
    .PORTSIZE_S_data_ram_size(2),
    .BITSIZE_Sin_DataRdy(1),
    .PORTSIZE_Sin_DataRdy(2),
    .BITSIZE_Sout_DataRdy(1),
    .PORTSIZE_Sout_DataRdy(2),
    .MEMORY_INIT_file("array_ref_428645.mem"),
    .n_elements(1),
    .data_size(8),
    .address_space_begin(MEM_var_428645_428532),
    .address_space_rangesize(1024),
    .BUS_PIPELINED(1),
    .PRIVATE_MEMORY(1),
    .READ_ONLY_MEMORY(0),
    .USE_SPARSE_MEMORY(1),
    .ALIGNMENT(8),
    .BITSIZE_proxy_in1(8),
    .PORTSIZE_proxy_in1(2),
    .BITSIZE_proxy_in2r(32),
    .PORTSIZE_proxy_in2r(2),
    .BITSIZE_proxy_in2w(32),
    .PORTSIZE_proxy_in2w(2),
    .BITSIZE_proxy_in3r(4),
    .PORTSIZE_proxy_in3r(2),
    .BITSIZE_proxy_in3w(4),
    .PORTSIZE_proxy_in3w(2),
    .BITSIZE_proxy_in4r(1),
    .PORTSIZE_proxy_in4r(2),
    .BITSIZE_proxy_in4w(1),
    .PORTSIZE_proxy_in4w(2),
    .BITSIZE_proxy_sel_LOAD(1),
    .PORTSIZE_proxy_sel_LOAD(2),
    .BITSIZE_proxy_sel_STORE(1),
    .PORTSIZE_proxy_sel_STORE(2),
    .BITSIZE_proxy_out1(8),
    .PORTSIZE_proxy_out1(2)) array_428645_0 (.out1({null_out_signal_array_428645_0_out1_1,
      out_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_array_428645_0}),
    .Sout_Rdata_ram({null_out_signal_array_428645_0_Sout_Rdata_ram_1,
      null_out_signal_array_428645_0_Sout_Rdata_ram_0}),
    .Sout_DataRdy({null_out_signal_array_428645_0_Sout_DataRdy_1,
      null_out_signal_array_428645_0_Sout_DataRdy_0}),
    .proxy_out1({null_out_signal_array_428645_0_proxy_out1_1,
      null_out_signal_array_428645_0_proxy_out1_0}),
    .clock(clock),
    .reset(reset),
    .in1({8'b00000000,
      out_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0}),
    .in2r({32'b00000000000000000000000000000000,
      out_reg_7_reg_7}),
    .in2w({32'b00000000000000000000000000000000,
      out_reg_7_reg_7}),
    .in3r({4'b0000,
      out_conv_out_const_5_5_4}),
    .in3w({4'b0000,
      out_conv_out_const_5_5_4}),
    .in4r({1'b0,
      out_const_6}),
    .in4w({1'b0,
      out_const_6}),
    .sel_LOAD({1'b0,
      fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD}),
    .sel_STORE({1'b0,
      fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE}),
    .S_oe_ram({1'b0,
      1'b0}),
    .S_we_ram({1'b0,
      1'b0}),
    .S_addr_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .S_Wdata_ram({8'b00000000,
      8'b00000000}),
    .Sin_Rdata_ram({8'b00000000,
      8'b00000000}),
    .S_data_ram_size({4'b0000,
      4'b0000}),
    .Sin_DataRdy({1'b0,
      1'b0}),
    .proxy_in1({8'b00000000,
      8'b00000000}),
    .proxy_in2r({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2w({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in3r({4'b0000,
      4'b0000}),
    .proxy_in3w({4'b0000,
      4'b0000}),
    .proxy_in4r({1'b0,
      1'b0}),
    .proxy_in4w({1'b0,
      1'b0}),
    .proxy_sel_LOAD({1'b0,
      1'b0}),
    .proxy_sel_STORE({1'b0,
      1'b0}));
  constant_value #(.BITSIZE_out1(1),
    .value(1'b0)) const_0 (.out1(out_const_0));
  constant_value #(.BITSIZE_out1(8),
    .value(8'b00000000)) const_1 (.out1(out_const_1));
  constant_value #(.BITSIZE_out1(6),
    .value(6'b100000)) const_10 (.out1(out_const_10));
  constant_value #(.BITSIZE_out1(7),
    .value(7'b1000000)) const_11 (.out1(out_const_11));
  constant_value #(.BITSIZE_out1(8),
    .value(8'b10000000)) const_12 (.out1(out_const_12));
  constant_value #(.BITSIZE_out1(15),
    .value(15'b100000000000000)) const_13 (.out1(out_const_13));
  constant_value #(.BITSIZE_out1(17),
    .value(17'b10000000000000000)) const_14 (.out1(out_const_14));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b101)) const_15 (.out1(out_const_15));
  constant_value #(.BITSIZE_out1(11),
    .value(MEM_var_428592_428532)) const_16 (.out1(out_const_16));
  constant_value #(.BITSIZE_out1(11),
    .value(MEM_var_428607_428532)) const_17 (.out1(out_const_17));
  constant_value #(.BITSIZE_out1(11),
    .value(MEM_var_428645_428532)) const_18 (.out1(out_const_18));
  constant_value #(.BITSIZE_out1(2),
    .value(2'b11)) const_19 (.out1(out_const_19));
  constant_value #(.BITSIZE_out1(8),
    .value(8'b00000001)) const_2 (.out1(out_const_2));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b110)) const_20 (.out1(out_const_20));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b111)) const_21 (.out1(out_const_21));
  constant_value #(.BITSIZE_out1(8),
    .value(8'b00000010)) const_3 (.out1(out_const_3));
  constant_value #(.BITSIZE_out1(8),
    .value(8'b00000011)) const_4 (.out1(out_const_4));
  constant_value #(.BITSIZE_out1(5),
    .value(5'b01000)) const_5 (.out1(out_const_5));
  constant_value #(.BITSIZE_out1(1),
    .value(1'b1)) const_6 (.out1(out_const_6));
  constant_value #(.BITSIZE_out1(2),
    .value(2'b10)) const_7 (.out1(out_const_7));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b100)) const_8 (.out1(out_const_8));
  constant_value #(.BITSIZE_out1(5),
    .value(5'b10000)) const_9 (.out1(out_const_9));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(1)) conv_in_port_data_8_1 (.out1(out_conv_in_port_data_8_1),
    .in1(in_port_data));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(3)) conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428607_0_8_3 (.out1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428607_0_8_3),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428607_0));
  UUdata_converter_FU #(.BITSIZE_in1(11),
    .BITSIZE_out1(32)) conv_out_const_16_11_32 (.out1(out_conv_out_const_16_11_32),
    .in1(out_const_16));
  UUdata_converter_FU #(.BITSIZE_in1(11),
    .BITSIZE_out1(32)) conv_out_const_17_11_32 (.out1(out_conv_out_const_17_11_32),
    .in1(out_const_17));
  UUdata_converter_FU #(.BITSIZE_in1(11),
    .BITSIZE_out1(32)) conv_out_const_18_11_32 (.out1(out_conv_out_const_18_11_32),
    .in1(out_const_18));
  UUdata_converter_FU #(.BITSIZE_in1(5),
    .BITSIZE_out1(4)) conv_out_const_5_5_4 (.out1(out_conv_out_const_5_5_4),
    .in1(out_const_5));
  UUdata_converter_FU #(.BITSIZE_in1(4),
    .BITSIZE_out1(8)) conv_out_reg_13_reg_13_4_8 (.out1(out_conv_out_reg_13_reg_13_4_8),
    .in1(out_reg_13_reg_13));
  ui_lshift_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(1),
    .BITSIZE_out1(4),
    .PRECISION(8)) fu_top_module_428532_428596 (.out1(out_ui_lshift_expr_FU_8_0_8_70_i0_fu_top_module_428532_428596),
    .in1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428607_0_8_3),
    .in2(out_const_6));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428532_428597 (.out1(out_UUdata_converter_FU_65_i0_fu_top_module_428532_428597),
    .in1(out_ui_extract_bit_expr_FU_64_i0_fu_top_module_428532_429058));
  ui_bit_and_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(3),
    .BITSIZE_out1(3)) fu_top_module_428532_428598 (.out1(out_ui_bit_and_expr_FU_8_0_8_68_i0_fu_top_module_428532_428598),
    .in1(out_ui_rshift_expr_FU_8_0_8_73_i0_fu_top_module_428532_428865),
    .in2(out_const_21));
  ui_bit_ior_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_in2(1),
    .BITSIZE_out1(4)) fu_top_module_428532_428599 (.out1(out_ui_bit_ior_expr_FU_0_8_8_69_i0_fu_top_module_428532_428599),
    .in1(out_ui_lshift_expr_FU_8_0_8_71_i0_fu_top_module_428532_428872),
    .in2(out_reg_0_reg_0));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428532_428601 (.out1(out_UUdata_converter_FU_10_i0_fu_top_module_428532_428601),
    .in1(out_lut_expr_FU_9_i0_fu_top_module_428532_428767));
  read_cond_FU #(.BITSIZE_in1(1)) fu_top_module_428532_428602 (.out1(out_read_cond_FU_11_i0_fu_top_module_428532_428602),
    .in1(out_reg_14_reg_14));
  ui_plus_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1),
    .BITSIZE_out1(8)) fu_top_module_428532_428635 (.out1(out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_array_428645_0),
    .in2(out_const_6));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428532_428637 (.out1(out_UUdata_converter_FU_22_i0_fu_top_module_428532_428637),
    .in1(out_lut_expr_FU_21_i0_fu_top_module_428532_428784));
  read_cond_FU #(.BITSIZE_in1(1)) fu_top_module_428532_428638 (.out1(out_read_cond_FU_23_i0_fu_top_module_428532_428638),
    .in1(out_reg_12_reg_12));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428532_428657 (.out1(out_UUdata_converter_FU_62_i0_fu_top_module_428532_428657),
    .in1(out_lut_expr_FU_61_i0_fu_top_module_428532_428795));
  read_cond_FU #(.BITSIZE_in1(1)) fu_top_module_428532_428658 (.out1(out_read_cond_FU_24_i0_fu_top_module_428532_428658),
    .in1(out_reg_1_reg_1));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428532_428668 (.out1(out_UUdata_converter_FU_50_i0_fu_top_module_428532_428668),
    .in1(out_lut_expr_FU_49_i0_fu_top_module_428532_428798));
  read_cond_FU #(.BITSIZE_in1(1)) fu_top_module_428532_428669 (.out1(out_read_cond_FU_25_i0_fu_top_module_428532_428669),
    .in1(out_reg_2_reg_2));
  multi_read_cond_FU #(.BITSIZE_in1(1),
    .PORTSIZE_in1(4),
    .BITSIZE_out1(4)) fu_top_module_428532_428733 (.out1(out_multi_read_cond_FU_66_i0_fu_top_module_428532_428733),
    .in1({out_reg_6_reg_6,
      out_reg_5_reg_5,
      out_reg_4_reg_4,
      out_reg_3_reg_3}));
  lut_expr_FU #(.BITSIZE_in1(5),
    .BITSIZE_out1(1)) fu_top_module_428532_428742 (.out1(out_lut_expr_FU_36_i0_fu_top_module_428532_428742),
    .in1(out_const_9),
    .in2(out_ui_extract_bit_expr_FU_31_i0_fu_top_module_428532_428947),
    .in3(out_ui_extract_bit_expr_FU_32_i0_fu_top_module_428532_428950),
    .in4(out_lut_expr_FU_35_i0_fu_top_module_428532_429141),
    .in5(1'b0),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(6),
    .BITSIZE_out1(1)) fu_top_module_428532_428745 (.out1(out_lut_expr_FU_37_i0_fu_top_module_428532_428745),
    .in1(out_const_10),
    .in2(out_ui_extract_bit_expr_FU_31_i0_fu_top_module_428532_428947),
    .in3(out_ui_extract_bit_expr_FU_32_i0_fu_top_module_428532_428950),
    .in4(out_lut_expr_FU_35_i0_fu_top_module_428532_429141),
    .in5(1'b0),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(7),
    .BITSIZE_out1(1)) fu_top_module_428532_428748 (.out1(out_lut_expr_FU_38_i0_fu_top_module_428532_428748),
    .in1(out_const_11),
    .in2(out_ui_extract_bit_expr_FU_31_i0_fu_top_module_428532_428947),
    .in3(out_ui_extract_bit_expr_FU_32_i0_fu_top_module_428532_428950),
    .in4(out_lut_expr_FU_35_i0_fu_top_module_428532_429141),
    .in5(1'b0),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(1)) fu_top_module_428532_428751 (.out1(out_lut_expr_FU_39_i0_fu_top_module_428532_428751),
    .in1(out_const_12),
    .in2(out_ui_extract_bit_expr_FU_31_i0_fu_top_module_428532_428947),
    .in3(out_ui_extract_bit_expr_FU_32_i0_fu_top_module_428532_428950),
    .in4(out_lut_expr_FU_35_i0_fu_top_module_428532_429141),
    .in5(1'b0),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(15),
    .BITSIZE_out1(1)) fu_top_module_428532_428767 (.out1(out_lut_expr_FU_9_i0_fu_top_module_428532_428767),
    .in1(out_const_13),
    .in2(out_ui_extract_bit_expr_FU_6_i0_fu_top_module_428532_429127),
    .in3(out_ui_extract_bit_expr_FU_7_i0_fu_top_module_428532_429131),
    .in4(out_ui_extract_bit_expr_FU_8_i0_fu_top_module_428532_429135),
    .in5(out_reg_10_reg_10),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(17),
    .BITSIZE_out1(1)) fu_top_module_428532_428784 (.out1(out_lut_expr_FU_21_i0_fu_top_module_428532_428784),
    .in1(out_const_14),
    .in2(out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428532_428916),
    .in3(out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428532_428920),
    .in4(out_ui_extract_bit_expr_FU_19_i0_fu_top_module_428532_428924),
    .in5(out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428532_428928),
    .in6(out_lut_expr_FU_16_i0_fu_top_module_428532_428911),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  addr_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) fu_top_module_428532_428788 (.out1(out_addr_expr_FU_63_i0_fu_top_module_428532_428788),
    .in1(out_conv_out_const_18_11_32));
  lut_expr_FU #(.BITSIZE_in1(5),
    .BITSIZE_out1(1)) fu_top_module_428532_428795 (.out1(out_lut_expr_FU_61_i0_fu_top_module_428532_428795),
    .in1(out_const_9),
    .in2(out_ui_extract_bit_expr_FU_56_i0_fu_top_module_428532_429045),
    .in3(out_ui_extract_bit_expr_FU_57_i0_fu_top_module_428532_429048),
    .in4(out_lut_expr_FU_60_i0_fu_top_module_428532_429155),
    .in5(1'b0),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(5),
    .BITSIZE_out1(1)) fu_top_module_428532_428798 (.out1(out_lut_expr_FU_49_i0_fu_top_module_428532_428798),
    .in1(out_const_9),
    .in2(out_ui_extract_bit_expr_FU_44_i0_fu_top_module_428532_429017),
    .in3(out_ui_extract_bit_expr_FU_45_i0_fu_top_module_428532_429020),
    .in4(out_lut_expr_FU_48_i0_fu_top_module_428532_429151),
    .in5(1'b0),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  addr_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) fu_top_module_428532_428805 (.out1(out_addr_expr_FU_26_i0_fu_top_module_428532_428805),
    .in1(out_conv_out_const_16_11_32));
  addr_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) fu_top_module_428532_428847 (.out1(out_addr_expr_FU_51_i0_fu_top_module_428532_428847),
    .in1(out_conv_out_const_17_11_32));
  ui_rshift_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_in2(1),
    .BITSIZE_out1(3),
    .PRECISION(8)) fu_top_module_428532_428865 (.out1(out_ui_rshift_expr_FU_8_0_8_73_i0_fu_top_module_428532_428865),
    .in1(out_ui_lshift_expr_FU_8_0_8_70_i0_fu_top_module_428532_428596),
    .in2(out_const_6));
  ui_lshift_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(1),
    .BITSIZE_out1(4),
    .PRECISION(8)) fu_top_module_428532_428872 (.out1(out_ui_lshift_expr_FU_8_0_8_71_i0_fu_top_module_428532_428872),
    .in1(out_ui_bit_and_expr_FU_8_0_8_68_i0_fu_top_module_428532_428598),
    .in2(out_const_6));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428532_428899 (.out1(out_ui_extract_bit_expr_FU_12_i0_fu_top_module_428532_428899),
    .in1(out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428532_428902 (.out1(out_ui_extract_bit_expr_FU_13_i0_fu_top_module_428532_428902),
    .in1(out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635),
    .in2(out_const_6));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428532_428905 (.out1(out_ui_extract_bit_expr_FU_14_i0_fu_top_module_428532_428905),
    .in1(out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635),
    .in2(out_const_7));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428532_428908 (.out1(out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428532_428908),
    .in1(out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635),
    .in2(out_const_19));
  lut_expr_FU #(.BITSIZE_in1(5),
    .BITSIZE_out1(1)) fu_top_module_428532_428911 (.out1(out_lut_expr_FU_16_i0_fu_top_module_428532_428911),
    .in1(out_const_9),
    .in2(out_ui_extract_bit_expr_FU_12_i0_fu_top_module_428532_428899),
    .in3(out_ui_extract_bit_expr_FU_13_i0_fu_top_module_428532_428902),
    .in4(out_ui_extract_bit_expr_FU_14_i0_fu_top_module_428532_428905),
    .in5(out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428532_428908),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_428916 (.out1(out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428532_428916),
    .in1(out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635),
    .in2(out_const_8));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_428920 (.out1(out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428532_428920),
    .in1(out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635),
    .in2(out_const_15));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_428924 (.out1(out_ui_extract_bit_expr_FU_19_i0_fu_top_module_428532_428924),
    .in1(out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635),
    .in2(out_const_20));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_428928 (.out1(out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428532_428928),
    .in1(out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635),
    .in2(out_const_21));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_428932 (.out1(out_ui_extract_bit_expr_FU_27_i0_fu_top_module_428532_428932),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428592_0),
    .in2(out_const_8));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_428935 (.out1(out_ui_extract_bit_expr_FU_28_i0_fu_top_module_428532_428935),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428592_0),
    .in2(out_const_15));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_428938 (.out1(out_ui_extract_bit_expr_FU_29_i0_fu_top_module_428532_428938),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428592_0),
    .in2(out_const_20));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_428941 (.out1(out_ui_extract_bit_expr_FU_30_i0_fu_top_module_428532_428941),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428592_0),
    .in2(out_const_21));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428532_428947 (.out1(out_ui_extract_bit_expr_FU_31_i0_fu_top_module_428532_428947),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428592_0),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428532_428950 (.out1(out_ui_extract_bit_expr_FU_32_i0_fu_top_module_428532_428950),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428592_0),
    .in2(out_const_6));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428532_428953 (.out1(out_ui_extract_bit_expr_FU_33_i0_fu_top_module_428532_428953),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428592_0),
    .in2(out_const_7));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428532_428956 (.out1(out_ui_extract_bit_expr_FU_34_i0_fu_top_module_428532_428956),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428592_0),
    .in2(out_const_19));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428532_429002 (.out1(out_ui_extract_bit_expr_FU_40_i0_fu_top_module_428532_429002),
    .in1(in_port_ack),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428532_429005 (.out1(out_ui_extract_bit_expr_FU_41_i0_fu_top_module_428532_429005),
    .in1(in_port_ack),
    .in2(out_const_6));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428532_429008 (.out1(out_ui_extract_bit_expr_FU_42_i0_fu_top_module_428532_429008),
    .in1(in_port_ack),
    .in2(out_const_7));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428532_429011 (.out1(out_ui_extract_bit_expr_FU_43_i0_fu_top_module_428532_429011),
    .in1(in_port_ack),
    .in2(out_const_19));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_429017 (.out1(out_ui_extract_bit_expr_FU_44_i0_fu_top_module_428532_429017),
    .in1(in_port_ack),
    .in2(out_const_8));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_429020 (.out1(out_ui_extract_bit_expr_FU_45_i0_fu_top_module_428532_429020),
    .in1(in_port_ack),
    .in2(out_const_15));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_429023 (.out1(out_ui_extract_bit_expr_FU_46_i0_fu_top_module_428532_429023),
    .in1(in_port_ack),
    .in2(out_const_20));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_429026 (.out1(out_ui_extract_bit_expr_FU_47_i0_fu_top_module_428532_429026),
    .in1(in_port_ack),
    .in2(out_const_21));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428532_429030 (.out1(out_ui_extract_bit_expr_FU_52_i0_fu_top_module_428532_429030),
    .in1(in_port_done_counting),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428532_429033 (.out1(out_ui_extract_bit_expr_FU_53_i0_fu_top_module_428532_429033),
    .in1(in_port_done_counting),
    .in2(out_const_6));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428532_429036 (.out1(out_ui_extract_bit_expr_FU_54_i0_fu_top_module_428532_429036),
    .in1(in_port_done_counting),
    .in2(out_const_7));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428532_429039 (.out1(out_ui_extract_bit_expr_FU_55_i0_fu_top_module_428532_429039),
    .in1(in_port_done_counting),
    .in2(out_const_19));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_429045 (.out1(out_ui_extract_bit_expr_FU_56_i0_fu_top_module_428532_429045),
    .in1(in_port_done_counting),
    .in2(out_const_8));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_429048 (.out1(out_ui_extract_bit_expr_FU_57_i0_fu_top_module_428532_429048),
    .in1(in_port_done_counting),
    .in2(out_const_15));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_429051 (.out1(out_ui_extract_bit_expr_FU_58_i0_fu_top_module_428532_429051),
    .in1(in_port_done_counting),
    .in2(out_const_20));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428532_429054 (.out1(out_ui_extract_bit_expr_FU_59_i0_fu_top_module_428532_429054),
    .in1(in_port_done_counting),
    .in2(out_const_21));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(1),
    .BITSIZE_in2(1)) fu_top_module_428532_429058 (.out1(out_ui_extract_bit_expr_FU_64_i0_fu_top_module_428532_429058),
    .in1(out_conv_in_port_data_8_1),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(1)) fu_top_module_428532_429127 (.out1(out_ui_extract_bit_expr_FU_6_i0_fu_top_module_428532_429127),
    .in1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428607_0_8_3),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(1)) fu_top_module_428532_429131 (.out1(out_ui_extract_bit_expr_FU_7_i0_fu_top_module_428532_429131),
    .in1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428607_0_8_3),
    .in2(out_const_6));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(2)) fu_top_module_428532_429135 (.out1(out_ui_extract_bit_expr_FU_8_i0_fu_top_module_428532_429135),
    .in1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428607_0_8_3),
    .in2(out_const_7));
  lut_expr_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428532_429141 (.out1(out_lut_expr_FU_35_i0_fu_top_module_428532_429141),
    .in1(out_const_6),
    .in2(out_ui_extract_bit_expr_FU_27_i0_fu_top_module_428532_428932),
    .in3(out_ui_extract_bit_expr_FU_28_i0_fu_top_module_428532_428935),
    .in4(out_ui_extract_bit_expr_FU_29_i0_fu_top_module_428532_428938),
    .in5(out_ui_extract_bit_expr_FU_30_i0_fu_top_module_428532_428941),
    .in6(out_ui_extract_bit_expr_FU_33_i0_fu_top_module_428532_428953),
    .in7(out_ui_extract_bit_expr_FU_34_i0_fu_top_module_428532_428956),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428532_429151 (.out1(out_lut_expr_FU_48_i0_fu_top_module_428532_429151),
    .in1(out_const_6),
    .in2(out_ui_extract_bit_expr_FU_40_i0_fu_top_module_428532_429002),
    .in3(out_ui_extract_bit_expr_FU_41_i0_fu_top_module_428532_429005),
    .in4(out_ui_extract_bit_expr_FU_42_i0_fu_top_module_428532_429008),
    .in5(out_ui_extract_bit_expr_FU_43_i0_fu_top_module_428532_429011),
    .in6(out_ui_extract_bit_expr_FU_46_i0_fu_top_module_428532_429023),
    .in7(out_ui_extract_bit_expr_FU_47_i0_fu_top_module_428532_429026),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428532_429155 (.out1(out_lut_expr_FU_60_i0_fu_top_module_428532_429155),
    .in1(out_const_6),
    .in2(out_ui_extract_bit_expr_FU_52_i0_fu_top_module_428532_429030),
    .in3(out_ui_extract_bit_expr_FU_53_i0_fu_top_module_428532_429033),
    .in4(out_ui_extract_bit_expr_FU_54_i0_fu_top_module_428532_429036),
    .in5(out_ui_extract_bit_expr_FU_55_i0_fu_top_module_428532_429039),
    .in6(out_ui_extract_bit_expr_FU_58_i0_fu_top_module_428532_429051),
    .in7(out_ui_extract_bit_expr_FU_59_i0_fu_top_module_428532_429054),
    .in8(1'b0),
    .in9(1'b0));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_0 (.out1(out_reg_0_reg_0),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_65_i0_fu_top_module_428532_428597),
    .wenable(wrenable_reg_0));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_1 (.out1(out_reg_1_reg_1),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_62_i0_fu_top_module_428532_428657),
    .wenable(wrenable_reg_1));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_10 (.out1(out_reg_10_reg_10),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_extract_bit_expr_FU_64_i0_fu_top_module_428532_429058),
    .wenable(wrenable_reg_10));
  register_STD #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) reg_11 (.out1(out_reg_11_reg_11),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_plus_expr_FU_8_0_8_72_i0_fu_top_module_428532_428635),
    .wenable(wrenable_reg_11));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_12 (.out1(out_reg_12_reg_12),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_22_i0_fu_top_module_428532_428637),
    .wenable(wrenable_reg_12));
  register_STD #(.BITSIZE_in1(4),
    .BITSIZE_out1(4)) reg_13 (.out1(out_reg_13_reg_13),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_bit_ior_expr_FU_0_8_8_69_i0_fu_top_module_428532_428599),
    .wenable(wrenable_reg_13));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_14 (.out1(out_reg_14_reg_14),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_10_i0_fu_top_module_428532_428601),
    .wenable(wrenable_reg_14));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_2 (.out1(out_reg_2_reg_2),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_50_i0_fu_top_module_428532_428668),
    .wenable(wrenable_reg_2));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_3 (.out1(out_reg_3_reg_3),
    .clock(clock),
    .reset(reset),
    .in1(out_lut_expr_FU_36_i0_fu_top_module_428532_428742),
    .wenable(wrenable_reg_3));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_4 (.out1(out_reg_4_reg_4),
    .clock(clock),
    .reset(reset),
    .in1(out_lut_expr_FU_37_i0_fu_top_module_428532_428745),
    .wenable(wrenable_reg_4));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_5 (.out1(out_reg_5_reg_5),
    .clock(clock),
    .reset(reset),
    .in1(out_lut_expr_FU_38_i0_fu_top_module_428532_428748),
    .wenable(wrenable_reg_5));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_6 (.out1(out_reg_6_reg_6),
    .clock(clock),
    .reset(reset),
    .in1(out_lut_expr_FU_39_i0_fu_top_module_428532_428751),
    .wenable(wrenable_reg_6));
  register_SE #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_7 (.out1(out_reg_7_reg_7),
    .clock(clock),
    .reset(reset),
    .in1(out_addr_expr_FU_63_i0_fu_top_module_428532_428788),
    .wenable(wrenable_reg_7));
  register_SE #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_8 (.out1(out_reg_8_reg_8),
    .clock(clock),
    .reset(reset),
    .in1(out_addr_expr_FU_26_i0_fu_top_module_428532_428805),
    .wenable(wrenable_reg_8));
  register_SE #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_9 (.out1(out_reg_9_reg_9),
    .clock(clock),
    .reset(reset),
    .in1(out_addr_expr_FU_51_i0_fu_top_module_428532_428847),
    .wenable(wrenable_reg_9));
  // io-signal post fix
  assign OUT_CONDITION_top_module_428532_428602 = out_read_cond_FU_11_i0_fu_top_module_428532_428602;
  assign OUT_CONDITION_top_module_428532_428638 = out_read_cond_FU_23_i0_fu_top_module_428532_428638;
  assign OUT_CONDITION_top_module_428532_428658 = out_read_cond_FU_24_i0_fu_top_module_428532_428658;
  assign OUT_CONDITION_top_module_428532_428669 = out_read_cond_FU_25_i0_fu_top_module_428532_428669;
  assign OUT_MULTIIF_top_module_428532_428733 = out_multi_read_cond_FU_66_i0_fu_top_module_428532_428733;

endmodule

// FSM based controller description for top_module
// This component has been derived from the input source code and so it does not fall under the copyright of PandA framework, but it follows the input source code copyright, and may be aggregated with components of the BAMBU/PANDA IP LIBRARY.
// Author(s): Component automatically generated by bambu
// License: THIS COMPONENT IS PROVIDED "AS IS" AND WITHOUT ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, WITHOUT LIMITATION, THE IMPLIED WARRANTIES OF MERCHANTIBILITY AND FITNESS FOR A PARTICULAR PURPOSE.
`timescale 1ns / 1ps
module controller_top_module(done_port,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE,
  fuselector_BMEMORY_CTRLN_67_i0_LOAD,
  fuselector_BMEMORY_CTRLN_67_i0_STORE,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0,
  selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0,
  selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0,
  selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0,
  selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1,
  selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0,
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
  OUT_CONDITION_top_module_428532_428602,
  OUT_CONDITION_top_module_428532_428638,
  OUT_CONDITION_top_module_428532_428658,
  OUT_CONDITION_top_module_428532_428669,
  OUT_MULTIIF_top_module_428532_428733,
  clock,
  reset,
  start_port);
  // IN
  input OUT_CONDITION_top_module_428532_428602;
  input OUT_CONDITION_top_module_428532_428638;
  input OUT_CONDITION_top_module_428532_428658;
  input OUT_CONDITION_top_module_428532_428669;
  input [3:0] OUT_MULTIIF_top_module_428532_428733;
  input clock;
  input reset;
  input start_port;
  // OUT
  output done_port;
  output fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD;
  output fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE;
  output fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD;
  output fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE;
  output fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD;
  output fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE;
  output fuselector_BMEMORY_CTRLN_67_i0_LOAD;
  output fuselector_BMEMORY_CTRLN_67_i0_STORE;
  output selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0;
  output selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1;
  output selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0;
  output selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0;
  output selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0;
  output selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0;
  output selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1;
  output selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0;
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
  parameter [22:0] S_8 = 23'b00000000000000100000000,
    S_9 = 23'b00000000000001000000000,
    S_10 = 23'b00000000000010000000000,
    S_7 = 23'b00000000000000010000000,
    S_19 = 23'b00010000000000000000000,
    S_17 = 23'b00000100000000000000000,
    S_18 = 23'b00001000000000000000000,
    S_6 = 23'b00000000000000001000000,
    S_20 = 23'b00100000000000000000000,
    S_15 = 23'b00000001000000000000000,
    S_16 = 23'b00000010000000000000000,
    S_4 = 23'b00000000000000000010000,
    S_5 = 23'b00000000000000000100000,
    S_21 = 23'b01000000000000000000000,
    S_13 = 23'b00000000010000000000000,
    S_14 = 23'b00000000100000000000000,
    S_2 = 23'b00000000000000000000100,
    S_3 = 23'b00000000000000000001000,
    S_22 = 23'b10000000000000000000000,
    S_11 = 23'b00000000000100000000000,
    S_12 = 23'b00000000001000000000000,
    S_0 = 23'b00000000000000000000001,
    S_1 = 23'b00000000000000000000010;
  reg [22:0] _present_state=S_8, _next_state;
  reg done_port;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE;
  reg fuselector_BMEMORY_CTRLN_67_i0_LOAD;
  reg fuselector_BMEMORY_CTRLN_67_i0_STORE;
  reg selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0;
  reg selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1;
  reg selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0;
  reg selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0;
  reg selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0;
  reg selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0;
  reg selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1;
  reg selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0;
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
    if (reset == 1'b0) _present_state <= S_8;
    else _present_state <= _next_state;
  
  always @(*)
  begin
    done_port = 1'b0;
    fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD = 1'b0;
    fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE = 1'b0;
    fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD = 1'b0;
    fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE = 1'b0;
    fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD = 1'b0;
    fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE = 1'b0;
    fuselector_BMEMORY_CTRLN_67_i0_LOAD = 1'b0;
    fuselector_BMEMORY_CTRLN_67_i0_STORE = 1'b0;
    selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0 = 1'b0;
    selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1 = 1'b0;
    selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0 = 1'b0;
    selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0 = 1'b0;
    selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0 = 1'b0;
    selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0 = 1'b0;
    selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1 = 1'b0;
    selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0 = 1'b0;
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
      S_8 :
        if(start_port == 1'b1)
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD = 1'b1;
          fuselector_BMEMORY_CTRLN_67_i0_STORE = 1'b1;
          selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0 = 1'b1;
          selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1 = 1'b1;
          wrenable_reg_0 = 1'b1;
          wrenable_reg_1 = 1'b1;
          wrenable_reg_10 = 1'b1;
          wrenable_reg_2 = 1'b1;
          wrenable_reg_3 = 1'b1;
          wrenable_reg_4 = 1'b1;
          wrenable_reg_5 = 1'b1;
          wrenable_reg_6 = 1'b1;
          wrenable_reg_7 = 1'b1;
          wrenable_reg_8 = 1'b1;
          wrenable_reg_9 = 1'b1;
          _next_state = S_9;
        end
        else
        begin
          _next_state = S_8;
        end
      S_9 :
        begin
          fuselector_BMEMORY_CTRLN_67_i0_STORE = 1'b1;
          selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0 = 1'b1;
          selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0 = 1'b1;
          _next_state = S_10;
        end
      S_10 :
        begin
          fuselector_BMEMORY_CTRLN_67_i0_STORE = 1'b1;
          selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0 = 1'b1;
          casez (OUT_MULTIIF_top_module_428532_428733)
            4'b???1 :
              begin
                _next_state = S_2;
              end
            4'b??10 :
              begin
                _next_state = S_4;
              end
            4'b?100 :
              begin
                _next_state = S_6;
              end
            4'b1000 :
              begin
                _next_state = S_7;
              end
            default:
              begin
                _next_state = S_0;
              end
          endcase
        end
      S_7 :
        begin
          fuselector_BMEMORY_CTRLN_67_i0_STORE = 1'b1;
          if (OUT_CONDITION_top_module_428532_428669 == 1'b0)
            begin
              _next_state = S_17;
            end
          else
            begin
              _next_state = S_19;
              done_port = 1'b1;
            end
        end
      S_19 :
        begin
          _next_state = S_8;
        end
      S_17 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE = 1'b1;
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE = 1'b1;
          selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0 = 1'b1;
          selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0 = 1'b1;
          selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0 = 1'b1;
          _next_state = S_18;
          done_port = 1'b1;
        end
      S_18 :
        begin
          _next_state = S_8;
        end
      S_6 :
        begin
          fuselector_BMEMORY_CTRLN_67_i0_STORE = 1'b1;
          selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0 = 1'b1;
          if (OUT_CONDITION_top_module_428532_428658 == 1'b0)
            begin
              _next_state = S_15;
            end
          else
            begin
              _next_state = S_20;
              done_port = 1'b1;
            end
        end
      S_20 :
        begin
          _next_state = S_8;
        end
      S_15 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE = 1'b1;
          _next_state = S_16;
          done_port = 1'b1;
        end
      S_16 :
        begin
          _next_state = S_8;
        end
      S_4 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD = 1'b1;
          fuselector_BMEMORY_CTRLN_67_i0_STORE = 1'b1;
          selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1 = 1'b1;
          wrenable_reg_11 = 1'b1;
          wrenable_reg_12 = 1'b1;
          _next_state = S_5;
        end
      S_5 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE = 1'b1;
          if (OUT_CONDITION_top_module_428532_428638 == 1'b1)
            begin
              _next_state = S_13;
            end
          else
            begin
              _next_state = S_21;
              done_port = 1'b1;
            end
        end
      S_21 :
        begin
          _next_state = S_8;
        end
      S_13 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE = 1'b1;
          selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1 = 1'b1;
          _next_state = S_14;
          done_port = 1'b1;
        end
      S_14 :
        begin
          _next_state = S_8;
        end
      S_2 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD = 1'b1;
          wrenable_reg_13 = 1'b1;
          wrenable_reg_14 = 1'b1;
          _next_state = S_3;
        end
      S_3 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE = 1'b1;
          if (OUT_CONDITION_top_module_428532_428602 == 1'b1)
            begin
              _next_state = S_11;
            end
          else
            begin
              _next_state = S_22;
              done_port = 1'b1;
            end
        end
      S_22 :
        begin
          _next_state = S_8;
        end
      S_11 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE = 1'b1;
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE = 1'b1;
          fuselector_BMEMORY_CTRLN_67_i0_STORE = 1'b1;
          selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0 = 1'b1;
          selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0 = 1'b1;
          selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1 = 1'b1;
          _next_state = S_12;
          done_port = 1'b1;
        end
      S_12 :
        begin
          _next_state = S_8;
        end
      S_0 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE = 1'b1;
          selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0 = 1'b1;
          selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0 = 1'b1;
          _next_state = S_1;
          done_port = 1'b1;
        end
      S_1 :
        begin
          _next_state = S_8;
        end
      default :
        begin
          _next_state = S_8;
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
  data,
  shift_ena,
  counting,
  done_counting,
  done,
  ack,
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
  input [7:0] data;
  input [31:0] shift_ena;
  input [31:0] counting;
  input [7:0] done_counting;
  input [31:0] done;
  input [7:0] ack;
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
  wire OUT_CONDITION_top_module_428532_428602;
  wire OUT_CONDITION_top_module_428532_428638;
  wire OUT_CONDITION_top_module_428532_428658;
  wire OUT_CONDITION_top_module_428532_428669;
  wire [3:0] OUT_MULTIIF_top_module_428532_428733;
  wire done_delayed_REG_signal_in;
  wire done_delayed_REG_signal_out;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE;
  wire fuselector_BMEMORY_CTRLN_67_i0_LOAD;
  wire fuselector_BMEMORY_CTRLN_67_i0_STORE;
  wire selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0;
  wire selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1;
  wire selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0;
  wire selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0;
  wire selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0;
  wire selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0;
  wire selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1;
  wire selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0;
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
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE),
    .fuselector_BMEMORY_CTRLN_67_i0_LOAD(fuselector_BMEMORY_CTRLN_67_i0_LOAD),
    .fuselector_BMEMORY_CTRLN_67_i0_STORE(fuselector_BMEMORY_CTRLN_67_i0_STORE),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0),
    .selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0(selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0),
    .selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0(selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0),
    .selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0(selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0),
    .selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1(selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1),
    .selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0(selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0),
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
    .OUT_CONDITION_top_module_428532_428602(OUT_CONDITION_top_module_428532_428602),
    .OUT_CONDITION_top_module_428532_428638(OUT_CONDITION_top_module_428532_428638),
    .OUT_CONDITION_top_module_428532_428658(OUT_CONDITION_top_module_428532_428658),
    .OUT_CONDITION_top_module_428532_428669(OUT_CONDITION_top_module_428532_428669),
    .OUT_MULTIIF_top_module_428532_428733(OUT_MULTIIF_top_module_428532_428733),
    .clock(clock),
    .reset(reset),
    .start_port(start_port));
  datapath_top_module #(.MEM_var_428592_428532(1024),
    .MEM_var_428607_428532(1024),
    .MEM_var_428645_428532(1024)) Datapath_i (.Mout_oe_ram(Mout_oe_ram),
    .Mout_we_ram(Mout_we_ram),
    .Mout_addr_ram(Mout_addr_ram),
    .Mout_Wdata_ram(Mout_Wdata_ram),
    .Mout_data_ram_size(Mout_data_ram_size),
    .OUT_CONDITION_top_module_428532_428602(OUT_CONDITION_top_module_428532_428602),
    .OUT_CONDITION_top_module_428532_428638(OUT_CONDITION_top_module_428532_428638),
    .OUT_CONDITION_top_module_428532_428658(OUT_CONDITION_top_module_428532_428658),
    .OUT_CONDITION_top_module_428532_428669(OUT_CONDITION_top_module_428532_428669),
    .OUT_MULTIIF_top_module_428532_428733(OUT_MULTIIF_top_module_428532_428733),
    .clock(clock),
    .reset(reset),
    .in_port_data(data),
    .in_port_shift_ena(shift_ena),
    .in_port_counting(counting),
    .in_port_done_counting(done_counting),
    .in_port_done(done),
    .in_port_ack(ack),
    .M_Rdata_ram(M_Rdata_ram),
    .M_DataRdy(M_DataRdy),
    .Min_oe_ram(Min_oe_ram),
    .Min_we_ram(Min_we_ram),
    .Min_addr_ram(Min_addr_ram),
    .Min_Wdata_ram(Min_Wdata_ram),
    .Min_data_ram_size(Min_data_ram_size),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE),
    .fuselector_BMEMORY_CTRLN_67_i0_LOAD(fuselector_BMEMORY_CTRLN_67_i0_LOAD),
    .fuselector_BMEMORY_CTRLN_67_i0_STORE(fuselector_BMEMORY_CTRLN_67_i0_STORE),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0),
    .selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0(selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0),
    .selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0(selector_MUX_21_BMEMORY_CTRLN_67_i0_0_0_0),
    .selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0(selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_0),
    .selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1(selector_MUX_22_BMEMORY_CTRLN_67_i0_1_0_1),
    .selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0(selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0),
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
  data,
  shift_ena,
  counting,
  done_counting,
  done,
  ack,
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
  input [7:0] data;
  input [31:0] shift_ena;
  input [31:0] counting;
  input [7:0] done_counting;
  input [31:0] done;
  input [7:0] ack;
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
    .data(data),
    .shift_ena(shift_ena),
    .counting(counting),
    .done_counting(done_counting),
    .done(done),
    .ack(ack),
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


