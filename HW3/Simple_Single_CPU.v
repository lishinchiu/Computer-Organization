`include "Program_Counter.v"
`include "Adder.v"
`include "Instr_Memory.v"
`include "Mux2to1.v"
`include "Mux3to1.v"
`include "Reg_File.v"
`include "Decoder.v"
`include "ALU_Ctrl.v"
`include "Sign_Extend.v"
`include "Zero_Filled.v"
`include "ALU.v"
`include "Shifter.v"
`include "Data_Memory.v"

module Simple_Single_CPU (
    clk_i,
    rst_n
);

    //I/O port
    input clk_i;
    input rst_n;
    wire [32-1 : 0]branchdst;
    wire [32-1:0]branch_out;
    //pgconter
    wire [32 -1: 0] pc_in;
    wire [32 -1: 0] pc_out;
    wire [32-1:0] next;
    //mux
    wire [5-1:0]addr;
    //regfile
    wire [32-1 : 0] rdata1;
    wire [32-1 : 0] rdata2;
    wire [32-1 : 0] wdata;
    //decoder
    wire RegWrite_o;
    wire [3-1:0] ALUOp;
    wire ALUSrc;
    wire RegDst;
    wire Jump;
    wire Branch;
    wire BranchType;
    wire MemRead;
    wire MemWrite;
    wire MemtoReg;
    //alu ctrl
    wire [4-1:0] ALU_operation;
    wire [2-1:0] FURslt;
    wire leftRight_o;
    //signextend
    wire [32-1 : 0] sign_extend;
    //Internal Signles
    wire [32-1:0]instr;
    wire rs;
    wire rt;
    wire rd;
    //mux
    wire [32-1:0]alusrc2;
    //alu
    wire [32-1:0]aluout;
    wire aluzero;
    wire overflow;
    //shifter
    wire [32-1:0]shidata;
    wire [5-1:0]wr_adder;
    wire [32-1:0]wr_data;


    wire [32-1:0]Mux3_result;
    wire [32-1:0]zerofilled;
    wire [32-1:0]DM_read;
    //jump
    wire [32-1:0]jump_addr;
  //modules
  Program_Counter PC (
      .clk_i(clk_i),
      .rst_n(rst_n),
      .pc_in_i(next),
      .pc_out_o(pc_out)
  );

  Adder Adder1 (
      .src1_i(pc_out),
      .src2_i(32'd4),
      .sum_o (pc_in)
  );

  Adder Adder2 (
      .src1_i(pc_in),
      .src2_i({sign_extend[29:0],2'b00}),
      .sum_o (branchdst[32-1:0])
  );

  Mux2to1 #(
      .size(32)
  ) Mux_branch (
      .data0_i (pc_in),
      .data1_i (branchdst[32-1:0]),
      .select_i(pcsrc),
      .data_o  (branch_out[32-1:0])
  );

assign pcsrc = Branch & tzero;

Mux2to1 #(.size(1)) Zero_Mux(
        .data0_i(aluzero),
        .data1_i(~aluzero),
        .select_i(BranchType),
        .data_o(ZeroOut)
);
  Mux2to1 #(
      .size(32)
  ) Mux_jump (
      .data0_i (branch_out),
      .data1_i ({pc_in[31:28],instr[25:0],2'b00}),
      .select_i(Jump),
      .data_o  (next)
  );

  Instr_Memory IM (
      .pc_addr_i(pc_out),
      .instr_o  (instr[32-1:0])
  );

  Mux2to1 #(
      .size(5)
  ) Mux_Write_Reg (
      .data0_i (instr[20:16]),
      .data1_i (instr[15:11]),
      .select_i(RegDst),
      .data_o  (addr[5-1:0])
  );

  Reg_File RF (
      .clk_i(clk_i),
      .rst_n(rst_n),
      .RSaddr_i(instr[25:21]),
      .RTaddr_i(instr[20:16]),
      .RDaddr_i(addr[5-1:0]),
      .RDdata_i(wr_data[32-1:0]),
      .RegWrite_i(RegWrite),
      .RSdata_o(rdata1[32-1:0]),
      .RTdata_o(rdata2[32-1:0])

  );

  Decoder Decoder (
      .instr_op_i(instr[31:26]),
      .RegWrite_o(RegWrite),
      .ALUOp_o(ALUOp[3-1:0]),
      .ALUSrc_o(ALUSrc),
      .RegDst_o(RegDst),
      .Jump_o(Jump),
      .Branch_o(Branch),
      .BranchType_o(BranchType),
      .MemRead_o(MemRead),
      .MemWrite_o(MemWrite),
      .MemtoReg_o(MemtoReg)
  );

  ALU_Ctrl AC (
      .funct_i(instr[5:0]),
      .ALUOp_i(ALUOp[3-1:0]),
      .ALU_operation_o(ALU_operation[4-1 : 0]),
      .FURslt_o(FURslt[2-1:0]),
      .leftRight_o(leftRight_o)
  );

  Sign_Extend SE (
      .data_i(instr[15:0]),
      .data_o( sign_extend[32-1 : 0])
  );

  Zero_Filled ZF (
      .data_i(instr[15:0]),
      .data_o(zerofilled)
  );

  Mux2to1 #(
      .size(32)
  ) ALU_src2Src (
      .data0_i (rdata2[32-1:0]),
      .data1_i (sign_extend[32-1:0]),
      .select_i(ALUSrc),
      .data_o  (alusrc2[32-1:0])
  );

  ALU ALU (
      .aluSrc1(rdata1[32-1:0]),
      .aluSrc2(alusrc2[32-1:0]),
      .ALU_operation_i(ALU_operation[4-1 : 0]),
      .result(aluout[32-1:0]),
      .zero(aluzero),
      .overflow(overflow)
  );
wire tzero= (BranchType == 0) ? aluzero : ~aluzero;
  Shifter shifter (
      
      .leftRight(leftRight_o),
      .shamt(instr[10:6]),
      .sftSrc(alusrc2[32-1:0]),
      .result(shidata[32-1:0])
  );

  Mux3to1 #(
      .size(32)
  ) RDdata_Source (
      .data0_i (aluout[32-1:0]),
      .data1_i (shidata[32-1:0]),
      .data2_i (zerofilled),
      .select_i(FURslt[2-1:0]),
      .data_o  (Mux3_result)
  );

  Data_Memory DM (
      .clk_i(clk_i),
      .addr_i(Mux3_result),
      .data_i(rdata2[32-1:0]),
      .MemRead_i(MemRead),
      .MemWrite_i(MemWrite),
      .data_o(DM_read[32-1:0])
  );

  Mux2to1 #(
      .size(32)
  ) Mux_Write (
      .data0_i(Mux3_result),
      .data1_i(DM_read[32-1:0]),
      .select_i(MemtoReg),
      .data_o(wr_data[32-1:0])
  );

endmodule



