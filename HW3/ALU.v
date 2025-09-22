module ALU (
    aluSrc1,
    aluSrc2,
    ALU_operation_i,
    result,
    zero,
    overflow
);

  //I/O ports
  input [32-1:0] aluSrc1;
  input [32-1:0] aluSrc2;
  input [4-1:0] ALU_operation_i;

  output [32-1:0] result;
  output zero;
  output overflow;

  //Internal Signals
  wire [32-1:0] result;
  wire [32-1:0] t_result;
  //Main function
  /*your code here*/
  wire ta = ALU_operation_i[0] ? ~aluSrc1 : aluSrc1;
  wire tb = ALU_operation_i[1] ? ~aluSrc2 : aluSrc2;

  assign t_result = aluSrc1 + aluSrc2;
  reg src1;
  reg src2;
  reg [32-1:0]tresult;

always@(ALU_operation_i[3] or aluSrc1 or aluSrc2)
begin
  case(ALU_operation_i[3])
    0: tresult = (aluSrc1 >> aluSrc2);
    1: tresult = (aluSrc1 << aluSrc2);
  endcase
end

  assign result =
    (ALU_operation_i == 4'b0010) ?aluSrc1+aluSrc2 : 
    (ALU_operation_i == 4'b0110) ?aluSrc1-aluSrc2 :
    (ALU_operation_i == 4'b0000) ? aluSrc1 & aluSrc2 :
    (ALU_operation_i == 4'b0001) ? aluSrc1 | aluSrc2 :
    (ALU_operation_i == 4'b1100) ? (~aluSrc1) & (~aluSrc2) :
    (ALU_operation_i == 4'b1101) ? (~aluSrc2) | (~aluSrc2) :
    (ALU_operation_i == 4'b0111&& $signed(aluSrc1)<$signed(aluSrc2)) ?1 :
    (ALU_operation_i == 4'b0111&& $signed(aluSrc1)>=$signed(aluSrc2)) ?0 :
    (ALU_operation_i == 4'b0011 ) ? tresult : 
    (ALU_operation_i == 4'b1010 ) ? tresult :
    1'b0;  

assign overflow = result[31] ^ result[30];
 assign zero = (result == 32'b0);


endmodule
