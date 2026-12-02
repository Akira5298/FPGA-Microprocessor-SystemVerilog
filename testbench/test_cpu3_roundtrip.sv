`timescale 1ns/1ps

/////////////////////////////////////////////////////////////////////
// Design unit: test_cpu3_roundtrip
// File name  : test_cpu3_roundtrip.sv
// Description: Verify XOR encryption/decryption round-trip
// Test key   : 24 (5'b11000)
//
// Pass 1: Ciphertext XOR key = decrypted data
// Pass 2: Decrypted data XOR key = original ciphertext
/////////////////////////////////////////////////////////////////////

module test_cpu3_roundtrip;

parameter int WORD_W = 8, OP_W = 3;

localparam logic [7:0] TEST_KEY = 8'd10;

logic clock, n_reset;
logic [6:0] disp0, disp1;
logic [WORD_W-1:0] switches;

logic [7:0] ciphertext [0:7];
logic [7:0] decrypted  [0:7];

integer i;

cpu3 #(.WORD_W(WORD_W), .OP_W(OP_W)) c3 (.*);

// Clock generation
initial clock = 1'b0;

always begin
    #10 clock = 1'b1;
    #10 clock = 1'b0;
end

// Test both operations
initial begin

    // Original ciphertext: "oiytmmvk"
    ciphertext[0] = 8'd15;
    ciphertext[1] = 8'd9;
    ciphertext[2] = 8'd25;
    ciphertext[3] = 8'd20;
    ciphertext[4] = 8'd13;
    ciphertext[5] = 8'd13;
    ciphertext[6] = 8'd22;
    ciphertext[7] = 8'd11;

    switches = TEST_KEY;
    n_reset = 1'b1;

    // Load original ciphertext into data memory
    for (i = 0; i < 8; i = i + 1)
        c3.dmem0.mem[i] = ciphertext[i];

    // Reset and start CPU
    #1 n_reset = 1'b0;
    #2 n_reset = 1'b1;

    // Allow first program execution to finish
    #1200;

    // Check decryption results
    for (i = 0; i < 8; i = i + 1) begin

        decrypted[i] = c3.dmem0.mem[i + 8];

        if (decrypted[i] !==
            (ciphertext[i] ^ TEST_KEY))
            $fatal(1,
                "FAIL: Decryption error at character %0d", i);
    end

    $display("PASS: All 8 characters decrypted");

    // Prepare second execution
    // Use decrypted values as new inputs
    n_reset = 1'b0;

    for (i = 0; i < 8; i = i + 1)
        c3.dmem0.mem[i] = decrypted[i];

    // Restart CPU from instruction 0
    #3 n_reset = 1'b1;

    // Allow second execution to finish
    #1200;

    // Check that original ciphertext is recovered
    for (i = 0; i < 8; i = i + 1) begin

        if (c3.dmem0.mem[i + 8] !== ciphertext[i])
            $fatal(1,
                "FAIL: Round-trip error at character %0d", i);
    end

    // Final character 'k' = decimal 11 = hex 0B
    if (c3.digits !== 8'h0B)
        $fatal(1,
            "FAIL: Expected display 0B, got %h",
            c3.digits);

    $display("PASS: All 8 characters encrypted");
    $display("PASS: Original ciphertext recovered");
    $display("PASS: XOR encryption-decryption round-trip");

    $finish;
end

endmodule
