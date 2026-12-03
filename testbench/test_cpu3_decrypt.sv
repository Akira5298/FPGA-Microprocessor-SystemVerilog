`timescale 1ns/1ps

/////////////////////////////////////////////////////////////////////
// Design unit: test_cpu3_decrypt
// Description: Verify eight-character XOR decryption
// Test key: 24 (five-bit value 11000)
/////////////////////////////////////////////////////////////////////

module test_cpu3_decrypt;

parameter int WORD_W = 8, OP_W = 3;

localparam logic [7:0] TEST_KEY = 8'd10;

logic clock, n_reset;
logic [6:0] disp0, disp1;
logic [WORD_W-1:0] switches;

logic [7:0] ciphertext [0:7];
integer i;

cpu3 #(.WORD_W(WORD_W), .OP_W(OP_W)) c3 (.*);

initial begin
    $dumpfile("build/cpu3_decrypt.vcd");
    $dumpvars(0, test_cpu3_decrypt);
end

// Clock
initial clock = 1'b0;

always begin
    #10 clock = 1'b1;
    #10 clock = 1'b0;
end

// Initialise ciphertext, switches and reset
initial begin

    // "oiytmmvk" using D11 five-bit encoding
    ciphertext[0] = 8'd15;  // o
    ciphertext[1] = 8'd9;   // i
    ciphertext[2] = 8'd25;  // y
    ciphertext[3] = 8'd20;  // t
    ciphertext[4] = 8'd13;  // m
    ciphertext[5] = 8'd13;  // m
    ciphertext[6] = 8'd22;  // v
    ciphertext[7] = 8'd11;  // k

    switches = TEST_KEY;

    // Preload ciphertext into data memory
    //for (i = 0; i < 8; i = i + 1)
    //    c3.dmem0.mem[i] = ciphertext[i];

    n_reset = 1'b1;
    #1 n_reset = 1'b0;
    #2 n_reset = 1'b1;
end

// Verify the decrypted results
initial begin
    #1200;

    if (c3.dmem0.mem[29] !== TEST_KEY)
        $fatal(1, "FAIL: XOR key not stored correctly");

    for (integer j = 0; j < 8; j = j + 1) begin

        if (c3.dmem0.mem[j + 8] !==
            (ciphertext[j] ^ TEST_KEY))
            $fatal(1,
                "FAIL: Character %0d. Expected %0d, got %0d",
                j,
                ciphertext[j] ^ TEST_KEY,
                c3.dmem0.mem[j + 8]);

        $display("Character %0d: %0d XOR %0d = %0d",
                 j,
                 ciphertext[j],
                 TEST_KEY,
                 c3.dmem0.mem[j + 8]);
    end

    if (c3.digits !== 8'h01)
        $fatal(1, "FAIL: Expected display 13, got %h",
               c3.digits);

    $display("PASS: All 8 XOR decryptions verified");
    $finish;
end

endmodule
