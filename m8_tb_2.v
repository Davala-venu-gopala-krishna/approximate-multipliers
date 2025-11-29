`timescale 1ns/1ps

module tb_k_sweep_compare;
    reg  [7:0] A, B;
    wire [15:0] P;

    integer i;
    reg [15:0] exact;
    reg [15:0] error;
    reg [15:0] abs_error;
    integer k;

    // Change value of k here manually if needed
    parameter MAX_K = 2;

    // DUT (Device Under Test) instantiation with parameterized k
    // We override "k" dynamically by recompiling this file with different "k"
    m8_cp13_k #( .k(MAX_K) ) uut (
        .A(A),
        .B(B),
        .P(P)
    );

    initial begin
        $display("K=%0d\nTime\tA\tB\tApprox\tExact\tError", MAX_K);
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_k_sweep_compare);

        // Test cases
        A = 8'h01; B = 8'h01; #10; report;
        A = 8'h0F; B = 8'h03; #10; report;
        A = 8'hFF; B = 8'hFF; #10; report;
        A = 8'hAA; B = 8'h55; #10; report;
        A = 8'h12; B = 8'h34; #10; report;
        A = 8'h00; B = 8'hFF; #10; report;
        A = 8'h80; B = 8'h02; #10; report;
        A = 8'h07; B = 8'h07; #10; report;

        $finish;
    end

    task report;
        begin
            exact = A * B;
            error = exact - P;
            abs_error = (error[15] == 1) ? (~error + 1) : error;
            $display("%0t\t%h\t%h\t%h\t%h\t%d", $time, A, B, P, exact, abs_error);
        end
    endtask
endmodule