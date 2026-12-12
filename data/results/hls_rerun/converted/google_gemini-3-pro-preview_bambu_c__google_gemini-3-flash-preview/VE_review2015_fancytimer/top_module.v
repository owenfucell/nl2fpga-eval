// 
// Politecnico di Milano
// Code created using PandA - Version: PandA 2024.10 - Revision c2ba6936ca2ed63137095fea0b630a1c66e20e63-main - Date 2026-03-16T01:11:10
// Bambu executed with: /tmp/.mount_bambuukNKVs/usr/bin/bambu --top-fname=top_module -Iwork/google_gemini-3-pro-preview_bambu_c__google_gemini-3-flash-preview_fpga/VE_review2015_fancytimer/_include top.c 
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
// Copyright (C) 2016-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module ui_bit_ior_concat_expr_FU(in1,
  in2,
  in3,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1,
    BITSIZE_in3=1,
    BITSIZE_out1=1,
    OFFSET_PARAMETER=1;
  // IN
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  input [BITSIZE_in3-1:0] in3;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  localparam nbit_out = BITSIZE_out1 > OFFSET_PARAMETER ? BITSIZE_out1 : 1+OFFSET_PARAMETER;
  wire [nbit_out-1:0] tmp_in1;
  wire [OFFSET_PARAMETER-1:0] tmp_in2;
  generate
    if(BITSIZE_in1 >= nbit_out)
      assign tmp_in1=in1[nbit_out-1:0];
    else
      assign tmp_in1={{(nbit_out-BITSIZE_in1){1'b0}},in1};
  endgenerate
  generate
    if(BITSIZE_in2 >= OFFSET_PARAMETER)
      assign tmp_in2=in2[OFFSET_PARAMETER-1:0];
    else
      assign tmp_in2={{(OFFSET_PARAMETER-BITSIZE_in2){1'b0}},in2};
  endgenerate
  assign out1 = {tmp_in1[nbit_out-1:OFFSET_PARAMETER] , tmp_in2};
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
module ui_gt_expr_FU(in1,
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
  assign out1 = in1 > in2;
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
module ui_minus_expr_FU(in1,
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
  assign out1 = in1 - in2;
endmodule

// This component is part of the BAMBU/PANDA IP LIBRARY
// Copyright (C) 2004-2024 Politecnico di Milano
// Author(s): Fabrizio Ferrandi <fabrizio.ferrandi@polimi.it>
// License: PANDA_LGPLv3
`timescale 1ns / 1ps
module ui_mult_expr_FU(clock,
  in1,
  in2,
  out1);
  parameter BITSIZE_in1=1,
    BITSIZE_in2=1,
    BITSIZE_out1=1,
    PIPE_PARAMETER=0;
  // IN
  input clock;
  input [BITSIZE_in1-1:0] in1;
  input [BITSIZE_in2-1:0] in2;
  // OUT
  output [BITSIZE_out1-1:0] out1;
  
  generate
    if(PIPE_PARAMETER==1)
    begin
      reg [BITSIZE_out1-1:0] out1_reg;
      assign out1 = out1_reg;
      always @(posedge clock)
      begin
        out1_reg <= in1 * in2;
      end
    end
    else if(PIPE_PARAMETER>1)
    begin
      reg [BITSIZE_in1-1:0] in1_in;
      reg [BITSIZE_in2-1:0] in2_in;
      wire [BITSIZE_out1-1:0] mult_res;
      reg [BITSIZE_out1-1:0] mul [PIPE_PARAMETER-2:0];
      integer i;
      assign mult_res = in1_in * in2_in;
      always @(posedge clock)
      begin
        in1_in <= in1;
        in2_in <= in2;
        mul[PIPE_PARAMETER-2] <= mult_res;
        for (i=0; i<PIPE_PARAMETER-2; i=i+1)
          mul[i] <= mul[i+1];
      end
      assign out1 = mul[0];
    end
    else
    begin
      assign out1 = in1 * in2;
    end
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
  in_port_count,
  in_port_counting,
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
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE,
  fuselector_BMEMORY_CTRLN_42_i0_LOAD,
  fuselector_BMEMORY_CTRLN_42_i0_STORE,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0,
  selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0,
  selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1,
  selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0,
  selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0,
  selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0,
  selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1,
  selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0,
  selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1,
  selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0,
  wrenable_reg_0,
  wrenable_reg_1,
  wrenable_reg_10,
  wrenable_reg_11,
  wrenable_reg_12,
  wrenable_reg_13,
  wrenable_reg_14,
  wrenable_reg_15,
  wrenable_reg_16,
  wrenable_reg_17,
  wrenable_reg_18,
  wrenable_reg_19,
  wrenable_reg_2,
  wrenable_reg_20,
  wrenable_reg_21,
  wrenable_reg_22,
  wrenable_reg_23,
  wrenable_reg_24,
  wrenable_reg_25,
  wrenable_reg_26,
  wrenable_reg_27,
  wrenable_reg_28,
  wrenable_reg_29,
  wrenable_reg_3,
  wrenable_reg_30,
  wrenable_reg_31,
  wrenable_reg_32,
  wrenable_reg_4,
  wrenable_reg_5,
  wrenable_reg_6,
  wrenable_reg_7,
  wrenable_reg_8,
  wrenable_reg_9,
  OUT_CONDITION_top_module_428528_428593,
  OUT_CONDITION_top_module_428528_428633,
  OUT_CONDITION_top_module_428528_428668,
  OUT_CONDITION_top_module_428528_428695,
  OUT_MULTIIF_top_module_428528_428791);
  parameter MEM_var_428584_428528=1024,
    MEM_var_428598_428528=1024,
    MEM_var_428638_428528=1024,
    MEM_var_428650_428528=1024,
    MEM_var_428675_428528=1024;
  // IN
  input clock;
  input reset;
  input [7:0] in_port_data;
  input [31:0] in_port_count;
  input [31:0] in_port_counting;
  input [31:0] in_port_done;
  input [7:0] in_port_ack;
  input [63:0] M_Rdata_ram;
  input [1:0] M_DataRdy;
  input [1:0] Min_oe_ram;
  input [1:0] Min_we_ram;
  input [63:0] Min_addr_ram;
  input [63:0] Min_Wdata_ram;
  input [11:0] Min_data_ram_size;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD;
  input fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE;
  input fuselector_BMEMORY_CTRLN_42_i0_LOAD;
  input fuselector_BMEMORY_CTRLN_42_i0_STORE;
  input selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0;
  input selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1;
  input selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0;
  input selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0;
  input selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1;
  input selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0;
  input selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0;
  input selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0;
  input selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1;
  input selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0;
  input selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1;
  input selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0;
  input wrenable_reg_0;
  input wrenable_reg_1;
  input wrenable_reg_10;
  input wrenable_reg_11;
  input wrenable_reg_12;
  input wrenable_reg_13;
  input wrenable_reg_14;
  input wrenable_reg_15;
  input wrenable_reg_16;
  input wrenable_reg_17;
  input wrenable_reg_18;
  input wrenable_reg_19;
  input wrenable_reg_2;
  input wrenable_reg_20;
  input wrenable_reg_21;
  input wrenable_reg_22;
  input wrenable_reg_23;
  input wrenable_reg_24;
  input wrenable_reg_25;
  input wrenable_reg_26;
  input wrenable_reg_27;
  input wrenable_reg_28;
  input wrenable_reg_29;
  input wrenable_reg_3;
  input wrenable_reg_30;
  input wrenable_reg_31;
  input wrenable_reg_32;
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
  output OUT_CONDITION_top_module_428528_428593;
  output OUT_CONDITION_top_module_428528_428633;
  output OUT_CONDITION_top_module_428528_428668;
  output OUT_CONDITION_top_module_428528_428695;
  output [3:0] OUT_MULTIIF_top_module_428528_428791;
  // Component and signal declarations
  wire null_out_signal_BMEMORY_CTRLN_42_i0_out1_0;
  wire null_out_signal_BMEMORY_CTRLN_42_i0_out1_1;
  wire null_out_signal_array_428584_0_Sout_DataRdy_0;
  wire null_out_signal_array_428584_0_Sout_DataRdy_1;
  wire [31:0] null_out_signal_array_428584_0_Sout_Rdata_ram_0;
  wire [31:0] null_out_signal_array_428584_0_Sout_Rdata_ram_1;
  wire [31:0] null_out_signal_array_428584_0_out1_1;
  wire [31:0] null_out_signal_array_428584_0_proxy_out1_0;
  wire [31:0] null_out_signal_array_428584_0_proxy_out1_1;
  wire null_out_signal_array_428598_0_Sout_DataRdy_0;
  wire null_out_signal_array_428598_0_Sout_DataRdy_1;
  wire [31:0] null_out_signal_array_428598_0_Sout_Rdata_ram_0;
  wire [31:0] null_out_signal_array_428598_0_Sout_Rdata_ram_1;
  wire [7:0] null_out_signal_array_428598_0_out1_1;
  wire [31:0] null_out_signal_array_428598_0_proxy_out1_0;
  wire [31:0] null_out_signal_array_428598_0_proxy_out1_1;
  wire null_out_signal_array_428638_0_Sout_DataRdy_0;
  wire null_out_signal_array_428638_0_Sout_DataRdy_1;
  wire [31:0] null_out_signal_array_428638_0_Sout_Rdata_ram_0;
  wire [31:0] null_out_signal_array_428638_0_Sout_Rdata_ram_1;
  wire [7:0] null_out_signal_array_428638_0_out1_1;
  wire [31:0] null_out_signal_array_428638_0_proxy_out1_0;
  wire [31:0] null_out_signal_array_428638_0_proxy_out1_1;
  wire null_out_signal_array_428650_0_Sout_DataRdy_0;
  wire null_out_signal_array_428650_0_Sout_DataRdy_1;
  wire [31:0] null_out_signal_array_428650_0_Sout_Rdata_ram_0;
  wire [31:0] null_out_signal_array_428650_0_Sout_Rdata_ram_1;
  wire [7:0] null_out_signal_array_428650_0_out1_1;
  wire [31:0] null_out_signal_array_428650_0_proxy_out1_0;
  wire [31:0] null_out_signal_array_428650_0_proxy_out1_1;
  wire null_out_signal_array_428675_0_Sout_DataRdy_0;
  wire null_out_signal_array_428675_0_Sout_DataRdy_1;
  wire [31:0] null_out_signal_array_428675_0_Sout_Rdata_ram_0;
  wire [31:0] null_out_signal_array_428675_0_Sout_Rdata_ram_1;
  wire [31:0] null_out_signal_array_428675_0_out1_1;
  wire [31:0] null_out_signal_array_428675_0_proxy_out1_0;
  wire [31:0] null_out_signal_array_428675_0_proxy_out1_1;
  wire [31:0] out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428584_0;
  wire [7:0] out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428598_0;
  wire [7:0] out_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_array_428638_0;
  wire [7:0] out_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_array_428650_0;
  wire [31:0] out_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_array_428675_0;
  wire [31:0] out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0;
  wire [31:0] out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1;
  wire [31:0] out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0;
  wire [7:0] out_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0;
  wire [7:0] out_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1;
  wire [7:0] out_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0;
  wire [31:0] out_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0;
  wire [7:0] out_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0;
  wire [7:0] out_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1;
  wire [31:0] out_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0;
  wire [31:0] out_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1;
  wire [7:0] out_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0;
  wire out_UUdata_converter_FU_13_i0_fu_top_module_428528_428592;
  wire out_UUdata_converter_FU_25_i0_fu_top_module_428528_428632;
  wire [4:0] out_UUdata_converter_FU_26_i0_fu_top_module_428528_428757;
  wire [7:0] out_UUdata_converter_FU_28_i0_fu_top_module_428528_428665;
  wire out_UUdata_converter_FU_29_i0_fu_top_module_428528_428667;
  wire out_UUdata_converter_FU_32_i0_fu_top_module_428528_428611;
  wire out_UUdata_converter_FU_36_i0_fu_top_module_428528_428694;
  wire [31:0] out_addr_expr_FU_33_i0_fu_top_module_428528_428980;
  wire [31:0] out_addr_expr_FU_37_i0_fu_top_module_428528_429062;
  wire [31:0] out_addr_expr_FU_38_i0_fu_top_module_428528_428923;
  wire [31:0] out_addr_expr_FU_39_i0_fu_top_module_428528_428853;
  wire [31:0] out_addr_expr_FU_40_i0_fu_top_module_428528_428861;
  wire out_const_0;
  wire [7:0] out_const_1;
  wire [1:0] out_const_10;
  wire [2:0] out_const_11;
  wire [4:0] out_const_12;
  wire [14:0] out_const_13;
  wire [16:0] out_const_14;
  wire [14:0] out_const_15;
  wire [2:0] out_const_16;
  wire [10:0] out_const_17;
  wire [10:0] out_const_18;
  wire [10:0] out_const_19;
  wire [31:0] out_const_2;
  wire [10:0] out_const_20;
  wire [10:0] out_const_21;
  wire [1:0] out_const_22;
  wire [2:0] out_const_23;
  wire [2:0] out_const_24;
  wire [3:0] out_const_25;
  wire [4:0] out_const_26;
  wire [14:0] out_const_27;
  wire [15:0] out_const_28;
  wire [31:0] out_const_29;
  wire [31:0] out_const_3;
  wire [31:0] out_const_4;
  wire [31:0] out_const_5;
  wire [7:0] out_const_6;
  wire [4:0] out_const_7;
  wire [6:0] out_const_8;
  wire out_const_9;
  wire out_conv_in_port_ack_8_1;
  wire out_conv_in_port_data_8_1;
  wire [2:0] out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428598_0_8_3;
  wire [6:0] out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_array_428638_0_8_7;
  wire [31:0] out_conv_out_const_17_11_32;
  wire [31:0] out_conv_out_const_18_11_32;
  wire [31:0] out_conv_out_const_19_11_32;
  wire [31:0] out_conv_out_const_20_11_32;
  wire [31:0] out_conv_out_const_21_11_32;
  wire [5:0] out_conv_out_const_7_5_6;
  wire [5:0] out_conv_out_const_8_7_6;
  wire [7:0] out_conv_out_reg_29_reg_29_4_8;
  wire [31:0] out_conv_out_reg_30_reg_30_15_32;
  wire [7:0] out_conv_out_reg_31_reg_31_4_8;
  wire out_lut_expr_FU_12_i0_fu_top_module_428528_428825;
  wire out_lut_expr_FU_19_i0_fu_top_module_428528_429252;
  wire out_lut_expr_FU_24_i0_fu_top_module_428528_428849;
  wire out_lut_expr_FU_35_i0_fu_top_module_428528_428973;
  wire [3:0] out_multi_read_cond_FU_41_i0_fu_top_module_428528_428791;
  wire out_read_cond_FU_14_i0_fu_top_module_428528_428593;
  wire out_read_cond_FU_27_i0_fu_top_module_428528_428633;
  wire out_read_cond_FU_30_i0_fu_top_module_428528_428668;
  wire out_read_cond_FU_31_i0_fu_top_module_428528_428695;
  wire out_reg_0_reg_0;
  wire [31:0] out_reg_10_reg_10;
  wire out_reg_11_reg_11;
  wire [31:0] out_reg_12_reg_12;
  wire out_reg_13_reg_13;
  wire [15:0] out_reg_14_reg_14;
  wire [15:0] out_reg_15_reg_15;
  wire [24:0] out_reg_16_reg_16;
  wire [11:0] out_reg_17_reg_17;
  wire [3:0] out_reg_18_reg_18;
  wire [8:0] out_reg_19_reg_19;
  wire out_reg_1_reg_1;
  wire [3:0] out_reg_20_reg_20;
  wire [13:0] out_reg_21_reg_21;
  wire [14:0] out_reg_22_reg_22;
  wire [28:0] out_reg_23_reg_23;
  wire [12:0] out_reg_24_reg_24;
  wire [7:0] out_reg_25_reg_25;
  wire [7:0] out_reg_26_reg_26;
  wire [7:0] out_reg_27_reg_27;
  wire out_reg_28_reg_28;
  wire [3:0] out_reg_29_reg_29;
  wire out_reg_2_reg_2;
  wire [14:0] out_reg_30_reg_30;
  wire [3:0] out_reg_31_reg_31;
  wire out_reg_32_reg_32;
  wire out_reg_3_reg_3;
  wire out_reg_4_reg_4;
  wire out_reg_5_reg_5;
  wire [31:0] out_reg_6_reg_6;
  wire [31:0] out_reg_7_reg_7;
  wire [31:0] out_reg_8_reg_8;
  wire [31:0] out_reg_9_reg_9;
  wire [15:0] out_ui_bit_and_expr_FU_16_0_16_43_i0_fu_top_module_428528_428874;
  wire [14:0] out_ui_bit_and_expr_FU_16_0_16_44_i0_fu_top_module_428528_428893;
  wire [2:0] out_ui_bit_and_expr_FU_8_0_8_45_i0_fu_top_module_428528_428589;
  wire [3:0] out_ui_bit_and_expr_FU_8_0_8_46_i0_fu_top_module_428528_428750;
  wire [4:0] out_ui_bit_and_expr_FU_8_0_8_47_i0_fu_top_module_428528_429109;
  wire [4:0] out_ui_bit_and_expr_FU_8_0_8_47_i1_fu_top_module_428528_429157;
  wire [3:0] out_ui_bit_and_expr_FU_8_0_8_48_i0_fu_top_module_428528_429129;
  wire [3:0] out_ui_bit_and_expr_FU_8_0_8_48_i1_fu_top_module_428528_429172;
  wire [1:0] out_ui_bit_and_expr_FU_8_0_8_49_i0_fu_top_module_428528_429203;
  wire [21:0] out_ui_bit_ior_concat_expr_FU_50_i0_fu_top_module_428528_428932;
  wire [28:0] out_ui_bit_ior_concat_expr_FU_51_i0_fu_top_module_428528_428946;
  wire [6:0] out_ui_bit_ior_concat_expr_FU_52_i0_fu_top_module_428528_428956;
  wire [12:0] out_ui_bit_ior_concat_expr_FU_53_i0_fu_top_module_428528_428968;
  wire [11:0] out_ui_bit_ior_concat_expr_FU_54_i0_fu_top_module_428528_429017;
  wire [3:0] out_ui_bit_ior_expr_FU_0_8_8_55_i0_fu_top_module_428528_428590;
  wire [7:0] out_ui_bit_ior_expr_FU_0_8_8_56_i0_fu_top_module_428528_428627;
  wire out_ui_eq_expr_FU_32_0_32_57_i0_fu_top_module_428528_428800;
  wire out_ui_eq_expr_FU_32_0_32_58_i0_fu_top_module_428528_428803;
  wire out_ui_eq_expr_FU_32_0_32_59_i0_fu_top_module_428528_428806;
  wire out_ui_eq_expr_FU_32_0_32_60_i0_fu_top_module_428528_428809;
  wire out_ui_extract_bit_expr_FU_10_i0_fu_top_module_428528_429350;
  wire out_ui_extract_bit_expr_FU_11_i0_fu_top_module_428528_429354;
  wire out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428528_429240;
  wire out_ui_extract_bit_expr_FU_16_i0_fu_top_module_428528_429243;
  wire out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428528_429246;
  wire out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428528_429249;
  wire out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428528_429257;
  wire out_ui_extract_bit_expr_FU_21_i0_fu_top_module_428528_429261;
  wire out_ui_extract_bit_expr_FU_22_i0_fu_top_module_428528_429265;
  wire out_ui_extract_bit_expr_FU_23_i0_fu_top_module_428528_429269;
  wire out_ui_extract_bit_expr_FU_34_i0_fu_top_module_428528_429273;
  wire out_ui_extract_bit_expr_FU_7_i0_fu_top_module_428528_429277;
  wire out_ui_extract_bit_expr_FU_9_i0_fu_top_module_428528_429346;
  wire out_ui_gt_expr_FU_32_0_32_61_i0_fu_top_module_428528_428919;
  wire [6:0] out_ui_lshift_expr_FU_16_0_16_62_i0_fu_top_module_428528_428953;
  wire [8:0] out_ui_lshift_expr_FU_16_0_16_62_i1_fu_top_module_428528_429008;
  wire [8:0] out_ui_lshift_expr_FU_16_0_16_63_i0_fu_top_module_428528_428959;
  wire [10:0] out_ui_lshift_expr_FU_16_0_16_63_i1_fu_top_module_428528_429014;
  wire [11:0] out_ui_lshift_expr_FU_16_0_16_63_i2_fu_top_module_428528_429199;
  wire [12:0] out_ui_lshift_expr_FU_16_0_16_64_i0_fu_top_module_428528_428965;
  wire [12:0] out_ui_lshift_expr_FU_16_0_16_64_i1_fu_top_module_428528_429169;
  wire [13:0] out_ui_lshift_expr_FU_16_0_16_65_i0_fu_top_module_428528_428971;
  wire [13:0] out_ui_lshift_expr_FU_16_0_16_65_i1_fu_top_module_428528_429186;
  wire [15:0] out_ui_lshift_expr_FU_16_0_16_65_i2_fu_top_module_428528_429211;
  wire [14:0] out_ui_lshift_expr_FU_16_0_16_66_i0_fu_top_module_428528_429021;
  wire [20:0] out_ui_lshift_expr_FU_32_0_32_67_i0_fu_top_module_428528_428929;
  wire [21:0] out_ui_lshift_expr_FU_32_0_32_67_i1_fu_top_module_428528_429104;
  wire [23:0] out_ui_lshift_expr_FU_32_0_32_68_i0_fu_top_module_428528_428936;
  wire [28:0] out_ui_lshift_expr_FU_32_0_32_69_i0_fu_top_module_428528_428943;
  wire [28:0] out_ui_lshift_expr_FU_32_0_32_69_i1_fu_top_module_428528_429124;
  wire [29:0] out_ui_lshift_expr_FU_32_0_32_70_i0_fu_top_module_428528_428950;
  wire [29:0] out_ui_lshift_expr_FU_32_0_32_70_i1_fu_top_module_428528_429143;
  wire [3:0] out_ui_lshift_expr_FU_8_0_8_71_i0_fu_top_module_428528_428588;
  wire [7:0] out_ui_lshift_expr_FU_8_0_8_71_i1_fu_top_module_428528_428626;
  wire [3:0] out_ui_lshift_expr_FU_8_0_8_72_i0_fu_top_module_428528_429091;
  wire [6:0] out_ui_lshift_expr_FU_8_0_8_73_i0_fu_top_module_428528_429154;
  wire [24:0] out_ui_minus_expr_FU_32_32_32_74_i0_fu_top_module_428528_428939;
  wire [8:0] out_ui_minus_expr_FU_8_8_8_75_i0_fu_top_module_428528_428962;
  wire [8:0] out_ui_minus_expr_FU_8_8_8_75_i1_fu_top_module_428528_429011;
  wire [30:0] out_ui_mult_expr_FU_16_16_16_0_76_i0_fu_top_module_428528_428881;
  wire [29:0] out_ui_mult_expr_FU_16_16_16_0_76_i1_fu_top_module_428528_428887;
  wire [13:0] out_ui_plus_expr_FU_16_16_16_77_i0_fu_top_module_428528_428912;
  wire [16:0] out_ui_plus_expr_FU_16_16_16_77_i1_fu_top_module_428528_429100;
  wire [12:0] out_ui_plus_expr_FU_16_16_16_77_i2_fu_top_module_428528_429183;
  wire [9:0] out_ui_plus_expr_FU_16_16_16_77_i3_fu_top_module_428528_429196;
  wire [31:0] out_ui_plus_expr_FU_32_0_32_78_i0_fu_top_module_428528_428663;
  wire [29:0] out_ui_plus_expr_FU_32_32_32_79_i0_fu_top_module_428528_428890;
  wire [24:0] out_ui_plus_expr_FU_32_32_32_79_i1_fu_top_module_428528_429121;
  wire [28:0] out_ui_plus_expr_FU_32_32_32_79_i2_fu_top_module_428528_429140;
  wire [7:0] out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630;
  wire [4:0] out_ui_plus_expr_FU_8_0_8_80_i1_fu_top_module_428528_428761;
  wire [1:0] out_ui_plus_expr_FU_8_8_8_81_i0_fu_top_module_428528_429151;
  wire [8:0] out_ui_plus_expr_FU_8_8_8_81_i1_fu_top_module_428528_429166;
  wire [7:0] out_ui_rshift_expr_FU_16_0_16_82_i0_fu_top_module_428528_428664;
  wire [10:0] out_ui_rshift_expr_FU_16_0_16_83_i0_fu_top_module_428528_429097;
  wire [1:0] out_ui_rshift_expr_FU_16_0_16_83_i1_fu_top_module_428528_429149;
  wire [11:0] out_ui_rshift_expr_FU_16_0_16_84_i0_fu_top_module_428528_429118;
  wire [8:0] out_ui_rshift_expr_FU_16_0_16_84_i1_fu_top_module_428528_429161;
  wire [8:0] out_ui_rshift_expr_FU_16_0_16_84_i2_fu_top_module_428528_429164;
  wire [14:0] out_ui_rshift_expr_FU_16_0_16_85_i0_fu_top_module_428528_429133;
  wire [12:0] out_ui_rshift_expr_FU_16_0_16_85_i1_fu_top_module_428528_429176;
  wire [12:0] out_ui_rshift_expr_FU_16_0_16_85_i2_fu_top_module_428528_429180;
  wire [8:0] out_ui_rshift_expr_FU_16_0_16_86_i0_fu_top_module_428528_429189;
  wire [15:0] out_ui_rshift_expr_FU_32_0_32_87_i0_fu_top_module_428528_428877;
  wire [14:0] out_ui_rshift_expr_FU_32_0_32_87_i1_fu_top_module_428528_428884;
  wire [13:0] out_ui_rshift_expr_FU_32_0_32_87_i2_fu_top_module_428528_428896;
  wire [13:0] out_ui_rshift_expr_FU_32_0_32_87_i3_fu_top_module_428528_428906;
  wire [15:0] out_ui_rshift_expr_FU_32_0_32_88_i0_fu_top_module_428528_429094;
  wire [24:0] out_ui_rshift_expr_FU_32_0_32_89_i0_fu_top_module_428528_429114;
  wire [28:0] out_ui_rshift_expr_FU_32_0_32_90_i0_fu_top_module_428528_429137;
  wire [14:0] out_ui_rshift_expr_FU_32_0_32_90_i1_fu_top_module_428528_429207;
  wire [2:0] out_ui_rshift_expr_FU_8_0_8_91_i0_fu_top_module_428528_429084;
  wire [1:0] out_ui_rshift_expr_FU_8_0_8_92_i0_fu_top_module_428528_429146;
  wire [2:0] out_ui_rshift_expr_FU_8_0_8_93_i0_fu_top_module_428528_429193;
  wire [31:0] out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0;
  wire [31:0] out_uu_conv_conn_obj_10_UUdata_converter_FU_uu_conv_2;
  wire [31:0] out_uu_conv_conn_obj_11_UUdata_converter_FU_uu_conv_3;
  wire [31:0] out_uu_conv_conn_obj_12_UUdata_converter_FU_uu_conv_4;
  wire [7:0] out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1;
  wire [7:0] out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_5;
  wire [7:0] out_uu_conv_conn_obj_3_UUdata_converter_FU_uu_conv_6;
  wire [7:0] out_uu_conv_conn_obj_4_UUdata_converter_FU_uu_conv_7;
  wire [7:0] out_uu_conv_conn_obj_5_UUdata_converter_FU_uu_conv_8;
  wire [7:0] out_uu_conv_conn_obj_6_UUdata_converter_FU_uu_conv_9;
  wire [7:0] out_uu_conv_conn_obj_7_UUdata_converter_FU_uu_conv_10;
  wire [31:0] out_uu_conv_conn_obj_8_UUdata_converter_FU_uu_conv_11;
  wire [31:0] out_uu_conv_conn_obj_9_UUdata_converter_FU_uu_conv_12;
  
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
    .BITSIZE_M_Rdata_ram(32),
    .PORTSIZE_M_Rdata_ram(2),
    .BITSIZE_Min_Wdata_ram(32),
    .PORTSIZE_Min_Wdata_ram(2),
    .BITSIZE_Mout_Wdata_ram(32),
    .PORTSIZE_Mout_Wdata_ram(2),
    .BITSIZE_Min_data_ram_size(6),
    .PORTSIZE_Min_data_ram_size(2),
    .BITSIZE_Mout_data_ram_size(6),
    .PORTSIZE_Mout_data_ram_size(2)) BMEMORY_CTRLN_42_i0 (.out1({null_out_signal_BMEMORY_CTRLN_42_i0_out1_1,
      null_out_signal_BMEMORY_CTRLN_42_i0_out1_0}),
    .Mout_oe_ram(Mout_oe_ram),
    .Mout_we_ram(Mout_we_ram),
    .Mout_addr_ram(Mout_addr_ram),
    .Mout_Wdata_ram(Mout_Wdata_ram),
    .Mout_data_ram_size(Mout_data_ram_size),
    .clock(clock),
    .in1({8'b00000000,
      out_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1}),
    .in2({32'b00000000000000000000000000000000,
      out_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1}),
    .in3({6'b000000,
      out_conv_out_const_7_5_6}),
    .in4({1'b0,
      out_const_9}),
    .sel_LOAD({1'b0,
      fuselector_BMEMORY_CTRLN_42_i0_LOAD}),
    .sel_STORE({1'b0,
      fuselector_BMEMORY_CTRLN_42_i0_STORE}),
    .Min_oe_ram(Min_oe_ram),
    .Min_we_ram(Min_we_ram),
    .Min_addr_ram(Min_addr_ram),
    .M_Rdata_ram(M_Rdata_ram),
    .Min_Wdata_ram(Min_Wdata_ram),
    .Min_data_ram_size(Min_data_ram_size),
    .M_DataRdy(M_DataRdy));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0 (.out1(out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0),
    .sel(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in2(out_uu_conv_conn_obj_10_UUdata_converter_FU_uu_conv_2));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1 (.out1(out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1),
    .sel(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1),
    .in1(out_uu_conv_conn_obj_12_UUdata_converter_FU_uu_conv_4),
    .in2(out_uu_conv_conn_obj_9_UUdata_converter_FU_uu_conv_12));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0 (.out1(out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0),
    .sel(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0),
    .in1(out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0),
    .in2(out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0 (.out1(out_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0),
    .sel(selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_5),
    .in2(out_uu_conv_conn_obj_3_UUdata_converter_FU_uu_conv_6));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1 (.out1(out_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1),
    .sel(selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1),
    .in1(out_uu_conv_conn_obj_5_UUdata_converter_FU_uu_conv_8),
    .in2(out_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0 (.out1(out_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0),
    .sel(selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_5),
    .in2(out_uu_conv_conn_obj_4_UUdata_converter_FU_uu_conv_7));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0 (.out1(out_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0),
    .sel(selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_11_UUdata_converter_FU_uu_conv_3),
    .in2(out_uu_conv_conn_obj_8_UUdata_converter_FU_uu_conv_11));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_35_BMEMORY_CTRLN_42_i0_0_0_0 (.out1(out_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0),
    .sel(selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_5),
    .in2(out_uu_conv_conn_obj_6_UUdata_converter_FU_uu_conv_9));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_35_BMEMORY_CTRLN_42_i0_0_0_1 (.out1(out_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1),
    .sel(selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1),
    .in1(out_uu_conv_conn_obj_7_UUdata_converter_FU_uu_conv_10),
    .in2(out_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_36_BMEMORY_CTRLN_42_i0_1_0_0 (.out1(out_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0),
    .sel(selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0),
    .in1(in_port_count),
    .in2(in_port_counting));
  MUX_GATE #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) MUX_36_BMEMORY_CTRLN_42_i0_1_0_1 (.out1(out_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1),
    .sel(selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1),
    .in1(in_port_done),
    .in2(out_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0));
  MUX_GATE #(.BITSIZE_in1(8),
    .BITSIZE_in2(8),
    .BITSIZE_out1(8)) MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0 (.out1(out_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0),
    .sel(selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0),
    .in1(out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1),
    .in2(out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_5));
  UUdata_converter_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) UUdata_converter_FU_uu_conv_0 (.out1(out_uu_conv_conn_obj_0_UUdata_converter_FU_uu_conv_0),
    .in1(out_const_2));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_1 (.out1(out_uu_conv_conn_obj_1_UUdata_converter_FU_uu_conv_1),
    .in1(out_conv_out_reg_31_reg_31_4_8));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_10 (.out1(out_uu_conv_conn_obj_7_UUdata_converter_FU_uu_conv_10),
    .in1(out_reg_25_reg_25));
  UUdata_converter_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) UUdata_converter_FU_uu_conv_11 (.out1(out_uu_conv_conn_obj_8_UUdata_converter_FU_uu_conv_11),
    .in1(out_reg_12_reg_12));
  UUdata_converter_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) UUdata_converter_FU_uu_conv_12 (.out1(out_uu_conv_conn_obj_9_UUdata_converter_FU_uu_conv_12),
    .in1(out_const_5));
  UUdata_converter_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) UUdata_converter_FU_uu_conv_2 (.out1(out_uu_conv_conn_obj_10_UUdata_converter_FU_uu_conv_2),
    .in1(out_const_3));
  UUdata_converter_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) UUdata_converter_FU_uu_conv_3 (.out1(out_uu_conv_conn_obj_11_UUdata_converter_FU_uu_conv_3),
    .in1(out_conv_out_reg_30_reg_30_15_32));
  UUdata_converter_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) UUdata_converter_FU_uu_conv_4 (.out1(out_uu_conv_conn_obj_12_UUdata_converter_FU_uu_conv_4),
    .in1(out_const_4));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_5 (.out1(out_uu_conv_conn_obj_2_UUdata_converter_FU_uu_conv_5),
    .in1(out_const_1));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_6 (.out1(out_uu_conv_conn_obj_3_UUdata_converter_FU_uu_conv_6),
    .in1(out_reg_26_reg_26));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_7 (.out1(out_uu_conv_conn_obj_4_UUdata_converter_FU_uu_conv_7),
    .in1(out_reg_27_reg_27));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_8 (.out1(out_uu_conv_conn_obj_5_UUdata_converter_FU_uu_conv_8),
    .in1(out_conv_out_reg_29_reg_29_4_8));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) UUdata_converter_FU_uu_conv_9 (.out1(out_uu_conv_conn_obj_6_UUdata_converter_FU_uu_conv_9),
    .in1(out_const_6));
  ARRAY_1D_STD_DISTRAM_NN_SDS #(.BITSIZE_in1(32),
    .PORTSIZE_in1(2),
    .BITSIZE_in2r(32),
    .PORTSIZE_in2r(2),
    .BITSIZE_in2w(32),
    .PORTSIZE_in2w(2),
    .BITSIZE_in3r(6),
    .PORTSIZE_in3r(2),
    .BITSIZE_in3w(6),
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
    .BITSIZE_out1(32),
    .PORTSIZE_out1(2),
    .BITSIZE_S_addr_ram(32),
    .PORTSIZE_S_addr_ram(2),
    .BITSIZE_S_Wdata_ram(32),
    .PORTSIZE_S_Wdata_ram(2),
    .BITSIZE_Sin_Rdata_ram(32),
    .PORTSIZE_Sin_Rdata_ram(2),
    .BITSIZE_Sout_Rdata_ram(32),
    .PORTSIZE_Sout_Rdata_ram(2),
    .BITSIZE_S_data_ram_size(6),
    .PORTSIZE_S_data_ram_size(2),
    .BITSIZE_Sin_DataRdy(1),
    .PORTSIZE_Sin_DataRdy(2),
    .BITSIZE_Sout_DataRdy(1),
    .PORTSIZE_Sout_DataRdy(2),
    .MEMORY_INIT_file("array_ref_428584.mem"),
    .n_elements(1),
    .data_size(32),
    .address_space_begin(MEM_var_428584_428528),
    .address_space_rangesize(1024),
    .BUS_PIPELINED(1),
    .PRIVATE_MEMORY(1),
    .READ_ONLY_MEMORY(0),
    .USE_SPARSE_MEMORY(1),
    .ALIGNMENT(32),
    .BITSIZE_proxy_in1(32),
    .PORTSIZE_proxy_in1(2),
    .BITSIZE_proxy_in2r(32),
    .PORTSIZE_proxy_in2r(2),
    .BITSIZE_proxy_in2w(32),
    .PORTSIZE_proxy_in2w(2),
    .BITSIZE_proxy_in3r(6),
    .PORTSIZE_proxy_in3r(2),
    .BITSIZE_proxy_in3w(6),
    .PORTSIZE_proxy_in3w(2),
    .BITSIZE_proxy_in4r(1),
    .PORTSIZE_proxy_in4r(2),
    .BITSIZE_proxy_in4w(1),
    .PORTSIZE_proxy_in4w(2),
    .BITSIZE_proxy_sel_LOAD(1),
    .PORTSIZE_proxy_sel_LOAD(2),
    .BITSIZE_proxy_sel_STORE(1),
    .PORTSIZE_proxy_sel_STORE(2),
    .BITSIZE_proxy_out1(32),
    .PORTSIZE_proxy_out1(2)) array_428584_0 (.out1({null_out_signal_array_428584_0_out1_1,
      out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428584_0}),
    .Sout_Rdata_ram({null_out_signal_array_428584_0_Sout_Rdata_ram_1,
      null_out_signal_array_428584_0_Sout_Rdata_ram_0}),
    .Sout_DataRdy({null_out_signal_array_428584_0_Sout_DataRdy_1,
      null_out_signal_array_428584_0_Sout_DataRdy_0}),
    .proxy_out1({null_out_signal_array_428584_0_proxy_out1_1,
      null_out_signal_array_428584_0_proxy_out1_0}),
    .clock(clock),
    .reset(reset),
    .in1({32'b00000000000000000000000000000000,
      out_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0}),
    .in2r({32'b00000000000000000000000000000000,
      out_addr_expr_FU_33_i0_fu_top_module_428528_428980}),
    .in2w({32'b00000000000000000000000000000000,
      out_reg_9_reg_9}),
    .in3r({6'b000000,
      out_conv_out_const_8_7_6}),
    .in3w({6'b000000,
      out_conv_out_const_8_7_6}),
    .in4r({1'b0,
      out_const_9}),
    .in4w({1'b0,
      out_const_9}),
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
    .S_Wdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .Sin_Rdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .S_data_ram_size({6'b000000,
      6'b000000}),
    .Sin_DataRdy({1'b0,
      1'b0}),
    .proxy_in1({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2r({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2w({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in3r({6'b000000,
      6'b000000}),
    .proxy_in3w({6'b000000,
      6'b000000}),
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
    .BITSIZE_in3r(6),
    .PORTSIZE_in3r(2),
    .BITSIZE_in3w(6),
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
    .BITSIZE_S_Wdata_ram(32),
    .PORTSIZE_S_Wdata_ram(2),
    .BITSIZE_Sin_Rdata_ram(32),
    .PORTSIZE_Sin_Rdata_ram(2),
    .BITSIZE_Sout_Rdata_ram(32),
    .PORTSIZE_Sout_Rdata_ram(2),
    .BITSIZE_S_data_ram_size(6),
    .PORTSIZE_S_data_ram_size(2),
    .BITSIZE_Sin_DataRdy(1),
    .PORTSIZE_Sin_DataRdy(2),
    .BITSIZE_Sout_DataRdy(1),
    .PORTSIZE_Sout_DataRdy(2),
    .MEMORY_INIT_file("array_ref_428598.mem"),
    .n_elements(1),
    .data_size(8),
    .address_space_begin(MEM_var_428598_428528),
    .address_space_rangesize(1024),
    .BUS_PIPELINED(1),
    .PRIVATE_MEMORY(1),
    .READ_ONLY_MEMORY(0),
    .USE_SPARSE_MEMORY(1),
    .ALIGNMENT(8),
    .BITSIZE_proxy_in1(32),
    .PORTSIZE_proxy_in1(2),
    .BITSIZE_proxy_in2r(32),
    .PORTSIZE_proxy_in2r(2),
    .BITSIZE_proxy_in2w(32),
    .PORTSIZE_proxy_in2w(2),
    .BITSIZE_proxy_in3r(6),
    .PORTSIZE_proxy_in3r(2),
    .BITSIZE_proxy_in3w(6),
    .PORTSIZE_proxy_in3w(2),
    .BITSIZE_proxy_in4r(1),
    .PORTSIZE_proxy_in4r(2),
    .BITSIZE_proxy_in4w(1),
    .PORTSIZE_proxy_in4w(2),
    .BITSIZE_proxy_sel_LOAD(1),
    .PORTSIZE_proxy_sel_LOAD(2),
    .BITSIZE_proxy_sel_STORE(1),
    .PORTSIZE_proxy_sel_STORE(2),
    .BITSIZE_proxy_out1(32),
    .PORTSIZE_proxy_out1(2)) array_428598_0 (.out1({null_out_signal_array_428598_0_out1_1,
      out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428598_0}),
    .Sout_Rdata_ram({null_out_signal_array_428598_0_Sout_Rdata_ram_1,
      null_out_signal_array_428598_0_Sout_Rdata_ram_0}),
    .Sout_DataRdy({null_out_signal_array_428598_0_Sout_DataRdy_1,
      null_out_signal_array_428598_0_Sout_DataRdy_0}),
    .proxy_out1({null_out_signal_array_428598_0_proxy_out1_1,
      null_out_signal_array_428598_0_proxy_out1_0}),
    .clock(clock),
    .reset(reset),
    .in1({8'b00000000,
      out_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0}),
    .in2r({32'b00000000000000000000000000000000,
      out_reg_10_reg_10}),
    .in2w({32'b00000000000000000000000000000000,
      out_reg_10_reg_10}),
    .in3r({6'b000000,
      out_conv_out_const_7_5_6}),
    .in3w({6'b000000,
      out_conv_out_const_7_5_6}),
    .in4r({1'b0,
      out_const_9}),
    .in4w({1'b0,
      out_const_9}),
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
    .S_Wdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .Sin_Rdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .S_data_ram_size({6'b000000,
      6'b000000}),
    .Sin_DataRdy({1'b0,
      1'b0}),
    .proxy_in1({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2r({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2w({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in3r({6'b000000,
      6'b000000}),
    .proxy_in3w({6'b000000,
      6'b000000}),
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
    .BITSIZE_in3r(6),
    .PORTSIZE_in3r(2),
    .BITSIZE_in3w(6),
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
    .BITSIZE_S_Wdata_ram(32),
    .PORTSIZE_S_Wdata_ram(2),
    .BITSIZE_Sin_Rdata_ram(32),
    .PORTSIZE_Sin_Rdata_ram(2),
    .BITSIZE_Sout_Rdata_ram(32),
    .PORTSIZE_Sout_Rdata_ram(2),
    .BITSIZE_S_data_ram_size(6),
    .PORTSIZE_S_data_ram_size(2),
    .BITSIZE_Sin_DataRdy(1),
    .PORTSIZE_Sin_DataRdy(2),
    .BITSIZE_Sout_DataRdy(1),
    .PORTSIZE_Sout_DataRdy(2),
    .MEMORY_INIT_file("array_ref_428638.mem"),
    .n_elements(1),
    .data_size(8),
    .address_space_begin(MEM_var_428638_428528),
    .address_space_rangesize(1024),
    .BUS_PIPELINED(1),
    .PRIVATE_MEMORY(1),
    .READ_ONLY_MEMORY(0),
    .USE_SPARSE_MEMORY(1),
    .ALIGNMENT(8),
    .BITSIZE_proxy_in1(32),
    .PORTSIZE_proxy_in1(2),
    .BITSIZE_proxy_in2r(32),
    .PORTSIZE_proxy_in2r(2),
    .BITSIZE_proxy_in2w(32),
    .PORTSIZE_proxy_in2w(2),
    .BITSIZE_proxy_in3r(6),
    .PORTSIZE_proxy_in3r(2),
    .BITSIZE_proxy_in3w(6),
    .PORTSIZE_proxy_in3w(2),
    .BITSIZE_proxy_in4r(1),
    .PORTSIZE_proxy_in4r(2),
    .BITSIZE_proxy_in4w(1),
    .PORTSIZE_proxy_in4w(2),
    .BITSIZE_proxy_sel_LOAD(1),
    .PORTSIZE_proxy_sel_LOAD(2),
    .BITSIZE_proxy_sel_STORE(1),
    .PORTSIZE_proxy_sel_STORE(2),
    .BITSIZE_proxy_out1(32),
    .PORTSIZE_proxy_out1(2)) array_428638_0 (.out1({null_out_signal_array_428638_0_out1_1,
      out_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_array_428638_0}),
    .Sout_Rdata_ram({null_out_signal_array_428638_0_Sout_Rdata_ram_1,
      null_out_signal_array_428638_0_Sout_Rdata_ram_0}),
    .Sout_DataRdy({null_out_signal_array_428638_0_Sout_DataRdy_1,
      null_out_signal_array_428638_0_Sout_DataRdy_0}),
    .proxy_out1({null_out_signal_array_428638_0_proxy_out1_1,
      null_out_signal_array_428638_0_proxy_out1_0}),
    .clock(clock),
    .reset(reset),
    .in1({8'b00000000,
      out_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1}),
    .in2r({32'b00000000000000000000000000000000,
      out_reg_6_reg_6}),
    .in2w({32'b00000000000000000000000000000000,
      out_reg_6_reg_6}),
    .in3r({6'b000000,
      out_conv_out_const_7_5_6}),
    .in3w({6'b000000,
      out_conv_out_const_7_5_6}),
    .in4r({1'b0,
      out_const_9}),
    .in4w({1'b0,
      out_const_9}),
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
    .S_Wdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .Sin_Rdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .S_data_ram_size({6'b000000,
      6'b000000}),
    .Sin_DataRdy({1'b0,
      1'b0}),
    .proxy_in1({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2r({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2w({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in3r({6'b000000,
      6'b000000}),
    .proxy_in3w({6'b000000,
      6'b000000}),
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
    .BITSIZE_in3r(6),
    .PORTSIZE_in3r(2),
    .BITSIZE_in3w(6),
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
    .BITSIZE_S_Wdata_ram(32),
    .PORTSIZE_S_Wdata_ram(2),
    .BITSIZE_Sin_Rdata_ram(32),
    .PORTSIZE_Sin_Rdata_ram(2),
    .BITSIZE_Sout_Rdata_ram(32),
    .PORTSIZE_Sout_Rdata_ram(2),
    .BITSIZE_S_data_ram_size(6),
    .PORTSIZE_S_data_ram_size(2),
    .BITSIZE_Sin_DataRdy(1),
    .PORTSIZE_Sin_DataRdy(2),
    .BITSIZE_Sout_DataRdy(1),
    .PORTSIZE_Sout_DataRdy(2),
    .MEMORY_INIT_file("array_ref_428650.mem"),
    .n_elements(1),
    .data_size(8),
    .address_space_begin(MEM_var_428650_428528),
    .address_space_rangesize(1024),
    .BUS_PIPELINED(1),
    .PRIVATE_MEMORY(1),
    .READ_ONLY_MEMORY(0),
    .USE_SPARSE_MEMORY(1),
    .ALIGNMENT(8),
    .BITSIZE_proxy_in1(32),
    .PORTSIZE_proxy_in1(2),
    .BITSIZE_proxy_in2r(32),
    .PORTSIZE_proxy_in2r(2),
    .BITSIZE_proxy_in2w(32),
    .PORTSIZE_proxy_in2w(2),
    .BITSIZE_proxy_in3r(6),
    .PORTSIZE_proxy_in3r(2),
    .BITSIZE_proxy_in3w(6),
    .PORTSIZE_proxy_in3w(2),
    .BITSIZE_proxy_in4r(1),
    .PORTSIZE_proxy_in4r(2),
    .BITSIZE_proxy_in4w(1),
    .PORTSIZE_proxy_in4w(2),
    .BITSIZE_proxy_sel_LOAD(1),
    .PORTSIZE_proxy_sel_LOAD(2),
    .BITSIZE_proxy_sel_STORE(1),
    .PORTSIZE_proxy_sel_STORE(2),
    .BITSIZE_proxy_out1(32),
    .PORTSIZE_proxy_out1(2)) array_428650_0 (.out1({null_out_signal_array_428650_0_out1_1,
      out_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_array_428650_0}),
    .Sout_Rdata_ram({null_out_signal_array_428650_0_Sout_Rdata_ram_1,
      null_out_signal_array_428650_0_Sout_Rdata_ram_0}),
    .Sout_DataRdy({null_out_signal_array_428650_0_Sout_DataRdy_1,
      null_out_signal_array_428650_0_Sout_DataRdy_0}),
    .proxy_out1({null_out_signal_array_428650_0_proxy_out1_1,
      null_out_signal_array_428650_0_proxy_out1_0}),
    .clock(clock),
    .reset(reset),
    .in1({8'b00000000,
      out_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0}),
    .in2r({32'b00000000000000000000000000000000,
      out_reg_7_reg_7}),
    .in2w({32'b00000000000000000000000000000000,
      out_reg_7_reg_7}),
    .in3r({6'b000000,
      out_conv_out_const_7_5_6}),
    .in3w({6'b000000,
      out_conv_out_const_7_5_6}),
    .in4r({1'b0,
      out_const_9}),
    .in4w({1'b0,
      out_const_9}),
    .sel_LOAD({1'b0,
      fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD}),
    .sel_STORE({1'b0,
      fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE}),
    .S_oe_ram({1'b0,
      1'b0}),
    .S_we_ram({1'b0,
      1'b0}),
    .S_addr_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .S_Wdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .Sin_Rdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .S_data_ram_size({6'b000000,
      6'b000000}),
    .Sin_DataRdy({1'b0,
      1'b0}),
    .proxy_in1({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2r({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2w({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in3r({6'b000000,
      6'b000000}),
    .proxy_in3w({6'b000000,
      6'b000000}),
    .proxy_in4r({1'b0,
      1'b0}),
    .proxy_in4w({1'b0,
      1'b0}),
    .proxy_sel_LOAD({1'b0,
      1'b0}),
    .proxy_sel_STORE({1'b0,
      1'b0}));
  ARRAY_1D_STD_DISTRAM_NN_SDS #(.BITSIZE_in1(32),
    .PORTSIZE_in1(2),
    .BITSIZE_in2r(32),
    .PORTSIZE_in2r(2),
    .BITSIZE_in2w(32),
    .PORTSIZE_in2w(2),
    .BITSIZE_in3r(6),
    .PORTSIZE_in3r(2),
    .BITSIZE_in3w(6),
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
    .BITSIZE_out1(32),
    .PORTSIZE_out1(2),
    .BITSIZE_S_addr_ram(32),
    .PORTSIZE_S_addr_ram(2),
    .BITSIZE_S_Wdata_ram(32),
    .PORTSIZE_S_Wdata_ram(2),
    .BITSIZE_Sin_Rdata_ram(32),
    .PORTSIZE_Sin_Rdata_ram(2),
    .BITSIZE_Sout_Rdata_ram(32),
    .PORTSIZE_Sout_Rdata_ram(2),
    .BITSIZE_S_data_ram_size(6),
    .PORTSIZE_S_data_ram_size(2),
    .BITSIZE_Sin_DataRdy(1),
    .PORTSIZE_Sin_DataRdy(2),
    .BITSIZE_Sout_DataRdy(1),
    .PORTSIZE_Sout_DataRdy(2),
    .MEMORY_INIT_file("array_ref_428675.mem"),
    .n_elements(1),
    .data_size(32),
    .address_space_begin(MEM_var_428675_428528),
    .address_space_rangesize(1024),
    .BUS_PIPELINED(1),
    .PRIVATE_MEMORY(1),
    .READ_ONLY_MEMORY(0),
    .USE_SPARSE_MEMORY(1),
    .ALIGNMENT(32),
    .BITSIZE_proxy_in1(32),
    .PORTSIZE_proxy_in1(2),
    .BITSIZE_proxy_in2r(32),
    .PORTSIZE_proxy_in2r(2),
    .BITSIZE_proxy_in2w(32),
    .PORTSIZE_proxy_in2w(2),
    .BITSIZE_proxy_in3r(6),
    .PORTSIZE_proxy_in3r(2),
    .BITSIZE_proxy_in3w(6),
    .PORTSIZE_proxy_in3w(2),
    .BITSIZE_proxy_in4r(1),
    .PORTSIZE_proxy_in4r(2),
    .BITSIZE_proxy_in4w(1),
    .PORTSIZE_proxy_in4w(2),
    .BITSIZE_proxy_sel_LOAD(1),
    .PORTSIZE_proxy_sel_LOAD(2),
    .BITSIZE_proxy_sel_STORE(1),
    .PORTSIZE_proxy_sel_STORE(2),
    .BITSIZE_proxy_out1(32),
    .PORTSIZE_proxy_out1(2)) array_428675_0 (.out1({null_out_signal_array_428675_0_out1_1,
      out_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_array_428675_0}),
    .Sout_Rdata_ram({null_out_signal_array_428675_0_Sout_Rdata_ram_1,
      null_out_signal_array_428675_0_Sout_Rdata_ram_0}),
    .Sout_DataRdy({null_out_signal_array_428675_0_Sout_DataRdy_1,
      null_out_signal_array_428675_0_Sout_DataRdy_0}),
    .proxy_out1({null_out_signal_array_428675_0_proxy_out1_1,
      null_out_signal_array_428675_0_proxy_out1_0}),
    .clock(clock),
    .reset(reset),
    .in1({32'b00000000000000000000000000000000,
      out_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0}),
    .in2r({32'b00000000000000000000000000000000,
      out_reg_8_reg_8}),
    .in2w({32'b00000000000000000000000000000000,
      out_reg_8_reg_8}),
    .in3r({6'b000000,
      out_conv_out_const_8_7_6}),
    .in3w({6'b000000,
      out_conv_out_const_8_7_6}),
    .in4r({1'b0,
      out_const_9}),
    .in4w({1'b0,
      out_const_9}),
    .sel_LOAD({1'b0,
      fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD}),
    .sel_STORE({1'b0,
      fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE}),
    .S_oe_ram({1'b0,
      1'b0}),
    .S_we_ram({1'b0,
      1'b0}),
    .S_addr_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .S_Wdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .Sin_Rdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .S_data_ram_size({6'b000000,
      6'b000000}),
    .Sin_DataRdy({1'b0,
      1'b0}),
    .proxy_in1({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2r({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in2w({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .proxy_in3r({6'b000000,
      6'b000000}),
    .proxy_in3w({6'b000000,
      6'b000000}),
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
  constant_value #(.BITSIZE_out1(2),
    .value(2'b10)) const_10 (.out1(out_const_10));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b100)) const_11 (.out1(out_const_11));
  constant_value #(.BITSIZE_out1(5),
    .value(5'b10000)) const_12 (.out1(out_const_12));
  constant_value #(.BITSIZE_out1(15),
    .value(15'b100000000000000)) const_13 (.out1(out_const_13));
  constant_value #(.BITSIZE_out1(17),
    .value(17'b10000000000000000)) const_14 (.out1(out_const_14));
  constant_value #(.BITSIZE_out1(15),
    .value(15'b100110111010011)) const_15 (.out1(out_const_15));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b101)) const_16 (.out1(out_const_16));
  constant_value #(.BITSIZE_out1(11),
    .value(MEM_var_428584_428528)) const_17 (.out1(out_const_17));
  constant_value #(.BITSIZE_out1(11),
    .value(MEM_var_428598_428528)) const_18 (.out1(out_const_18));
  constant_value #(.BITSIZE_out1(11),
    .value(MEM_var_428638_428528)) const_19 (.out1(out_const_19));
  constant_value #(.BITSIZE_out1(32),
    .value(32'b00000000000000000000000000000000)) const_2 (.out1(out_const_2));
  constant_value #(.BITSIZE_out1(11),
    .value(MEM_var_428650_428528)) const_20 (.out1(out_const_20));
  constant_value #(.BITSIZE_out1(11),
    .value(MEM_var_428675_428528)) const_21 (.out1(out_const_21));
  constant_value #(.BITSIZE_out1(2),
    .value(2'b11)) const_22 (.out1(out_const_22));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b110)) const_23 (.out1(out_const_23));
  constant_value #(.BITSIZE_out1(3),
    .value(3'b111)) const_24 (.out1(out_const_24));
  constant_value #(.BITSIZE_out1(4),
    .value(4'b1111)) const_25 (.out1(out_const_25));
  constant_value #(.BITSIZE_out1(5),
    .value(5'b11111)) const_26 (.out1(out_const_26));
  constant_value #(.BITSIZE_out1(15),
    .value(15'b111111111111111)) const_27 (.out1(out_const_27));
  constant_value #(.BITSIZE_out1(16),
    .value(16'b1111111111111111)) const_28 (.out1(out_const_28));
  constant_value #(.BITSIZE_out1(32),
    .value(32'b11111111111111111111111111111111)) const_29 (.out1(out_const_29));
  constant_value #(.BITSIZE_out1(32),
    .value(32'b00000000000000000000000000000001)) const_3 (.out1(out_const_3));
  constant_value #(.BITSIZE_out1(32),
    .value(32'b00000000000000000000000000000010)) const_4 (.out1(out_const_4));
  constant_value #(.BITSIZE_out1(32),
    .value(32'b00000000000000000000000000000011)) const_5 (.out1(out_const_5));
  constant_value #(.BITSIZE_out1(8),
    .value(8'b00000001)) const_6 (.out1(out_const_6));
  constant_value #(.BITSIZE_out1(5),
    .value(5'b01000)) const_7 (.out1(out_const_7));
  constant_value #(.BITSIZE_out1(7),
    .value(7'b0100000)) const_8 (.out1(out_const_8));
  constant_value #(.BITSIZE_out1(1),
    .value(1'b1)) const_9 (.out1(out_const_9));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(1)) conv_in_port_ack_8_1 (.out1(out_conv_in_port_ack_8_1),
    .in1(in_port_ack));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(1)) conv_in_port_data_8_1 (.out1(out_conv_in_port_data_8_1),
    .in1(in_port_data));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(3)) conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428598_0_8_3 (.out1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428598_0_8_3),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428598_0));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(7)) conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_array_428638_0_8_7 (.out1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_array_428638_0_8_7),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_array_428638_0));
  UUdata_converter_FU #(.BITSIZE_in1(11),
    .BITSIZE_out1(32)) conv_out_const_17_11_32 (.out1(out_conv_out_const_17_11_32),
    .in1(out_const_17));
  UUdata_converter_FU #(.BITSIZE_in1(11),
    .BITSIZE_out1(32)) conv_out_const_18_11_32 (.out1(out_conv_out_const_18_11_32),
    .in1(out_const_18));
  UUdata_converter_FU #(.BITSIZE_in1(11),
    .BITSIZE_out1(32)) conv_out_const_19_11_32 (.out1(out_conv_out_const_19_11_32),
    .in1(out_const_19));
  UUdata_converter_FU #(.BITSIZE_in1(11),
    .BITSIZE_out1(32)) conv_out_const_20_11_32 (.out1(out_conv_out_const_20_11_32),
    .in1(out_const_20));
  UUdata_converter_FU #(.BITSIZE_in1(11),
    .BITSIZE_out1(32)) conv_out_const_21_11_32 (.out1(out_conv_out_const_21_11_32),
    .in1(out_const_21));
  UUdata_converter_FU #(.BITSIZE_in1(5),
    .BITSIZE_out1(6)) conv_out_const_7_5_6 (.out1(out_conv_out_const_7_5_6),
    .in1(out_const_7));
  UUdata_converter_FU #(.BITSIZE_in1(7),
    .BITSIZE_out1(6)) conv_out_const_8_7_6 (.out1(out_conv_out_const_8_7_6),
    .in1(out_const_8));
  UUdata_converter_FU #(.BITSIZE_in1(4),
    .BITSIZE_out1(8)) conv_out_reg_29_reg_29_4_8 (.out1(out_conv_out_reg_29_reg_29_4_8),
    .in1(out_reg_29_reg_29));
  UUdata_converter_FU #(.BITSIZE_in1(15),
    .BITSIZE_out1(32)) conv_out_reg_30_reg_30_15_32 (.out1(out_conv_out_reg_30_reg_30_15_32),
    .in1(out_reg_30_reg_30));
  UUdata_converter_FU #(.BITSIZE_in1(4),
    .BITSIZE_out1(8)) conv_out_reg_31_reg_31_4_8 (.out1(out_conv_out_reg_31_reg_31_4_8),
    .in1(out_reg_31_reg_31));
  ui_lshift_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(1),
    .BITSIZE_out1(4),
    .PRECISION(8)) fu_top_module_428528_428588 (.out1(out_ui_lshift_expr_FU_8_0_8_71_i0_fu_top_module_428528_428588),
    .in1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428598_0_8_3),
    .in2(out_const_9));
  ui_bit_and_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(3),
    .BITSIZE_out1(3)) fu_top_module_428528_428589 (.out1(out_ui_bit_and_expr_FU_8_0_8_45_i0_fu_top_module_428528_428589),
    .in1(out_ui_rshift_expr_FU_8_0_8_91_i0_fu_top_module_428528_429084),
    .in2(out_const_24));
  ui_bit_ior_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_in2(1),
    .BITSIZE_out1(4)) fu_top_module_428528_428590 (.out1(out_ui_bit_ior_expr_FU_0_8_8_55_i0_fu_top_module_428528_428590),
    .in1(out_ui_lshift_expr_FU_8_0_8_72_i0_fu_top_module_428528_429091),
    .in2(out_reg_0_reg_0));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428592 (.out1(out_UUdata_converter_FU_13_i0_fu_top_module_428528_428592),
    .in1(out_lut_expr_FU_12_i0_fu_top_module_428528_428825));
  read_cond_FU #(.BITSIZE_in1(1)) fu_top_module_428528_428593 (.out1(out_read_cond_FU_14_i0_fu_top_module_428528_428593),
    .in1(out_reg_32_reg_32));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428611 (.out1(out_UUdata_converter_FU_32_i0_fu_top_module_428528_428611),
    .in1(out_ui_extract_bit_expr_FU_7_i0_fu_top_module_428528_429277));
  ui_lshift_expr_FU #(.BITSIZE_in1(7),
    .BITSIZE_in2(1),
    .BITSIZE_out1(8),
    .PRECISION(8)) fu_top_module_428528_428626 (.out1(out_ui_lshift_expr_FU_8_0_8_71_i1_fu_top_module_428528_428626),
    .in1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_array_428638_0_8_7),
    .in2(out_const_9));
  ui_bit_ior_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1),
    .BITSIZE_out1(8)) fu_top_module_428528_428627 (.out1(out_ui_bit_ior_expr_FU_0_8_8_56_i0_fu_top_module_428528_428627),
    .in1(out_ui_lshift_expr_FU_8_0_8_71_i1_fu_top_module_428528_428626),
    .in2(out_reg_0_reg_0));
  ui_plus_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1),
    .BITSIZE_out1(8)) fu_top_module_428528_428630 (.out1(out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_array_428650_0),
    .in2(out_const_9));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428632 (.out1(out_UUdata_converter_FU_25_i0_fu_top_module_428528_428632),
    .in1(out_lut_expr_FU_24_i0_fu_top_module_428528_428849));
  read_cond_FU #(.BITSIZE_in1(1)) fu_top_module_428528_428633 (.out1(out_read_cond_FU_27_i0_fu_top_module_428528_428633),
    .in1(out_reg_28_reg_28));
  ui_plus_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(32),
    .BITSIZE_out1(32)) fu_top_module_428528_428663 (.out1(out_ui_plus_expr_FU_32_0_32_78_i0_fu_top_module_428528_428663),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_array_428675_0),
    .in2(out_const_29));
  ui_rshift_expr_FU #(.BITSIZE_in1(14),
    .BITSIZE_in2(3),
    .BITSIZE_out1(8),
    .PRECISION(32)) fu_top_module_428528_428664 (.out1(out_ui_rshift_expr_FU_16_0_16_82_i0_fu_top_module_428528_428664),
    .in1(out_ui_lshift_expr_FU_16_0_16_65_i1_fu_top_module_428528_429186),
    .in2(out_const_23));
  UUdata_converter_FU #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) fu_top_module_428528_428665 (.out1(out_UUdata_converter_FU_28_i0_fu_top_module_428528_428665),
    .in1(out_ui_rshift_expr_FU_16_0_16_82_i0_fu_top_module_428528_428664));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428667 (.out1(out_UUdata_converter_FU_29_i0_fu_top_module_428528_428667),
    .in1(out_ui_gt_expr_FU_32_0_32_61_i0_fu_top_module_428528_428919));
  read_cond_FU #(.BITSIZE_in1(1)) fu_top_module_428528_428668 (.out1(out_read_cond_FU_30_i0_fu_top_module_428528_428668),
    .in1(out_reg_13_reg_13));
  UUdata_converter_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428694 (.out1(out_UUdata_converter_FU_36_i0_fu_top_module_428528_428694),
    .in1(out_lut_expr_FU_35_i0_fu_top_module_428528_428973));
  read_cond_FU #(.BITSIZE_in1(1)) fu_top_module_428528_428695 (.out1(out_read_cond_FU_31_i0_fu_top_module_428528_428695),
    .in1(out_reg_1_reg_1));
  ui_bit_and_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(4),
    .BITSIZE_out1(4)) fu_top_module_428528_428750 (.out1(out_ui_bit_and_expr_FU_8_0_8_46_i0_fu_top_module_428528_428750),
    .in1(out_ui_bit_ior_expr_FU_0_8_8_56_i0_fu_top_module_428528_428627),
    .in2(out_const_25));
  UUdata_converter_FU #(.BITSIZE_in1(5),
    .BITSIZE_out1(5)) fu_top_module_428528_428757 (.out1(out_UUdata_converter_FU_26_i0_fu_top_module_428528_428757),
    .in1(out_ui_plus_expr_FU_8_0_8_80_i1_fu_top_module_428528_428761));
  ui_plus_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_in2(1),
    .BITSIZE_out1(5)) fu_top_module_428528_428761 (.out1(out_ui_plus_expr_FU_8_0_8_80_i1_fu_top_module_428528_428761),
    .in1(out_ui_bit_and_expr_FU_8_0_8_46_i0_fu_top_module_428528_428750),
    .in2(out_const_9));
  multi_read_cond_FU #(.BITSIZE_in1(1),
    .PORTSIZE_in1(4),
    .BITSIZE_out1(4)) fu_top_module_428528_428791 (.out1(out_multi_read_cond_FU_41_i0_fu_top_module_428528_428791),
    .in1({out_reg_5_reg_5,
      out_reg_4_reg_4,
      out_reg_3_reg_3,
      out_reg_2_reg_2}));
  ui_eq_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428800 (.out1(out_ui_eq_expr_FU_32_0_32_57_i0_fu_top_module_428528_428800),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428584_0),
    .in2(out_const_0));
  ui_eq_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428803 (.out1(out_ui_eq_expr_FU_32_0_32_58_i0_fu_top_module_428528_428803),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428584_0),
    .in2(out_const_9));
  ui_eq_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(2),
    .BITSIZE_out1(1)) fu_top_module_428528_428806 (.out1(out_ui_eq_expr_FU_32_0_32_59_i0_fu_top_module_428528_428806),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428584_0),
    .in2(out_const_10));
  ui_eq_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(2),
    .BITSIZE_out1(1)) fu_top_module_428528_428809 (.out1(out_ui_eq_expr_FU_32_0_32_60_i0_fu_top_module_428528_428809),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_array_428584_0),
    .in2(out_const_22));
  lut_expr_FU #(.BITSIZE_in1(15),
    .BITSIZE_out1(1)) fu_top_module_428528_428825 (.out1(out_lut_expr_FU_12_i0_fu_top_module_428528_428825),
    .in1(out_const_13),
    .in2(out_ui_extract_bit_expr_FU_9_i0_fu_top_module_428528_429346),
    .in3(out_ui_extract_bit_expr_FU_10_i0_fu_top_module_428528_429350),
    .in4(out_ui_extract_bit_expr_FU_11_i0_fu_top_module_428528_429354),
    .in5(out_reg_11_reg_11),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  lut_expr_FU #(.BITSIZE_in1(17),
    .BITSIZE_out1(1)) fu_top_module_428528_428849 (.out1(out_lut_expr_FU_24_i0_fu_top_module_428528_428849),
    .in1(out_const_14),
    .in2(out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428528_429257),
    .in3(out_ui_extract_bit_expr_FU_21_i0_fu_top_module_428528_429261),
    .in4(out_ui_extract_bit_expr_FU_22_i0_fu_top_module_428528_429265),
    .in5(out_ui_extract_bit_expr_FU_23_i0_fu_top_module_428528_429269),
    .in6(out_lut_expr_FU_19_i0_fu_top_module_428528_429252),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  addr_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) fu_top_module_428528_428853 (.out1(out_addr_expr_FU_39_i0_fu_top_module_428528_428853),
    .in1(out_conv_out_const_19_11_32));
  addr_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) fu_top_module_428528_428861 (.out1(out_addr_expr_FU_40_i0_fu_top_module_428528_428861),
    .in1(out_conv_out_const_20_11_32));
  ui_bit_and_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(16),
    .BITSIZE_out1(16)) fu_top_module_428528_428874 (.out1(out_ui_bit_and_expr_FU_16_0_16_43_i0_fu_top_module_428528_428874),
    .in1(out_ui_plus_expr_FU_32_0_32_78_i0_fu_top_module_428528_428663),
    .in2(out_const_28));
  ui_rshift_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(5),
    .BITSIZE_out1(16),
    .PRECISION(32)) fu_top_module_428528_428877 (.out1(out_ui_rshift_expr_FU_32_0_32_87_i0_fu_top_module_428528_428877),
    .in1(out_ui_plus_expr_FU_32_0_32_78_i0_fu_top_module_428528_428663),
    .in2(out_const_12));
  ui_mult_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(15),
    .BITSIZE_out1(31),
    .PIPE_PARAMETER(0)) fu_top_module_428528_428881 (.out1(out_ui_mult_expr_FU_16_16_16_0_76_i0_fu_top_module_428528_428881),
    .clock(clock),
    .in1(out_reg_14_reg_14),
    .in2(out_const_15));
  ui_rshift_expr_FU #(.BITSIZE_in1(31),
    .BITSIZE_in2(5),
    .BITSIZE_out1(15),
    .PRECISION(32)) fu_top_module_428528_428884 (.out1(out_ui_rshift_expr_FU_32_0_32_87_i1_fu_top_module_428528_428884),
    .in1(out_ui_mult_expr_FU_16_16_16_0_76_i0_fu_top_module_428528_428881),
    .in2(out_const_12));
  ui_mult_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(15),
    .BITSIZE_out1(30),
    .PIPE_PARAMETER(0)) fu_top_module_428528_428887 (.out1(out_ui_mult_expr_FU_16_16_16_0_76_i1_fu_top_module_428528_428887),
    .clock(clock),
    .in1(out_reg_15_reg_15),
    .in2(out_const_15));
  ui_plus_expr_FU #(.BITSIZE_in1(15),
    .BITSIZE_in2(30),
    .BITSIZE_out1(30)) fu_top_module_428528_428890 (.out1(out_ui_plus_expr_FU_32_32_32_79_i0_fu_top_module_428528_428890),
    .in1(out_ui_rshift_expr_FU_32_0_32_87_i1_fu_top_module_428528_428884),
    .in2(out_ui_mult_expr_FU_16_16_16_0_76_i1_fu_top_module_428528_428887));
  ui_bit_and_expr_FU #(.BITSIZE_in1(15),
    .BITSIZE_in2(15),
    .BITSIZE_out1(15)) fu_top_module_428528_428893 (.out1(out_ui_bit_and_expr_FU_16_0_16_44_i0_fu_top_module_428528_428893),
    .in1(out_ui_rshift_expr_FU_32_0_32_90_i1_fu_top_module_428528_429207),
    .in2(out_const_27));
  ui_rshift_expr_FU #(.BITSIZE_in1(30),
    .BITSIZE_in2(5),
    .BITSIZE_out1(14),
    .PRECISION(32)) fu_top_module_428528_428896 (.out1(out_ui_rshift_expr_FU_32_0_32_87_i2_fu_top_module_428528_428896),
    .in1(out_ui_plus_expr_FU_32_32_32_79_i0_fu_top_module_428528_428890),
    .in2(out_const_12));
  ui_rshift_expr_FU #(.BITSIZE_in1(30),
    .BITSIZE_in2(5),
    .BITSIZE_out1(14),
    .PRECISION(32)) fu_top_module_428528_428906 (.out1(out_ui_rshift_expr_FU_32_0_32_87_i3_fu_top_module_428528_428906),
    .in1(out_ui_lshift_expr_FU_32_0_32_70_i1_fu_top_module_428528_429143),
    .in2(out_const_12));
  ui_plus_expr_FU #(.BITSIZE_in1(14),
    .BITSIZE_in2(14),
    .BITSIZE_out1(14)) fu_top_module_428528_428912 (.out1(out_ui_plus_expr_FU_16_16_16_77_i0_fu_top_module_428528_428912),
    .in1(out_ui_rshift_expr_FU_32_0_32_87_i3_fu_top_module_428528_428906),
    .in2(out_reg_21_reg_21));
  ui_gt_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_in2(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428919 (.out1(out_ui_gt_expr_FU_32_0_32_61_i0_fu_top_module_428528_428919),
    .in1(out_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_array_428675_0),
    .in2(out_const_9));
  addr_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) fu_top_module_428528_428923 (.out1(out_addr_expr_FU_38_i0_fu_top_module_428528_428923),
    .in1(out_conv_out_const_21_11_32));
  ui_lshift_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(3),
    .BITSIZE_out1(21),
    .PRECISION(32)) fu_top_module_428528_428929 (.out1(out_ui_lshift_expr_FU_32_0_32_67_i0_fu_top_module_428528_428929),
    .in1(out_ui_bit_and_expr_FU_16_0_16_43_i0_fu_top_module_428528_428874),
    .in2(out_const_16));
  ui_bit_ior_concat_expr_FU #(.BITSIZE_in1(22),
    .BITSIZE_in2(5),
    .BITSIZE_in3(3),
    .BITSIZE_out1(22),
    .OFFSET_PARAMETER(5)) fu_top_module_428528_428932 (.out1(out_ui_bit_ior_concat_expr_FU_50_i0_fu_top_module_428528_428932),
    .in1(out_ui_lshift_expr_FU_32_0_32_67_i1_fu_top_module_428528_429104),
    .in2(out_ui_bit_and_expr_FU_8_0_8_47_i0_fu_top_module_428528_429109),
    .in3(out_const_16));
  ui_lshift_expr_FU #(.BITSIZE_in1(22),
    .BITSIZE_in2(2),
    .BITSIZE_out1(24),
    .PRECISION(32)) fu_top_module_428528_428936 (.out1(out_ui_lshift_expr_FU_32_0_32_68_i0_fu_top_module_428528_428936),
    .in1(out_ui_bit_ior_concat_expr_FU_50_i0_fu_top_module_428528_428932),
    .in2(out_const_10));
  ui_minus_expr_FU #(.BITSIZE_in1(24),
    .BITSIZE_in2(16),
    .BITSIZE_out1(25)) fu_top_module_428528_428939 (.out1(out_ui_minus_expr_FU_32_32_32_74_i0_fu_top_module_428528_428939),
    .in1(out_ui_lshift_expr_FU_32_0_32_68_i0_fu_top_module_428528_428936),
    .in2(out_ui_bit_and_expr_FU_16_0_16_43_i0_fu_top_module_428528_428874));
  ui_lshift_expr_FU #(.BITSIZE_in1(25),
    .BITSIZE_in2(3),
    .BITSIZE_out1(29),
    .PRECISION(32)) fu_top_module_428528_428943 (.out1(out_ui_lshift_expr_FU_32_0_32_69_i0_fu_top_module_428528_428943),
    .in1(out_ui_minus_expr_FU_32_32_32_74_i0_fu_top_module_428528_428939),
    .in2(out_const_11));
  ui_bit_ior_concat_expr_FU #(.BITSIZE_in1(29),
    .BITSIZE_in2(4),
    .BITSIZE_in3(3),
    .BITSIZE_out1(29),
    .OFFSET_PARAMETER(4)) fu_top_module_428528_428946 (.out1(out_ui_bit_ior_concat_expr_FU_51_i0_fu_top_module_428528_428946),
    .in1(out_ui_lshift_expr_FU_32_0_32_69_i1_fu_top_module_428528_429124),
    .in2(out_reg_18_reg_18),
    .in3(out_const_11));
  ui_lshift_expr_FU #(.BITSIZE_in1(29),
    .BITSIZE_in2(1),
    .BITSIZE_out1(30),
    .PRECISION(32)) fu_top_module_428528_428950 (.out1(out_ui_lshift_expr_FU_32_0_32_70_i0_fu_top_module_428528_428950),
    .in1(out_ui_bit_ior_concat_expr_FU_51_i0_fu_top_module_428528_428946),
    .in2(out_const_9));
  ui_lshift_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(3),
    .BITSIZE_out1(7),
    .PRECISION(32)) fu_top_module_428528_428953 (.out1(out_ui_lshift_expr_FU_16_0_16_62_i0_fu_top_module_428528_428953),
    .in1(out_ui_rshift_expr_FU_32_0_32_87_i0_fu_top_module_428528_428877),
    .in2(out_const_16));
  ui_bit_ior_concat_expr_FU #(.BITSIZE_in1(7),
    .BITSIZE_in2(5),
    .BITSIZE_in3(3),
    .BITSIZE_out1(7),
    .OFFSET_PARAMETER(5)) fu_top_module_428528_428956 (.out1(out_ui_bit_ior_concat_expr_FU_52_i0_fu_top_module_428528_428956),
    .in1(out_ui_lshift_expr_FU_8_0_8_73_i0_fu_top_module_428528_429154),
    .in2(out_ui_bit_and_expr_FU_8_0_8_47_i1_fu_top_module_428528_429157),
    .in3(out_const_16));
  ui_lshift_expr_FU #(.BITSIZE_in1(7),
    .BITSIZE_in2(2),
    .BITSIZE_out1(9),
    .PRECISION(32)) fu_top_module_428528_428959 (.out1(out_ui_lshift_expr_FU_16_0_16_63_i0_fu_top_module_428528_428959),
    .in1(out_ui_bit_ior_concat_expr_FU_52_i0_fu_top_module_428528_428956),
    .in2(out_const_10));
  ui_minus_expr_FU #(.BITSIZE_in1(9),
    .BITSIZE_in2(16),
    .BITSIZE_out1(9)) fu_top_module_428528_428962 (.out1(out_ui_minus_expr_FU_8_8_8_75_i0_fu_top_module_428528_428962),
    .in1(out_ui_lshift_expr_FU_16_0_16_63_i0_fu_top_module_428528_428959),
    .in2(out_ui_rshift_expr_FU_32_0_32_87_i0_fu_top_module_428528_428877));
  ui_lshift_expr_FU #(.BITSIZE_in1(9),
    .BITSIZE_in2(3),
    .BITSIZE_out1(13),
    .PRECISION(32)) fu_top_module_428528_428965 (.out1(out_ui_lshift_expr_FU_16_0_16_64_i0_fu_top_module_428528_428965),
    .in1(out_ui_minus_expr_FU_8_8_8_75_i0_fu_top_module_428528_428962),
    .in2(out_const_11));
  ui_bit_ior_concat_expr_FU #(.BITSIZE_in1(13),
    .BITSIZE_in2(4),
    .BITSIZE_in3(3),
    .BITSIZE_out1(13),
    .OFFSET_PARAMETER(4)) fu_top_module_428528_428968 (.out1(out_ui_bit_ior_concat_expr_FU_53_i0_fu_top_module_428528_428968),
    .in1(out_ui_lshift_expr_FU_16_0_16_64_i1_fu_top_module_428528_429169),
    .in2(out_reg_20_reg_20),
    .in3(out_const_11));
  ui_lshift_expr_FU #(.BITSIZE_in1(13),
    .BITSIZE_in2(1),
    .BITSIZE_out1(14),
    .PRECISION(32)) fu_top_module_428528_428971 (.out1(out_ui_lshift_expr_FU_16_0_16_65_i0_fu_top_module_428528_428971),
    .in1(out_ui_bit_ior_concat_expr_FU_53_i0_fu_top_module_428528_428968),
    .in2(out_const_9));
  lut_expr_FU #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) fu_top_module_428528_428973 (.out1(out_lut_expr_FU_35_i0_fu_top_module_428528_428973),
    .in1(out_const_9),
    .in2(out_ui_extract_bit_expr_FU_34_i0_fu_top_module_428528_429273),
    .in3(1'b0),
    .in4(1'b0),
    .in5(1'b0),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  addr_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) fu_top_module_428528_428980 (.out1(out_addr_expr_FU_33_i0_fu_top_module_428528_428980),
    .in1(out_conv_out_const_17_11_32));
  ui_lshift_expr_FU #(.BITSIZE_in1(5),
    .BITSIZE_in2(3),
    .BITSIZE_out1(9),
    .PRECISION(32)) fu_top_module_428528_429008 (.out1(out_ui_lshift_expr_FU_16_0_16_62_i1_fu_top_module_428528_429008),
    .in1(out_UUdata_converter_FU_26_i0_fu_top_module_428528_428757),
    .in2(out_const_16));
  ui_minus_expr_FU #(.BITSIZE_in1(9),
    .BITSIZE_in2(5),
    .BITSIZE_out1(9)) fu_top_module_428528_429011 (.out1(out_ui_minus_expr_FU_8_8_8_75_i1_fu_top_module_428528_429011),
    .in1(out_ui_lshift_expr_FU_16_0_16_62_i1_fu_top_module_428528_429008),
    .in2(out_UUdata_converter_FU_26_i0_fu_top_module_428528_428757));
  ui_lshift_expr_FU #(.BITSIZE_in1(9),
    .BITSIZE_in2(2),
    .BITSIZE_out1(11),
    .PRECISION(32)) fu_top_module_428528_429014 (.out1(out_ui_lshift_expr_FU_16_0_16_63_i1_fu_top_module_428528_429014),
    .in1(out_ui_minus_expr_FU_8_8_8_75_i1_fu_top_module_428528_429011),
    .in2(out_const_10));
  ui_bit_ior_concat_expr_FU #(.BITSIZE_in1(12),
    .BITSIZE_in2(2),
    .BITSIZE_in3(2),
    .BITSIZE_out1(12),
    .OFFSET_PARAMETER(2)) fu_top_module_428528_429017 (.out1(out_ui_bit_ior_concat_expr_FU_54_i0_fu_top_module_428528_429017),
    .in1(out_ui_lshift_expr_FU_16_0_16_63_i2_fu_top_module_428528_429199),
    .in2(out_ui_bit_and_expr_FU_8_0_8_49_i0_fu_top_module_428528_429203),
    .in3(out_const_10));
  ui_lshift_expr_FU #(.BITSIZE_in1(12),
    .BITSIZE_in2(2),
    .BITSIZE_out1(15),
    .PRECISION(32)) fu_top_module_428528_429021 (.out1(out_ui_lshift_expr_FU_16_0_16_66_i0_fu_top_module_428528_429021),
    .in1(out_ui_bit_ior_concat_expr_FU_54_i0_fu_top_module_428528_429017),
    .in2(out_const_22));
  addr_expr_FU #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) fu_top_module_428528_429062 (.out1(out_addr_expr_FU_37_i0_fu_top_module_428528_429062),
    .in1(out_conv_out_const_18_11_32));
  ui_rshift_expr_FU #(.BITSIZE_in1(4),
    .BITSIZE_in2(1),
    .BITSIZE_out1(3),
    .PRECISION(8)) fu_top_module_428528_429084 (.out1(out_ui_rshift_expr_FU_8_0_8_91_i0_fu_top_module_428528_429084),
    .in1(out_ui_lshift_expr_FU_8_0_8_71_i0_fu_top_module_428528_428588),
    .in2(out_const_9));
  ui_lshift_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(1),
    .BITSIZE_out1(4),
    .PRECISION(8)) fu_top_module_428528_429091 (.out1(out_ui_lshift_expr_FU_8_0_8_72_i0_fu_top_module_428528_429091),
    .in1(out_ui_bit_and_expr_FU_8_0_8_45_i0_fu_top_module_428528_428589),
    .in2(out_const_9));
  ui_rshift_expr_FU #(.BITSIZE_in1(21),
    .BITSIZE_in2(3),
    .BITSIZE_out1(16),
    .PRECISION(32)) fu_top_module_428528_429094 (.out1(out_ui_rshift_expr_FU_32_0_32_88_i0_fu_top_module_428528_429094),
    .in1(out_ui_lshift_expr_FU_32_0_32_67_i0_fu_top_module_428528_428929),
    .in2(out_const_16));
  ui_rshift_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(3),
    .BITSIZE_out1(11),
    .PRECISION(32)) fu_top_module_428528_429097 (.out1(out_ui_rshift_expr_FU_16_0_16_83_i0_fu_top_module_428528_429097),
    .in1(out_ui_bit_and_expr_FU_16_0_16_43_i0_fu_top_module_428528_428874),
    .in2(out_const_16));
  ui_plus_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(11),
    .BITSIZE_out1(17)) fu_top_module_428528_429100 (.out1(out_ui_plus_expr_FU_16_16_16_77_i1_fu_top_module_428528_429100),
    .in1(out_ui_rshift_expr_FU_32_0_32_88_i0_fu_top_module_428528_429094),
    .in2(out_ui_rshift_expr_FU_16_0_16_83_i0_fu_top_module_428528_429097));
  ui_lshift_expr_FU #(.BITSIZE_in1(17),
    .BITSIZE_in2(3),
    .BITSIZE_out1(22),
    .PRECISION(32)) fu_top_module_428528_429104 (.out1(out_ui_lshift_expr_FU_32_0_32_67_i1_fu_top_module_428528_429104),
    .in1(out_ui_plus_expr_FU_16_16_16_77_i1_fu_top_module_428528_429100),
    .in2(out_const_16));
  ui_bit_and_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(5),
    .BITSIZE_out1(5)) fu_top_module_428528_429109 (.out1(out_ui_bit_and_expr_FU_8_0_8_47_i0_fu_top_module_428528_429109),
    .in1(out_ui_bit_and_expr_FU_16_0_16_43_i0_fu_top_module_428528_428874),
    .in2(out_const_26));
  ui_rshift_expr_FU #(.BITSIZE_in1(29),
    .BITSIZE_in2(3),
    .BITSIZE_out1(25),
    .PRECISION(32)) fu_top_module_428528_429114 (.out1(out_ui_rshift_expr_FU_32_0_32_89_i0_fu_top_module_428528_429114),
    .in1(out_ui_lshift_expr_FU_32_0_32_69_i0_fu_top_module_428528_428943),
    .in2(out_const_11));
  ui_rshift_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(3),
    .BITSIZE_out1(12),
    .PRECISION(32)) fu_top_module_428528_429118 (.out1(out_ui_rshift_expr_FU_16_0_16_84_i0_fu_top_module_428528_429118),
    .in1(out_ui_bit_and_expr_FU_16_0_16_43_i0_fu_top_module_428528_428874),
    .in2(out_const_11));
  ui_plus_expr_FU #(.BITSIZE_in1(25),
    .BITSIZE_in2(12),
    .BITSIZE_out1(25)) fu_top_module_428528_429121 (.out1(out_ui_plus_expr_FU_32_32_32_79_i1_fu_top_module_428528_429121),
    .in1(out_reg_16_reg_16),
    .in2(out_reg_17_reg_17));
  ui_lshift_expr_FU #(.BITSIZE_in1(25),
    .BITSIZE_in2(3),
    .BITSIZE_out1(29),
    .PRECISION(32)) fu_top_module_428528_429124 (.out1(out_ui_lshift_expr_FU_32_0_32_69_i1_fu_top_module_428528_429124),
    .in1(out_ui_plus_expr_FU_32_32_32_79_i1_fu_top_module_428528_429121),
    .in2(out_const_11));
  ui_bit_and_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(4),
    .BITSIZE_out1(4)) fu_top_module_428528_429129 (.out1(out_ui_bit_and_expr_FU_8_0_8_48_i0_fu_top_module_428528_429129),
    .in1(out_ui_bit_and_expr_FU_16_0_16_43_i0_fu_top_module_428528_428874),
    .in2(out_const_25));
  ui_rshift_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(1),
    .BITSIZE_out1(15),
    .PRECISION(32)) fu_top_module_428528_429133 (.out1(out_ui_rshift_expr_FU_16_0_16_85_i0_fu_top_module_428528_429133),
    .in1(out_ui_lshift_expr_FU_16_0_16_65_i2_fu_top_module_428528_429211),
    .in2(out_const_9));
  ui_rshift_expr_FU #(.BITSIZE_in1(30),
    .BITSIZE_in2(1),
    .BITSIZE_out1(29),
    .PRECISION(32)) fu_top_module_428528_429137 (.out1(out_ui_rshift_expr_FU_32_0_32_90_i0_fu_top_module_428528_429137),
    .in1(out_ui_lshift_expr_FU_32_0_32_70_i0_fu_top_module_428528_428950),
    .in2(out_const_9));
  ui_plus_expr_FU #(.BITSIZE_in1(15),
    .BITSIZE_in2(29),
    .BITSIZE_out1(29)) fu_top_module_428528_429140 (.out1(out_ui_plus_expr_FU_32_32_32_79_i2_fu_top_module_428528_429140),
    .in1(out_reg_22_reg_22),
    .in2(out_reg_23_reg_23));
  ui_lshift_expr_FU #(.BITSIZE_in1(29),
    .BITSIZE_in2(1),
    .BITSIZE_out1(30),
    .PRECISION(32)) fu_top_module_428528_429143 (.out1(out_ui_lshift_expr_FU_32_0_32_70_i1_fu_top_module_428528_429143),
    .in1(out_ui_plus_expr_FU_32_32_32_79_i2_fu_top_module_428528_429140),
    .in2(out_const_9));
  ui_rshift_expr_FU #(.BITSIZE_in1(7),
    .BITSIZE_in2(3),
    .BITSIZE_out1(2),
    .PRECISION(32)) fu_top_module_428528_429146 (.out1(out_ui_rshift_expr_FU_8_0_8_92_i0_fu_top_module_428528_429146),
    .in1(out_ui_lshift_expr_FU_16_0_16_62_i0_fu_top_module_428528_428953),
    .in2(out_const_16));
  ui_rshift_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(3),
    .BITSIZE_out1(2),
    .PRECISION(32)) fu_top_module_428528_429149 (.out1(out_ui_rshift_expr_FU_16_0_16_83_i1_fu_top_module_428528_429149),
    .in1(out_ui_rshift_expr_FU_32_0_32_87_i0_fu_top_module_428528_428877),
    .in2(out_const_16));
  ui_plus_expr_FU #(.BITSIZE_in1(2),
    .BITSIZE_in2(2),
    .BITSIZE_out1(2)) fu_top_module_428528_429151 (.out1(out_ui_plus_expr_FU_8_8_8_81_i0_fu_top_module_428528_429151),
    .in1(out_ui_rshift_expr_FU_8_0_8_92_i0_fu_top_module_428528_429146),
    .in2(out_ui_rshift_expr_FU_16_0_16_83_i1_fu_top_module_428528_429149));
  ui_lshift_expr_FU #(.BITSIZE_in1(2),
    .BITSIZE_in2(3),
    .BITSIZE_out1(7),
    .PRECISION(32)) fu_top_module_428528_429154 (.out1(out_ui_lshift_expr_FU_8_0_8_73_i0_fu_top_module_428528_429154),
    .in1(out_ui_plus_expr_FU_8_8_8_81_i0_fu_top_module_428528_429151),
    .in2(out_const_16));
  ui_bit_and_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(5),
    .BITSIZE_out1(5)) fu_top_module_428528_429157 (.out1(out_ui_bit_and_expr_FU_8_0_8_47_i1_fu_top_module_428528_429157),
    .in1(out_ui_rshift_expr_FU_32_0_32_87_i0_fu_top_module_428528_428877),
    .in2(out_const_26));
  ui_rshift_expr_FU #(.BITSIZE_in1(13),
    .BITSIZE_in2(3),
    .BITSIZE_out1(9),
    .PRECISION(32)) fu_top_module_428528_429161 (.out1(out_ui_rshift_expr_FU_16_0_16_84_i1_fu_top_module_428528_429161),
    .in1(out_ui_lshift_expr_FU_16_0_16_64_i0_fu_top_module_428528_428965),
    .in2(out_const_11));
  ui_rshift_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(3),
    .BITSIZE_out1(9),
    .PRECISION(32)) fu_top_module_428528_429164 (.out1(out_ui_rshift_expr_FU_16_0_16_84_i2_fu_top_module_428528_429164),
    .in1(out_ui_rshift_expr_FU_32_0_32_87_i0_fu_top_module_428528_428877),
    .in2(out_const_11));
  ui_plus_expr_FU #(.BITSIZE_in1(9),
    .BITSIZE_in2(9),
    .BITSIZE_out1(9)) fu_top_module_428528_429166 (.out1(out_ui_plus_expr_FU_8_8_8_81_i1_fu_top_module_428528_429166),
    .in1(out_ui_rshift_expr_FU_16_0_16_84_i1_fu_top_module_428528_429161),
    .in2(out_ui_rshift_expr_FU_16_0_16_84_i2_fu_top_module_428528_429164));
  ui_lshift_expr_FU #(.BITSIZE_in1(9),
    .BITSIZE_in2(3),
    .BITSIZE_out1(13),
    .PRECISION(32)) fu_top_module_428528_429169 (.out1(out_ui_lshift_expr_FU_16_0_16_64_i1_fu_top_module_428528_429169),
    .in1(out_reg_19_reg_19),
    .in2(out_const_11));
  ui_bit_and_expr_FU #(.BITSIZE_in1(16),
    .BITSIZE_in2(4),
    .BITSIZE_out1(4)) fu_top_module_428528_429172 (.out1(out_ui_bit_and_expr_FU_8_0_8_48_i1_fu_top_module_428528_429172),
    .in1(out_ui_rshift_expr_FU_32_0_32_87_i0_fu_top_module_428528_428877),
    .in2(out_const_25));
  ui_rshift_expr_FU #(.BITSIZE_in1(14),
    .BITSIZE_in2(1),
    .BITSIZE_out1(13),
    .PRECISION(32)) fu_top_module_428528_429176 (.out1(out_ui_rshift_expr_FU_16_0_16_85_i1_fu_top_module_428528_429176),
    .in1(out_ui_plus_expr_FU_16_16_16_77_i0_fu_top_module_428528_428912),
    .in2(out_const_9));
  ui_rshift_expr_FU #(.BITSIZE_in1(14),
    .BITSIZE_in2(1),
    .BITSIZE_out1(13),
    .PRECISION(32)) fu_top_module_428528_429180 (.out1(out_ui_rshift_expr_FU_16_0_16_85_i2_fu_top_module_428528_429180),
    .in1(out_ui_lshift_expr_FU_16_0_16_65_i0_fu_top_module_428528_428971),
    .in2(out_const_9));
  ui_plus_expr_FU #(.BITSIZE_in1(13),
    .BITSIZE_in2(13),
    .BITSIZE_out1(13)) fu_top_module_428528_429183 (.out1(out_ui_plus_expr_FU_16_16_16_77_i2_fu_top_module_428528_429183),
    .in1(out_ui_rshift_expr_FU_16_0_16_85_i1_fu_top_module_428528_429176),
    .in2(out_reg_24_reg_24));
  ui_lshift_expr_FU #(.BITSIZE_in1(13),
    .BITSIZE_in2(1),
    .BITSIZE_out1(14),
    .PRECISION(32)) fu_top_module_428528_429186 (.out1(out_ui_lshift_expr_FU_16_0_16_65_i1_fu_top_module_428528_429186),
    .in1(out_ui_plus_expr_FU_16_16_16_77_i2_fu_top_module_428528_429183),
    .in2(out_const_9));
  ui_rshift_expr_FU #(.BITSIZE_in1(11),
    .BITSIZE_in2(2),
    .BITSIZE_out1(9),
    .PRECISION(32)) fu_top_module_428528_429189 (.out1(out_ui_rshift_expr_FU_16_0_16_86_i0_fu_top_module_428528_429189),
    .in1(out_ui_lshift_expr_FU_16_0_16_63_i1_fu_top_module_428528_429014),
    .in2(out_const_10));
  ui_rshift_expr_FU #(.BITSIZE_in1(5),
    .BITSIZE_in2(2),
    .BITSIZE_out1(3),
    .PRECISION(32)) fu_top_module_428528_429193 (.out1(out_ui_rshift_expr_FU_8_0_8_93_i0_fu_top_module_428528_429193),
    .in1(out_UUdata_converter_FU_26_i0_fu_top_module_428528_428757),
    .in2(out_const_10));
  ui_plus_expr_FU #(.BITSIZE_in1(9),
    .BITSIZE_in2(3),
    .BITSIZE_out1(10)) fu_top_module_428528_429196 (.out1(out_ui_plus_expr_FU_16_16_16_77_i3_fu_top_module_428528_429196),
    .in1(out_ui_rshift_expr_FU_16_0_16_86_i0_fu_top_module_428528_429189),
    .in2(out_ui_rshift_expr_FU_8_0_8_93_i0_fu_top_module_428528_429193));
  ui_lshift_expr_FU #(.BITSIZE_in1(10),
    .BITSIZE_in2(2),
    .BITSIZE_out1(12),
    .PRECISION(32)) fu_top_module_428528_429199 (.out1(out_ui_lshift_expr_FU_16_0_16_63_i2_fu_top_module_428528_429199),
    .in1(out_ui_plus_expr_FU_16_16_16_77_i3_fu_top_module_428528_429196),
    .in2(out_const_10));
  ui_bit_and_expr_FU #(.BITSIZE_in1(5),
    .BITSIZE_in2(2),
    .BITSIZE_out1(2)) fu_top_module_428528_429203 (.out1(out_ui_bit_and_expr_FU_8_0_8_49_i0_fu_top_module_428528_429203),
    .in1(out_UUdata_converter_FU_26_i0_fu_top_module_428528_428757),
    .in2(out_const_22));
  ui_rshift_expr_FU #(.BITSIZE_in1(30),
    .BITSIZE_in2(1),
    .BITSIZE_out1(15),
    .PRECISION(32)) fu_top_module_428528_429207 (.out1(out_ui_rshift_expr_FU_32_0_32_90_i1_fu_top_module_428528_429207),
    .in1(out_ui_plus_expr_FU_32_32_32_79_i0_fu_top_module_428528_428890),
    .in2(out_const_9));
  ui_lshift_expr_FU #(.BITSIZE_in1(15),
    .BITSIZE_in2(1),
    .BITSIZE_out1(16),
    .PRECISION(32)) fu_top_module_428528_429211 (.out1(out_ui_lshift_expr_FU_16_0_16_65_i2_fu_top_module_428528_429211),
    .in1(out_ui_bit_and_expr_FU_16_0_16_44_i0_fu_top_module_428528_428893),
    .in2(out_const_9));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428528_429240 (.out1(out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428528_429240),
    .in1(out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(1)) fu_top_module_428528_429243 (.out1(out_ui_extract_bit_expr_FU_16_i0_fu_top_module_428528_429243),
    .in1(out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630),
    .in2(out_const_9));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428528_429246 (.out1(out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428528_429246),
    .in1(out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630),
    .in2(out_const_10));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(2)) fu_top_module_428528_429249 (.out1(out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428528_429249),
    .in1(out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630),
    .in2(out_const_22));
  lut_expr_FU #(.BITSIZE_in1(5),
    .BITSIZE_out1(1)) fu_top_module_428528_429252 (.out1(out_lut_expr_FU_19_i0_fu_top_module_428528_429252),
    .in1(out_const_12),
    .in2(out_ui_extract_bit_expr_FU_15_i0_fu_top_module_428528_429240),
    .in3(out_ui_extract_bit_expr_FU_16_i0_fu_top_module_428528_429243),
    .in4(out_ui_extract_bit_expr_FU_17_i0_fu_top_module_428528_429246),
    .in5(out_ui_extract_bit_expr_FU_18_i0_fu_top_module_428528_429249),
    .in6(1'b0),
    .in7(1'b0),
    .in8(1'b0),
    .in9(1'b0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_429257 (.out1(out_ui_extract_bit_expr_FU_20_i0_fu_top_module_428528_429257),
    .in1(out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630),
    .in2(out_const_11));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_429261 (.out1(out_ui_extract_bit_expr_FU_21_i0_fu_top_module_428528_429261),
    .in1(out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630),
    .in2(out_const_16));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_429265 (.out1(out_ui_extract_bit_expr_FU_22_i0_fu_top_module_428528_429265),
    .in1(out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630),
    .in2(out_const_23));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(8),
    .BITSIZE_in2(3)) fu_top_module_428528_429269 (.out1(out_ui_extract_bit_expr_FU_23_i0_fu_top_module_428528_429269),
    .in1(out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630),
    .in2(out_const_24));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(1),
    .BITSIZE_in2(1)) fu_top_module_428528_429273 (.out1(out_ui_extract_bit_expr_FU_34_i0_fu_top_module_428528_429273),
    .in1(out_conv_in_port_ack_8_1),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(1),
    .BITSIZE_in2(1)) fu_top_module_428528_429277 (.out1(out_ui_extract_bit_expr_FU_7_i0_fu_top_module_428528_429277),
    .in1(out_conv_in_port_data_8_1),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(1)) fu_top_module_428528_429346 (.out1(out_ui_extract_bit_expr_FU_9_i0_fu_top_module_428528_429346),
    .in1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428598_0_8_3),
    .in2(out_const_0));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(1)) fu_top_module_428528_429350 (.out1(out_ui_extract_bit_expr_FU_10_i0_fu_top_module_428528_429350),
    .in1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428598_0_8_3),
    .in2(out_const_9));
  ui_extract_bit_expr_FU #(.BITSIZE_in1(3),
    .BITSIZE_in2(2)) fu_top_module_428528_429354 (.out1(out_ui_extract_bit_expr_FU_11_i0_fu_top_module_428528_429354),
    .in1(out_conv_out_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_array_428598_0_8_3),
    .in2(out_const_10));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_0 (.out1(out_reg_0_reg_0),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_32_i0_fu_top_module_428528_428611),
    .wenable(wrenable_reg_0));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_1 (.out1(out_reg_1_reg_1),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_36_i0_fu_top_module_428528_428694),
    .wenable(wrenable_reg_1));
  register_SE #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_10 (.out1(out_reg_10_reg_10),
    .clock(clock),
    .reset(reset),
    .in1(out_addr_expr_FU_37_i0_fu_top_module_428528_429062),
    .wenable(wrenable_reg_10));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_11 (.out1(out_reg_11_reg_11),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_extract_bit_expr_FU_7_i0_fu_top_module_428528_429277),
    .wenable(wrenable_reg_11));
  register_SE #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_12 (.out1(out_reg_12_reg_12),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_plus_expr_FU_32_0_32_78_i0_fu_top_module_428528_428663),
    .wenable(wrenable_reg_12));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_13 (.out1(out_reg_13_reg_13),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_29_i0_fu_top_module_428528_428667),
    .wenable(wrenable_reg_13));
  register_STD #(.BITSIZE_in1(16),
    .BITSIZE_out1(16)) reg_14 (.out1(out_reg_14_reg_14),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_bit_and_expr_FU_16_0_16_43_i0_fu_top_module_428528_428874),
    .wenable(wrenable_reg_14));
  register_STD #(.BITSIZE_in1(16),
    .BITSIZE_out1(16)) reg_15 (.out1(out_reg_15_reg_15),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_rshift_expr_FU_32_0_32_87_i0_fu_top_module_428528_428877),
    .wenable(wrenable_reg_15));
  register_STD #(.BITSIZE_in1(25),
    .BITSIZE_out1(25)) reg_16 (.out1(out_reg_16_reg_16),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_rshift_expr_FU_32_0_32_89_i0_fu_top_module_428528_429114),
    .wenable(wrenable_reg_16));
  register_STD #(.BITSIZE_in1(12),
    .BITSIZE_out1(12)) reg_17 (.out1(out_reg_17_reg_17),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_rshift_expr_FU_16_0_16_84_i0_fu_top_module_428528_429118),
    .wenable(wrenable_reg_17));
  register_STD #(.BITSIZE_in1(4),
    .BITSIZE_out1(4)) reg_18 (.out1(out_reg_18_reg_18),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_bit_and_expr_FU_8_0_8_48_i0_fu_top_module_428528_429129),
    .wenable(wrenable_reg_18));
  register_STD #(.BITSIZE_in1(9),
    .BITSIZE_out1(9)) reg_19 (.out1(out_reg_19_reg_19),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_plus_expr_FU_8_8_8_81_i1_fu_top_module_428528_429166),
    .wenable(wrenable_reg_19));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_2 (.out1(out_reg_2_reg_2),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_eq_expr_FU_32_0_32_57_i0_fu_top_module_428528_428800),
    .wenable(wrenable_reg_2));
  register_STD #(.BITSIZE_in1(4),
    .BITSIZE_out1(4)) reg_20 (.out1(out_reg_20_reg_20),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_bit_and_expr_FU_8_0_8_48_i1_fu_top_module_428528_429172),
    .wenable(wrenable_reg_20));
  register_STD #(.BITSIZE_in1(14),
    .BITSIZE_out1(14)) reg_21 (.out1(out_reg_21_reg_21),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_rshift_expr_FU_32_0_32_87_i2_fu_top_module_428528_428896),
    .wenable(wrenable_reg_21));
  register_STD #(.BITSIZE_in1(15),
    .BITSIZE_out1(15)) reg_22 (.out1(out_reg_22_reg_22),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_rshift_expr_FU_16_0_16_85_i0_fu_top_module_428528_429133),
    .wenable(wrenable_reg_22));
  register_STD #(.BITSIZE_in1(29),
    .BITSIZE_out1(29)) reg_23 (.out1(out_reg_23_reg_23),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_rshift_expr_FU_32_0_32_90_i0_fu_top_module_428528_429137),
    .wenable(wrenable_reg_23));
  register_STD #(.BITSIZE_in1(13),
    .BITSIZE_out1(13)) reg_24 (.out1(out_reg_24_reg_24),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_rshift_expr_FU_16_0_16_85_i2_fu_top_module_428528_429180),
    .wenable(wrenable_reg_24));
  register_STD #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) reg_25 (.out1(out_reg_25_reg_25),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_28_i0_fu_top_module_428528_428665),
    .wenable(wrenable_reg_25));
  register_STD #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) reg_26 (.out1(out_reg_26_reg_26),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_bit_ior_expr_FU_0_8_8_56_i0_fu_top_module_428528_428627),
    .wenable(wrenable_reg_26));
  register_STD #(.BITSIZE_in1(8),
    .BITSIZE_out1(8)) reg_27 (.out1(out_reg_27_reg_27),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_plus_expr_FU_8_0_8_80_i0_fu_top_module_428528_428630),
    .wenable(wrenable_reg_27));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_28 (.out1(out_reg_28_reg_28),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_25_i0_fu_top_module_428528_428632),
    .wenable(wrenable_reg_28));
  register_SE #(.BITSIZE_in1(4),
    .BITSIZE_out1(4)) reg_29 (.out1(out_reg_29_reg_29),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_bit_and_expr_FU_8_0_8_46_i0_fu_top_module_428528_428750),
    .wenable(wrenable_reg_29));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_3 (.out1(out_reg_3_reg_3),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_eq_expr_FU_32_0_32_58_i0_fu_top_module_428528_428803),
    .wenable(wrenable_reg_3));
  register_SE #(.BITSIZE_in1(15),
    .BITSIZE_out1(15)) reg_30 (.out1(out_reg_30_reg_30),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_lshift_expr_FU_16_0_16_66_i0_fu_top_module_428528_429021),
    .wenable(wrenable_reg_30));
  register_STD #(.BITSIZE_in1(4),
    .BITSIZE_out1(4)) reg_31 (.out1(out_reg_31_reg_31),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_bit_ior_expr_FU_0_8_8_55_i0_fu_top_module_428528_428590),
    .wenable(wrenable_reg_31));
  register_STD #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_32 (.out1(out_reg_32_reg_32),
    .clock(clock),
    .reset(reset),
    .in1(out_UUdata_converter_FU_13_i0_fu_top_module_428528_428592),
    .wenable(wrenable_reg_32));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_4 (.out1(out_reg_4_reg_4),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_eq_expr_FU_32_0_32_59_i0_fu_top_module_428528_428806),
    .wenable(wrenable_reg_4));
  register_SE #(.BITSIZE_in1(1),
    .BITSIZE_out1(1)) reg_5 (.out1(out_reg_5_reg_5),
    .clock(clock),
    .reset(reset),
    .in1(out_ui_eq_expr_FU_32_0_32_60_i0_fu_top_module_428528_428809),
    .wenable(wrenable_reg_5));
  register_SE #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_6 (.out1(out_reg_6_reg_6),
    .clock(clock),
    .reset(reset),
    .in1(out_addr_expr_FU_39_i0_fu_top_module_428528_428853),
    .wenable(wrenable_reg_6));
  register_SE #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_7 (.out1(out_reg_7_reg_7),
    .clock(clock),
    .reset(reset),
    .in1(out_addr_expr_FU_40_i0_fu_top_module_428528_428861),
    .wenable(wrenable_reg_7));
  register_SE #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_8 (.out1(out_reg_8_reg_8),
    .clock(clock),
    .reset(reset),
    .in1(out_addr_expr_FU_38_i0_fu_top_module_428528_428923),
    .wenable(wrenable_reg_8));
  register_SE #(.BITSIZE_in1(32),
    .BITSIZE_out1(32)) reg_9 (.out1(out_reg_9_reg_9),
    .clock(clock),
    .reset(reset),
    .in1(out_addr_expr_FU_33_i0_fu_top_module_428528_428980),
    .wenable(wrenable_reg_9));
  // io-signal post fix
  assign OUT_CONDITION_top_module_428528_428593 = out_read_cond_FU_14_i0_fu_top_module_428528_428593;
  assign OUT_CONDITION_top_module_428528_428633 = out_read_cond_FU_27_i0_fu_top_module_428528_428633;
  assign OUT_CONDITION_top_module_428528_428668 = out_read_cond_FU_30_i0_fu_top_module_428528_428668;
  assign OUT_CONDITION_top_module_428528_428695 = out_read_cond_FU_31_i0_fu_top_module_428528_428695;
  assign OUT_MULTIIF_top_module_428528_428791 = out_multi_read_cond_FU_41_i0_fu_top_module_428528_428791;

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
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD,
  fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE,
  fuselector_BMEMORY_CTRLN_42_i0_LOAD,
  fuselector_BMEMORY_CTRLN_42_i0_STORE,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1,
  selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0,
  selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0,
  selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1,
  selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0,
  selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0,
  selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0,
  selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1,
  selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0,
  selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1,
  selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0,
  wrenable_reg_0,
  wrenable_reg_1,
  wrenable_reg_10,
  wrenable_reg_11,
  wrenable_reg_12,
  wrenable_reg_13,
  wrenable_reg_14,
  wrenable_reg_15,
  wrenable_reg_16,
  wrenable_reg_17,
  wrenable_reg_18,
  wrenable_reg_19,
  wrenable_reg_2,
  wrenable_reg_20,
  wrenable_reg_21,
  wrenable_reg_22,
  wrenable_reg_23,
  wrenable_reg_24,
  wrenable_reg_25,
  wrenable_reg_26,
  wrenable_reg_27,
  wrenable_reg_28,
  wrenable_reg_29,
  wrenable_reg_3,
  wrenable_reg_30,
  wrenable_reg_31,
  wrenable_reg_32,
  wrenable_reg_4,
  wrenable_reg_5,
  wrenable_reg_6,
  wrenable_reg_7,
  wrenable_reg_8,
  wrenable_reg_9,
  OUT_CONDITION_top_module_428528_428593,
  OUT_CONDITION_top_module_428528_428633,
  OUT_CONDITION_top_module_428528_428668,
  OUT_CONDITION_top_module_428528_428695,
  OUT_MULTIIF_top_module_428528_428791,
  clock,
  reset,
  start_port);
  // IN
  input OUT_CONDITION_top_module_428528_428593;
  input OUT_CONDITION_top_module_428528_428633;
  input OUT_CONDITION_top_module_428528_428668;
  input OUT_CONDITION_top_module_428528_428695;
  input [3:0] OUT_MULTIIF_top_module_428528_428791;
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
  output fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD;
  output fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE;
  output fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD;
  output fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE;
  output fuselector_BMEMORY_CTRLN_42_i0_LOAD;
  output fuselector_BMEMORY_CTRLN_42_i0_STORE;
  output selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0;
  output selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1;
  output selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0;
  output selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0;
  output selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1;
  output selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0;
  output selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0;
  output selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0;
  output selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1;
  output selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0;
  output selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1;
  output selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0;
  output wrenable_reg_0;
  output wrenable_reg_1;
  output wrenable_reg_10;
  output wrenable_reg_11;
  output wrenable_reg_12;
  output wrenable_reg_13;
  output wrenable_reg_14;
  output wrenable_reg_15;
  output wrenable_reg_16;
  output wrenable_reg_17;
  output wrenable_reg_18;
  output wrenable_reg_19;
  output wrenable_reg_2;
  output wrenable_reg_20;
  output wrenable_reg_21;
  output wrenable_reg_22;
  output wrenable_reg_23;
  output wrenable_reg_24;
  output wrenable_reg_25;
  output wrenable_reg_26;
  output wrenable_reg_27;
  output wrenable_reg_28;
  output wrenable_reg_29;
  output wrenable_reg_3;
  output wrenable_reg_30;
  output wrenable_reg_31;
  output wrenable_reg_32;
  output wrenable_reg_4;
  output wrenable_reg_5;
  output wrenable_reg_6;
  output wrenable_reg_7;
  output wrenable_reg_8;
  output wrenable_reg_9;
  parameter [27:0] S_12 = 28'b0000000000000001000000000000,
    S_13 = 28'b0000000000000010000000000000,
    S_14 = 28'b0000000000000100000000000000,
    S_10 = 28'b0000000000000000010000000000,
    S_11 = 28'b0000000000000000100000000000,
    S_25 = 28'b0010000000000000000000000000,
    S_23 = 28'b0000100000000000000000000000,
    S_24 = 28'b0001000000000000000000000000,
    S_6 = 28'b0000000000000000000001000000,
    S_7 = 28'b0000000000000000000010000000,
    S_8 = 28'b0000000000000000000100000000,
    S_9 = 28'b0000000000000000001000000000,
    S_21 = 28'b0000001000000000000000000000,
    S_22 = 28'b0000010000000000000000000000,
    S_19 = 28'b0000000010000000000000000000,
    S_20 = 28'b0000000100000000000000000000,
    S_4 = 28'b0000000000000000000000010000,
    S_5 = 28'b0000000000000000000000100000,
    S_26 = 28'b0100000000000000000000000000,
    S_17 = 28'b0000000000100000000000000000,
    S_18 = 28'b0000000001000000000000000000,
    S_2 = 28'b0000000000000000000000000100,
    S_3 = 28'b0000000000000000000000001000,
    S_27 = 28'b1000000000000000000000000000,
    S_15 = 28'b0000000000001000000000000000,
    S_16 = 28'b0000000000010000000000000000,
    S_0 = 28'b0000000000000000000000000001,
    S_1 = 28'b0000000000000000000000000010;
  reg [27:0] _present_state=S_12, _next_state;
  reg done_port;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD;
  reg fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE;
  reg fuselector_BMEMORY_CTRLN_42_i0_LOAD;
  reg fuselector_BMEMORY_CTRLN_42_i0_STORE;
  reg selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0;
  reg selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1;
  reg selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0;
  reg selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0;
  reg selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1;
  reg selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0;
  reg selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0;
  reg selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0;
  reg selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1;
  reg selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0;
  reg selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1;
  reg selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0;
  reg wrenable_reg_0;
  reg wrenable_reg_1;
  reg wrenable_reg_10;
  reg wrenable_reg_11;
  reg wrenable_reg_12;
  reg wrenable_reg_13;
  reg wrenable_reg_14;
  reg wrenable_reg_15;
  reg wrenable_reg_16;
  reg wrenable_reg_17;
  reg wrenable_reg_18;
  reg wrenable_reg_19;
  reg wrenable_reg_2;
  reg wrenable_reg_20;
  reg wrenable_reg_21;
  reg wrenable_reg_22;
  reg wrenable_reg_23;
  reg wrenable_reg_24;
  reg wrenable_reg_25;
  reg wrenable_reg_26;
  reg wrenable_reg_27;
  reg wrenable_reg_28;
  reg wrenable_reg_29;
  reg wrenable_reg_3;
  reg wrenable_reg_30;
  reg wrenable_reg_31;
  reg wrenable_reg_32;
  reg wrenable_reg_4;
  reg wrenable_reg_5;
  reg wrenable_reg_6;
  reg wrenable_reg_7;
  reg wrenable_reg_8;
  reg wrenable_reg_9;
  
  always @(posedge clock)
    if (reset == 1'b0) _present_state <= S_12;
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
    fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD = 1'b0;
    fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE = 1'b0;
    fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD = 1'b0;
    fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE = 1'b0;
    fuselector_BMEMORY_CTRLN_42_i0_LOAD = 1'b0;
    fuselector_BMEMORY_CTRLN_42_i0_STORE = 1'b0;
    selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0 = 1'b0;
    selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1 = 1'b0;
    selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0 = 1'b0;
    selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0 = 1'b0;
    selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1 = 1'b0;
    selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0 = 1'b0;
    selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0 = 1'b0;
    selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0 = 1'b0;
    selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1 = 1'b0;
    selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0 = 1'b0;
    selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1 = 1'b0;
    selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0 = 1'b0;
    wrenable_reg_0 = 1'b0;
    wrenable_reg_1 = 1'b0;
    wrenable_reg_10 = 1'b0;
    wrenable_reg_11 = 1'b0;
    wrenable_reg_12 = 1'b0;
    wrenable_reg_13 = 1'b0;
    wrenable_reg_14 = 1'b0;
    wrenable_reg_15 = 1'b0;
    wrenable_reg_16 = 1'b0;
    wrenable_reg_17 = 1'b0;
    wrenable_reg_18 = 1'b0;
    wrenable_reg_19 = 1'b0;
    wrenable_reg_2 = 1'b0;
    wrenable_reg_20 = 1'b0;
    wrenable_reg_21 = 1'b0;
    wrenable_reg_22 = 1'b0;
    wrenable_reg_23 = 1'b0;
    wrenable_reg_24 = 1'b0;
    wrenable_reg_25 = 1'b0;
    wrenable_reg_26 = 1'b0;
    wrenable_reg_27 = 1'b0;
    wrenable_reg_28 = 1'b0;
    wrenable_reg_29 = 1'b0;
    wrenable_reg_3 = 1'b0;
    wrenable_reg_30 = 1'b0;
    wrenable_reg_31 = 1'b0;
    wrenable_reg_32 = 1'b0;
    wrenable_reg_4 = 1'b0;
    wrenable_reg_5 = 1'b0;
    wrenable_reg_6 = 1'b0;
    wrenable_reg_7 = 1'b0;
    wrenable_reg_8 = 1'b0;
    wrenable_reg_9 = 1'b0;
    case (_present_state)
      S_12 :
        if(start_port == 1'b1)
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD = 1'b1;
          fuselector_BMEMORY_CTRLN_42_i0_STORE = 1'b1;
          selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0 = 1'b1;
          wrenable_reg_0 = 1'b1;
          wrenable_reg_1 = 1'b1;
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
          _next_state = S_13;
        end
        else
        begin
          _next_state = S_12;
        end
      S_13 :
        begin
          fuselector_BMEMORY_CTRLN_42_i0_STORE = 1'b1;
          selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0 = 1'b1;
          selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1 = 1'b1;
          _next_state = S_14;
        end
      S_14 :
        begin
          fuselector_BMEMORY_CTRLN_42_i0_STORE = 1'b1;
          selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0 = 1'b1;
          selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0 = 1'b1;
          casez (OUT_MULTIIF_top_module_428528_428791)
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
                _next_state = S_10;
              end
            default:
              begin
                _next_state = S_0;
              end
          endcase
        end
      S_10 :
        begin
          fuselector_BMEMORY_CTRLN_42_i0_STORE = 1'b1;
          selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1 = 1'b1;
          _next_state = S_11;
        end
      S_11 :
        begin
          fuselector_BMEMORY_CTRLN_42_i0_STORE = 1'b1;
          selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0 = 1'b1;
          if (OUT_CONDITION_top_module_428528_428695 == 1'b0)
            begin
              _next_state = S_23;
            end
          else
            begin
              _next_state = S_25;
              done_port = 1'b1;
            end
        end
      S_25 :
        begin
          _next_state = S_12;
        end
      S_23 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE = 1'b1;
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE = 1'b1;
          selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0 = 1'b1;
          selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0 = 1'b1;
          _next_state = S_24;
          done_port = 1'b1;
        end
      S_24 :
        begin
          _next_state = S_12;
        end
      S_6 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD = 1'b1;
          fuselector_BMEMORY_CTRLN_42_i0_STORE = 1'b1;
          wrenable_reg_12 = 1'b1;
          wrenable_reg_13 = 1'b1;
          wrenable_reg_14 = 1'b1;
          wrenable_reg_15 = 1'b1;
          wrenable_reg_16 = 1'b1;
          wrenable_reg_17 = 1'b1;
          wrenable_reg_18 = 1'b1;
          wrenable_reg_19 = 1'b1;
          wrenable_reg_20 = 1'b1;
          _next_state = S_7;
        end
      S_7 :
        begin
          wrenable_reg_21 = 1'b1;
          wrenable_reg_22 = 1'b1;
          wrenable_reg_23 = 1'b1;
          wrenable_reg_24 = 1'b1;
          _next_state = S_8;
        end
      S_8 :
        begin
          wrenable_reg_25 = 1'b1;
          _next_state = S_9;
        end
      S_9 :
        begin
          fuselector_BMEMORY_CTRLN_42_i0_STORE = 1'b1;
          selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1 = 1'b1;
          selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0 = 1'b1;
          if (OUT_CONDITION_top_module_428528_428668 == 1'b1)
            begin
              _next_state = S_19;
            end
          else
            begin
              _next_state = S_21;
            end
        end
      S_21 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE = 1'b1;
          _next_state = S_22;
          done_port = 1'b1;
        end
      S_22 :
        begin
          _next_state = S_12;
        end
      S_19 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE = 1'b1;
          _next_state = S_20;
          done_port = 1'b1;
        end
      S_20 :
        begin
          _next_state = S_12;
        end
      S_4 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD = 1'b1;
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD = 1'b1;
          wrenable_reg_26 = 1'b1;
          wrenable_reg_27 = 1'b1;
          wrenable_reg_28 = 1'b1;
          wrenable_reg_29 = 1'b1;
          wrenable_reg_30 = 1'b1;
          _next_state = S_5;
        end
      S_5 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE = 1'b1;
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE = 1'b1;
          if (OUT_CONDITION_top_module_428528_428633 == 1'b1)
            begin
              _next_state = S_17;
            end
          else
            begin
              _next_state = S_26;
              done_port = 1'b1;
            end
        end
      S_26 :
        begin
          _next_state = S_12;
        end
      S_17 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE = 1'b1;
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE = 1'b1;
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE = 1'b1;
          selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1 = 1'b1;
          selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1 = 1'b1;
          selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0 = 1'b1;
          _next_state = S_18;
          done_port = 1'b1;
        end
      S_18 :
        begin
          _next_state = S_12;
        end
      S_2 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD = 1'b1;
          wrenable_reg_31 = 1'b1;
          wrenable_reg_32 = 1'b1;
          _next_state = S_3;
        end
      S_3 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE = 1'b1;
          selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0 = 1'b1;
          if (OUT_CONDITION_top_module_428528_428593 == 1'b1)
            begin
              _next_state = S_15;
            end
          else
            begin
              _next_state = S_27;
              done_port = 1'b1;
            end
        end
      S_27 :
        begin
          _next_state = S_12;
        end
      S_15 :
        begin
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE = 1'b1;
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE = 1'b1;
          fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE = 1'b1;
          selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0 = 1'b1;
          selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0 = 1'b1;
          selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0 = 1'b1;
          _next_state = S_16;
          done_port = 1'b1;
        end
      S_16 :
        begin
          _next_state = S_12;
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
          _next_state = S_12;
        end
      default :
        begin
          _next_state = S_12;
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
  count,
  counting,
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
  input [31:0] count;
  input [31:0] counting;
  input [31:0] done;
  input [7:0] ack;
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
  wire OUT_CONDITION_top_module_428528_428593;
  wire OUT_CONDITION_top_module_428528_428633;
  wire OUT_CONDITION_top_module_428528_428668;
  wire OUT_CONDITION_top_module_428528_428695;
  wire [3:0] OUT_MULTIIF_top_module_428528_428791;
  wire done_delayed_REG_signal_in;
  wire done_delayed_REG_signal_out;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_LOAD;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_STORE;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_LOAD;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_STORE;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_LOAD;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_STORE;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD;
  wire fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE;
  wire fuselector_BMEMORY_CTRLN_42_i0_LOAD;
  wire fuselector_BMEMORY_CTRLN_42_i0_STORE;
  wire selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0;
  wire selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1;
  wire selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0;
  wire selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0;
  wire selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1;
  wire selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0;
  wire selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0;
  wire selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0;
  wire selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1;
  wire selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0;
  wire selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1;
  wire selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0;
  wire wrenable_reg_0;
  wire wrenable_reg_1;
  wire wrenable_reg_10;
  wire wrenable_reg_11;
  wire wrenable_reg_12;
  wire wrenable_reg_13;
  wire wrenable_reg_14;
  wire wrenable_reg_15;
  wire wrenable_reg_16;
  wire wrenable_reg_17;
  wire wrenable_reg_18;
  wire wrenable_reg_19;
  wire wrenable_reg_2;
  wire wrenable_reg_20;
  wire wrenable_reg_21;
  wire wrenable_reg_22;
  wire wrenable_reg_23;
  wire wrenable_reg_24;
  wire wrenable_reg_25;
  wire wrenable_reg_26;
  wire wrenable_reg_27;
  wire wrenable_reg_28;
  wire wrenable_reg_29;
  wire wrenable_reg_3;
  wire wrenable_reg_30;
  wire wrenable_reg_31;
  wire wrenable_reg_32;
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
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE),
    .fuselector_BMEMORY_CTRLN_42_i0_LOAD(fuselector_BMEMORY_CTRLN_42_i0_LOAD),
    .fuselector_BMEMORY_CTRLN_42_i0_STORE(fuselector_BMEMORY_CTRLN_42_i0_STORE),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0),
    .selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0(selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0),
    .selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1(selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1),
    .selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0(selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0),
    .selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0(selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0),
    .selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0(selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0),
    .selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1(selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1),
    .selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0(selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0),
    .selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1(selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1),
    .selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0(selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0),
    .wrenable_reg_0(wrenable_reg_0),
    .wrenable_reg_1(wrenable_reg_1),
    .wrenable_reg_10(wrenable_reg_10),
    .wrenable_reg_11(wrenable_reg_11),
    .wrenable_reg_12(wrenable_reg_12),
    .wrenable_reg_13(wrenable_reg_13),
    .wrenable_reg_14(wrenable_reg_14),
    .wrenable_reg_15(wrenable_reg_15),
    .wrenable_reg_16(wrenable_reg_16),
    .wrenable_reg_17(wrenable_reg_17),
    .wrenable_reg_18(wrenable_reg_18),
    .wrenable_reg_19(wrenable_reg_19),
    .wrenable_reg_2(wrenable_reg_2),
    .wrenable_reg_20(wrenable_reg_20),
    .wrenable_reg_21(wrenable_reg_21),
    .wrenable_reg_22(wrenable_reg_22),
    .wrenable_reg_23(wrenable_reg_23),
    .wrenable_reg_24(wrenable_reg_24),
    .wrenable_reg_25(wrenable_reg_25),
    .wrenable_reg_26(wrenable_reg_26),
    .wrenable_reg_27(wrenable_reg_27),
    .wrenable_reg_28(wrenable_reg_28),
    .wrenable_reg_29(wrenable_reg_29),
    .wrenable_reg_3(wrenable_reg_3),
    .wrenable_reg_30(wrenable_reg_30),
    .wrenable_reg_31(wrenable_reg_31),
    .wrenable_reg_32(wrenable_reg_32),
    .wrenable_reg_4(wrenable_reg_4),
    .wrenable_reg_5(wrenable_reg_5),
    .wrenable_reg_6(wrenable_reg_6),
    .wrenable_reg_7(wrenable_reg_7),
    .wrenable_reg_8(wrenable_reg_8),
    .wrenable_reg_9(wrenable_reg_9),
    .OUT_CONDITION_top_module_428528_428593(OUT_CONDITION_top_module_428528_428593),
    .OUT_CONDITION_top_module_428528_428633(OUT_CONDITION_top_module_428528_428633),
    .OUT_CONDITION_top_module_428528_428668(OUT_CONDITION_top_module_428528_428668),
    .OUT_CONDITION_top_module_428528_428695(OUT_CONDITION_top_module_428528_428695),
    .OUT_MULTIIF_top_module_428528_428791(OUT_MULTIIF_top_module_428528_428791),
    .clock(clock),
    .reset(reset),
    .start_port(start_port));
  datapath_top_module #(.MEM_var_428584_428528(1024),
    .MEM_var_428598_428528(1024),
    .MEM_var_428638_428528(1024),
    .MEM_var_428650_428528(1024),
    .MEM_var_428675_428528(1024)) Datapath_i (.Mout_oe_ram(Mout_oe_ram),
    .Mout_we_ram(Mout_we_ram),
    .Mout_addr_ram(Mout_addr_ram),
    .Mout_Wdata_ram(Mout_Wdata_ram),
    .Mout_data_ram_size(Mout_data_ram_size),
    .OUT_CONDITION_top_module_428528_428593(OUT_CONDITION_top_module_428528_428593),
    .OUT_CONDITION_top_module_428528_428633(OUT_CONDITION_top_module_428528_428633),
    .OUT_CONDITION_top_module_428528_428668(OUT_CONDITION_top_module_428528_428668),
    .OUT_CONDITION_top_module_428528_428695(OUT_CONDITION_top_module_428528_428695),
    .OUT_MULTIIF_top_module_428528_428791(OUT_MULTIIF_top_module_428528_428791),
    .clock(clock),
    .reset(reset),
    .in_port_data(data),
    .in_port_count(count),
    .in_port_counting(counting),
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
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_LOAD),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_STORE),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_LOAD),
    .fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE(fuselector_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_STORE),
    .fuselector_BMEMORY_CTRLN_42_i0_LOAD(fuselector_BMEMORY_CTRLN_42_i0_LOAD),
    .fuselector_BMEMORY_CTRLN_42_i0_STORE(fuselector_BMEMORY_CTRLN_42_i0_STORE),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_0),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_0_1),
    .selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0(selector_MUX_0_ARRAY_1D_STD_DISTRAM_NN_SDS_0_i0_0_1_0),
    .selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0(selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_0),
    .selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1(selector_MUX_14_ARRAY_1D_STD_DISTRAM_NN_SDS_2_i0_0_0_1),
    .selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0(selector_MUX_21_ARRAY_1D_STD_DISTRAM_NN_SDS_3_i0_0_0_0),
    .selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0(selector_MUX_28_ARRAY_1D_STD_DISTRAM_NN_SDS_4_i0_0_0_0),
    .selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0(selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_0),
    .selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1(selector_MUX_35_BMEMORY_CTRLN_42_i0_0_0_1),
    .selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0(selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_0),
    .selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1(selector_MUX_36_BMEMORY_CTRLN_42_i0_1_0_1),
    .selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0(selector_MUX_7_ARRAY_1D_STD_DISTRAM_NN_SDS_1_i0_0_0_0),
    .wrenable_reg_0(wrenable_reg_0),
    .wrenable_reg_1(wrenable_reg_1),
    .wrenable_reg_10(wrenable_reg_10),
    .wrenable_reg_11(wrenable_reg_11),
    .wrenable_reg_12(wrenable_reg_12),
    .wrenable_reg_13(wrenable_reg_13),
    .wrenable_reg_14(wrenable_reg_14),
    .wrenable_reg_15(wrenable_reg_15),
    .wrenable_reg_16(wrenable_reg_16),
    .wrenable_reg_17(wrenable_reg_17),
    .wrenable_reg_18(wrenable_reg_18),
    .wrenable_reg_19(wrenable_reg_19),
    .wrenable_reg_2(wrenable_reg_2),
    .wrenable_reg_20(wrenable_reg_20),
    .wrenable_reg_21(wrenable_reg_21),
    .wrenable_reg_22(wrenable_reg_22),
    .wrenable_reg_23(wrenable_reg_23),
    .wrenable_reg_24(wrenable_reg_24),
    .wrenable_reg_25(wrenable_reg_25),
    .wrenable_reg_26(wrenable_reg_26),
    .wrenable_reg_27(wrenable_reg_27),
    .wrenable_reg_28(wrenable_reg_28),
    .wrenable_reg_29(wrenable_reg_29),
    .wrenable_reg_3(wrenable_reg_3),
    .wrenable_reg_30(wrenable_reg_30),
    .wrenable_reg_31(wrenable_reg_31),
    .wrenable_reg_32(wrenable_reg_32),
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
  count,
  counting,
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
  input [31:0] count;
  input [31:0] counting;
  input [31:0] done;
  input [7:0] ack;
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
    .data(data),
    .count(count),
    .counting(counting),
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
    .Min_Wdata_ram({32'b00000000000000000000000000000000,
      32'b00000000000000000000000000000000}),
    .Min_data_ram_size({6'b000000,
      6'b000000}));

endmodule


