module Decoder (
    instr_op_i,
    RegWrite_o,
    ALUOp_o,
    ALUSrc_o,
    RegDst_o,
    Jump_o,
    Branch_o,
    BranchType_o,
    MemRead_o,
    MemWrite_o,
    MemtoReg_o
);

  //I/O ports
  input [6-1:0] instr_op_i;

  output RegWrite_o;
  output [3-1:0] ALUOp_o;
  output ALUSrc_o;
  output RegDst_o;
  output Jump_o;
  output Branch_o;
  output BranchType_o;
  output MemRead_o;
  output MemWrite_o;
  output MemtoReg_o;

  //Internal Signals
  wire RegWrite_o;
  wire [3-1:0] ALUOp_o;
  wire ALUSrc_o;
  wire RegDst_o;
  wire Jump_o;
  wire Branch_o;
  wire BranchType_o;
  wire MemRead_o;
  wire MemWrite_o;
  wire MemtoReg_o;

  //Main function
  /*your code here*/
  wire R_Format = (instr_op_i == 6'b000000);
  wire addi = (instr_op_i == 6'b010011);
  wire lw = (instr_op_i == 6'b011000);
  wire sw = (instr_op_i == 6'b101000);
  wire beq = (instr_op_i == 6'b011001);
  wire bne = (instr_op_i == 6'b011010);
  wire jump = (instr_op_i == 6'b001100);
  wire jal = (instr_op_i == 6'b001111);
  wire blt = (instr_op_i == 6'b011100);
  wire bnez =(instr_op_i == 6'b011101);
  wire bgez = (instr_op_i == 6'b011110);

  assign RegWrite_o = R_Format | addi | lw |jal;
  assign ALUOp_o[2] = bne | blt | bnez |bgez;
  assign ALUOp_o[1] = R_Format | addi | bne |bgez;
  assign ALUOp_o[0] = addi | beq |bnez |bgez;
  assign ALUSrc_o = addi | lw | sw;
  assign Jump_o = jump|jal;
  assign RegDst_o = R_Format|jal;
  assign Branch_o = beq | bne | blt |bnez|bgez;
  assign BranchType_o = bne |bnez;
  assign MemWrite_o = sw;
  assign MemRead_o = lw;
  assign MemtoReg_o = lw|jal;

endmodule
