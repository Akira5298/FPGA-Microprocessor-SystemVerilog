`timescale 1ns/1ps

/////////////////////////////////////////////////////////////////////
// Direct-mode XOR test program
// Separate from the original imem2.sv
/////////////////////////////////////////////////////////////////////

module imem #(parameter WORD_W = 8, OP_W = 3)
             (input logic [WORD_W-OP_W-1:0] Iaddress,
              output logic [WORD_W-1:0] Idata);

`include "opcodes.svh"

always_comb
begin
    Idata = 0;

    case (Iaddress)

        // Load 21 into the register
        0: Idata = {`ADDI, 5'd21};

        // Store 21 at memory address 29
        1: Idata = {`STORE, 5'd29};

        // Read 15 from the switches
        2: Idata = {`LOAD, 5'd31};

        // XOR 15 with the value at address 29
        3: Idata = {`XOR, 5'd29};

        // Display the result
        4: Idata = {`STORE, 5'd30};

        // Remain here
        5: Idata = {`BNE, 5'd5};

        default: Idata = 0;

    endcase
end

endmodule

