`include "ALU_1bit.v"
module ALU (
    aluSrc1,
    aluSrc2,
    invertA,
    invertB,
    operation,
    result,
    zero,
    overflow
);

  //I/O ports
  input [32-1:0] aluSrc1;
  input [32-1:0] aluSrc2;
  input invertA;
  input invertB;
  input [2-1:0] operation;
  wire[32-1:0] tr;
  output [32-1:0] result;
  output zero;
  output overflow;
  //Internal Signals
  wire [33-1:0]carryOut ;
  integer k=1;
  wire tcarry;
  assign tcarry = (invertB && operation[1] == 1)? 1'b1 : 1'b0;
  // Instantiate 32 1-bit ALUs for each bit position
  ALU_1bit ALU0( 
    aluSrc1[0], 
    aluSrc2[0], 
    invertA, 
    invertB, 
    operation, 
    tcarry, 
    1'b0, 
    tr[0],  
    carryOut[1]
  );
  
  genvar i;
  generate
    for (i = 1; i < 32; i = i + 1) begin : alu_instances
      ALU_1bit alu_inst (
        .a(aluSrc1[i]),
        .b(aluSrc2[i]),
        .invertA(invertA),
        .invertB(invertB),
        .operation(operation),
        .carryIn(carryOut[i]),
        .less(1'b0),
        .result(tr[i]),
        .carryOut(carryOut[i+1])
      );
    end
  endgenerate
  wire temp;
  assign temp=tr[31];
  assign result=
    (operation == 2'b11&&invertA==0&&invertB==1&&temp==1)?32'b1:
    (operation == 2'b11&&invertA==0&&invertB==1&&temp==0)?32'b0:
    tr;
                                                          
  assign zero = (result == 0);
  assign overflow =  ((aluSrc1[31] == aluSrc2[31]) && (aluSrc1[31]!=result[31])) ;
  
endmodule
