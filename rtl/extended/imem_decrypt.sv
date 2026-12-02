/////////////////////////////////////////////////////////////////////
// Design unit: imem
// File name  : imem_decrypt.sv
// Description: Eight-character XOR decryption program
// Based on the original CPU instruction memory by
// Mark Zwolinski, University of Southampton
/////////////////////////////////////////////////////////////////////

module imem #(parameter WORD_W = 8, OP_W = 3)
             (input logic [WORD_W-OP_W-1:0] Iaddress,
              output logic [WORD_W-1:0] Idata);

`include "opcodes.svh"

always_comb
begin
    Idata = 0;

    case (Iaddress)

        // Read XOR key from switches and store at address 29
        0: Idata = {`LOAD,  5'd31};
        1: Idata = {`STORE, 5'd29};

        // Decrypt first character: memory[0] -> memory[8]
        2: Idata = {`LOAD,  5'd0};
        3: Idata = {`XOR,   5'd29};
        4: Idata = {`STORE, 5'd8};

        // Second character
        5: Idata = {`LOAD,  5'd1};
        6: Idata = {`XOR,   5'd29};
        7: Idata = {`STORE, 5'd9};

        // Third character
        8:  Idata = {`LOAD,  5'd2};
        9:  Idata = {`XOR,   5'd29};
        10: Idata = {`STORE, 5'd10};

        // Fourth character
        11: Idata = {`LOAD,  5'd3};
        12: Idata = {`XOR,   5'd29};
        13: Idata = {`STORE, 5'd11};

        // Fifth character
        14: Idata = {`LOAD,  5'd4};
        15: Idata = {`XOR,   5'd29};
        16: Idata = {`STORE, 5'd12};

        // Sixth character
        17: Idata = {`LOAD,  5'd5};
        18: Idata = {`XOR,   5'd29};
        19: Idata = {`STORE, 5'd13};

        // Seventh character
        20: Idata = {`LOAD,  5'd6};
        21: Idata = {`XOR,   5'd29};
        22: Idata = {`STORE, 5'd14};

        // Eighth character
        23: Idata = {`LOAD,  5'd7};
        24: Idata = {`XOR,   5'd29};
        25: Idata = {`STORE, 5'd15};

        // Display the final decrypted character
        26: Idata = {`STORE, 5'd30};

        // Ensure nonzero result, then stop in a branch loop
        27: Idata = {`ADDI,  5'd1};
        28: Idata = {`BNE,   5'd28};

        default: Idata = 0;

    endcase
end

endmodule
