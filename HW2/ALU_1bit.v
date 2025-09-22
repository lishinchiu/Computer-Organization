`include "Full_adder.v"
module ALU_1bit (
    a,
    b,
    invertA,
    invertB,
    operation,
    carryIn,
    less,
    result,
    carryOut
);

  // I/O ports
  input a;
  input b;
  input invertA;
  input invertB;
  input [2-1:0] operation;
  input carryIn;
  input less;

  output result;
  output carryOut;
  
  // Internal Signals
  wire result;
  wire carryOut;
  wire t_result;
  wire ta = invertA ? ~a : a;
  wire tb = invertB ? ~b : b;
  Full_adder adder(
    .carryIn(carryIn),
    .input1(ta),
    .input2(tb),
    .sum(t_result),
    .carryOut(carryOut)
  );
  // Main function
  assign result =
    (operation == 2'b10&&invertA==0&&invertB==0) ?t_result : 
    (operation == 2'b10&&invertA==0&&invertB==1) ?t_result :
    (operation == 2'b01&&invertA==0&&invertB==0) ? a & b :
    (operation == 2'b00&&invertA==0&&invertB==0) ? a | b :
    (operation == 2'b00&&invertA==1&&invertB==1) ? (~a) & (~b) :
    (operation == 2'b01&&invertA==1&&invertB==1) ? (~a) | (~b) :
    (operation == 2'b11&&invertA==0&&invertB==1) ? t_result  :
    1'b0;  

    
endmodule
