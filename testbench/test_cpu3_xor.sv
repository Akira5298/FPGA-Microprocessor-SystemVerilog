`timescale 1ns/1ps

/////////////////////////////////////////////////////////////////////
// Direct-mode XOR verification testbench
/////////////////////////////////////////////////////////////////////

module test_cpu3_xor;

parameter int WORD_W = 8, OP_W = 3;

logic clock, n_reset;
logic [6:0] disp0, disp1;
logic [WORD_W-1:0] switches;

cpu3 #(.WORD_W(WORD_W), .OP_W(OP_W)) c3 (.*);

// Clock generation
initial clock = 1'b0;

always begin
    #10 clock = 1'b1;
    #10 clock = 1'b0;
end

// Reset and switches
initial begin
    switches = 8'd15;
    n_reset = 1'b1;
    #1 n_reset = 1'b0;
    #2 n_reset = 1'b1;
end

// Verify direct-mode XOR
initial begin
    #205;

    if (c3.dmem0.mem[29] !== 8'd21)
        $fatal(1, "FAIL: Memory address 29 is incorrect");

    if (c3.digits !== 8'h1A)
        $fatal(1, "FAIL: Expected 1A, got %h", c3.digits);

    $display("PASS: CPU3 direct-mode XOR = 1A");

    $finish;
end

endmodule