`timescale 1ns/1ps

module tb_k_sweep_16bit;
    reg  [15:0] A, B;
    wire [31:0] P;

    integer i;
    reg [31:0] exact;
    reg [31:0] error;
    reg [31:0] abs_error;
    integer k;

    // Set value of k here (0 to 16)
    parameter MAX_K = 16;

    // DUT instantiation with parameterized k
    m16_cp13_k #( .k(MAX_K) ) uut (
        .A(A),
        .B(B),
        .P(P)
    );

    initial begin
        $display("K=%0d\nTime\tA\t\tB\t\tApprox\t\tExact\t\tError", MAX_K);
        $dumpfile("dump_16bit.vcd");
        $dumpvars(0, tb_k_sweep_16bit);

        // Test cases
        A = 16'h0001; B = 16'h0001; #10; report;
        A = 16'h00FF; B = 16'h0003; #10; report;
        A = 16'hFFFF; B = 16'hFFFF; #10; report;
        A = 16'hAAAA; B = 16'h5555; #10; report;
        A = 16'h1234; B = 16'h5678; #10; report;
        A = 16'h0000; B = 16'h00FF; #10; report;
        A = 16'h8000; B = 16'h0002; #10; report;
        A = 16'h0707; B = 16'h0707; #10; report;

        $finish;
    end

    task report;
        begin
            exact = A * B;
            error = exact - P;
            abs_error = (error[31] == 1) ? (~error + 1) : error;
            $display("%0t\t%h\t%h\t%h\t%h\t%d", $time, A, B, P, exact, abs_error);
        end
    endtask
endmodule
