/////////////////////////////////////////////////////////////////////
// Design unit: test_cpu3
//            :
// File name  : test_cpu3.sv
//            :
// Description: Testbench for the XOR-extended CPU
//            :
// Original testbench: Mark Zwolinski, University of Southampton
//            :
// Student extension (2026): XORI sequence verification
//
// Assumptions:
// - imem2.sv contains the sequential XORI demonstration.
// - Switch input at address 31 supplies the initial value.
// - The final result is displayed at address 30.
/////////////////////////////////////////////////////////////////////

`timescale 1ns/1ps

module test_cpu3;

parameter int WORD_W = 8, OP_W = 3;

logic clock, n_reset;
logic [6:0] disp0, disp1;
logic [WORD_W-1:0] switches;

cpu3 #(.WORD_W(WORD_W), .OP_W(OP_W)) c3 (.*);

// Clock generation
initial clock = 1'b0;

always
begin
    #10ns clock = 1'b1;
    #10ns clock = 1'b0;
end

// Reset and switch initialization
initial
begin
    switches = 8'd0;
    n_reset = 1'b1;
    #1ns n_reset = 1'b0;
    #2ns n_reset = 1'b1;
end

// Simulate changing switch inputs
always
begin
    #110ns switches++;
end

// Verify the XORI sequence
initial
begin
    #960ns;

    if (c3.digits !== 8'h0D)
        $fatal(1, "FAIL: Expected 0D, got %h", c3.digits);
    else
        $display("PASS: CPU3 XORI sequence = 0D");

    $finish;
end

endmodule
