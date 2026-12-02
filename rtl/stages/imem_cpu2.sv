
/////////////////////////////////////////////////////////////////////
// Design unit: imem_cpu2
//            :
// File name  : imem_cpu2.sv
//            :
// Description: Instruction memory for CPU2
//            : Reads two numbers from switches and displays their sum
//            :
// Based on the original imem.sv by Mark Zwolinski
// School of Electronics and Computer Science
// University of Southampton
/////////////////////////////////////////////////////////////////////

module imem_cpu2 #(parameter WORD_W = 8, OP_W = 3)
               (input logic [WORD_W-OP_W-1:0] Iaddress,
                output logic [WORD_W-1:0] Idata);

`include "opcodes.svh"

always_comb
  begin
  Idata = 0;
  case (Iaddress)

    0: Idata = {`LOAD, 5'd31};   // Read first number from switches
    1: Idata = {`STORE, 5'd29};  // Save first number in memory

    2: Idata = {`LOAD, 5'd31};   // Read second number from switches
    3: Idata = {`ADD, 5'd29};    // Add first number to second

    4: Idata = {`STORE, 5'd30};  // Display the sum

    5: Idata = {`BNE, 5'd0};     // Repeat if sum is not zero
    6: Idata = {`ADDI, 5'd1};    // Handle zero sum
    7: Idata = {`BNE, 5'd0};     // Repeat from instruction 0

    default: Idata = 0;

  endcase
  end

endmodule
