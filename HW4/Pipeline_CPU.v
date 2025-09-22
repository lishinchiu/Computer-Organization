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
`include "Pipe_Reg.v"

module  Pipeline_CPU (
    clk_i,
    rst_n
);

  //I/O port
  input clk_i;
  input rst_n;

  /*your code here*/
  //Internal Signles
  wire [32-1:0] pc_in;
  wire [32-1:0] pc_out;
  wire [32-1:0] pc_add;
  wire [32-1:0] pc_branch;
  wire [32-1:0] pc_no_jump;
  wire [32-1:0] pc_temp;
  wire [32-1:0] instr;
  wire RegWrite;
  wire [2-1:0] ALUOp;
  wire ALUSrc;
  wire RegDst;
  wire Jump;
  wire Branch;
  wire BranchType;
  wire JRsrc;
  wire MemRead;
  wire MemWrite;
  wire MemtoReg;
  wire [5-1:0] RegAddrTemp;
  wire [5-1:0] RegAddr;
  wire [32-1:0] WriteData;
  wire [32-1:0] RSdata;
  wire [32-1:0] RTdata;
  wire [4-1:0] ALU_operation;
  wire [2-1:0] FURslt;
  wire sftVariable;
  wire leftRight;
  wire [32-1:0] extendData;
  wire [32-1:0] zeroData;
  wire [32-1:0] ALUsrcData;
  wire [32-1:0] ALUresult;
  wire zero;
  wire overflow;
  wire [5-1:0] shamt;
  wire [32-1:0] sftResult;
  wire [32-1:0] RegData;
  wire [32-1:0] MemData;
  wire [32-1:0] DataNoJal;


  

  //modules
  Program_Counter PC (
      .clk_i(clk_i),
      .rst_n(rst_n),
      .pc_in_i(pc_no_jump),
      .pc_out_o(pc_out)
  );

  Adder Adder1 (
      .src1_i(pc_out),
      .src2_i(32'd4),
      .sum_o (pc_add)
  );

  
    //1
  Mux2to1 #(
      .size(32)
  ) Mux_branch (
      .data0_i (pc_add),
      .data1_i (exmem[102-1:70]),
      .select_i(exmem[104]&exmem[69]),
      .data_o  (pc_no_jump)
  );

    Instr_Memory IM (
      .pc_addr_i(pc_out),
      .instr_o  (instr)
    );

    wire [64-1:0] ifid;
Pipeline_Reg #(.size(64)) IFID(
        .clk_i(clk_i),
        .rst_n(rst_n), 
        .data_i({pc_add, instr}),
        .data_o(ifid)
        );

/*
  Mux2to1 #(
      .size(32)
  ) Mux_jump (
      .data0_i (pc_no_jump),
      .data1_i ({pc_add[31:28], instr[25:0], 2'b00}),
      .select_i(Jump),
      .data_o  (pc_temp)
  );*/
/*
  Mux2to1 #(
      .size(32)
  ) Mux_jr (
      .data0_i (pc_temp),
      .data1_i (RSdata),
      .select_i(JRsrc),
      .data_o  (pc_in)
  );
*/
/*
  Mux2to1 #(
      .size(5)
  ) Mux_Write_Reg (
      .data0_i (RegAddrTemp),
      .data1_i (5'd31),
      .select_i(Jump),
      .data_o  (RegAddr)
  );
*/
  Reg_File RF (
      .clk_i(clk_i),
      .rst_n(rst_n),
      .RSaddr_i(ifid[25:21]),
      .RTaddr_i(ifid[20:16]),
      .RDaddr_i(memwb[5-1:0]),
      .RDdata_i(WriteData),
      .RegWrite_i(memwb[70]),
      .RSdata_o(RSdata[32-1:0]),
      .RTdata_o(RTdata[32-1:0])
  );

  Decoder Decoder (
      .instr_op_i(ifid[31:26]),
      .RegWrite_o(RegWrite),
      .ALUOp_o(ALUOp),
      .ALUSrc_o(ALUSrc),
      .RegDst_o(RegDst),
      .Jump_o(Jump),
      .Branch_o(Branch),
      .BranchType_o(BranchType),
      .MemRead_o(MemRead),
      .MemWrite_o(MemWrite),
      .MemtoReg_o(MemtoReg)
  );
  Sign_Extend SE (
      .data_i(ifid[15:0]),
      .data_o(extendData)
  );

    Zero_Filled ZF (
      .data_i(instr[15:0]),
      .data_o(zeroData)
  );
    wire [190-1:0]idex;
    Pipeline_Reg #(.size(190)) IDEX(
         .clk_i(clk_i),
         .rst_n(rst_n),
         .data_i({
            RegWrite, 
            MemtoReg, // WB 1 + 1 bit //190
            Branch,    
            MemRead, 
            MemWrite, // MEM 3bit //188
            RegDst, 
            ALUOp[2-1:0], 
            ALUSrc, //EX 1 + 2 + 1 = 4bit // 185bit
            ifid[64-1:32], //181
            RSdata[32-1:0],//149
            RTdata[32-1:0], //117
            extendData[32-1:0], //85
            zeroData[32-1:0],//53
            ifid[20:0]}),// 21
         .data_o(idex)
         );
    Adder Adder2 (
      .src1_i(idex[181-1:149]),
      .src2_i({idex[85-1-2:53], 2'b00}),
      .sum_o (pc_branch)
  );

    ALU ALU (
      .aluSrc1(idex[149-1:117]),
      .aluSrc2(ALUsrcData),
      .ALU_operation_i(ALU_operation),
      .result(ALUresult),
      .zero(zero),
      .overflow(overflow)
  );
//2
    Mux2to1 #(
      .size(32)
  ) ALU_src2Src (
      .data0_i (idex[117-1:85]),
      .data1_i (idex[85-1:53]),
      .select_i(idex[181]),
      .data_o  (ALUsrcData)
  );
  ALU_Ctrl AC (
      .funct_i(idex[5:0]),
      .ALUOp_i(idex[183:182]),
      .ALU_operation_o(ALU_operation),
      .FURslt_o(FURslt),
      .sftVariable_o(sftVariable),
      .leftRight_o(leftRight),
      .JRsrc_o(JRsrc)
  );
wire zero_o= BranchType?(~zero):zero;
  //3
Mux2to1 #(
      .size(5)
  ) Mux_RS_RT (
      .data0_i (idex[20:16]),
      .data1_i (idex[15:11]),
      .select_i(idex[184]),
      .data_o  (RegAddrTemp)
  );

      Mux2to1 #(
      .size(5)
  ) Shamt_Src (
      .data0_i (instr[10:6]),
      .data1_i (RSdata[4:0]),
      .select_i(sftVariable),
      .data_o  (shamt)
  );

  Shifter shifter (
      .leftRight(leftRight),
      .shamt(idex[10:6]),
      .sftSrc(ALUsrcData),
      .result(sftResult)
  );
 Mux3to1 #(
      .size(32)
  ) RDdata_Source (
      .data0_i (ALUresult),
      .data1_i (sftResult),
      .data2_i (idex[53-1:21]),
      .select_i(FURslt),
      .data_o  (RegData)
  );
wire [107-1:0] exmem;
Pipeline_Reg #(.size(107)) EXMEM(
         .clk_i(clk_i),
         .rst_n(rst_n),
         .data_i({idex[190-1:188], // WB 1 + 1 bit // 107bit
                  idex[188-1:185], // MEM 3bit // 105bit
                  pc_branch, // Branch 32bit // 102bit
                  zero_o, 
                  RegData, //ALU 1 + 32 bit // 70bit 
                  idex[117-1:85], // ReadData2 32bit // 37bit
                  RegAddrTemp}), // WriteRegistor addr 5bit // 5 bit
         .data_o(exmem)
         );

  Data_Memory DM (
      .clk_i(clk_i),
      .addr_i(exmem[69-1:37]),
      .data_i(exmem[37-1:5]),
      .MemRead_i(exmem[103]),
      .MemWrite_i(exmem[102]),
      .data_o(MemData)
  );

  wire [71-1:0]memwb;
    Pipeline_Reg #(.size(71)) MEMWB(
         .clk_i(clk_i),
         .rst_n(rst_n),
         .data_i({exmem[107-1:105], // WB 1 + 1 bit // 71bit
                  MemData, // DM_Data 32bit // 69 bit
                  exmem[69-1:37], // DM_Address 32bit // 37bit
                  exmem[5-1:0]}), // WriteRegistor addr 5bit // 5 bit
         .data_o(memwb)
         );
         
//4
  Mux2to1 #(
      .size(32)
  ) Mux_Jal (
      .data0_i (memwb[69-1:37]),
      .data1_i (memwb[37-1:5]),
      .select_i(memwb[70]),
      .data_o  (WriteData)
  );
endmodule



