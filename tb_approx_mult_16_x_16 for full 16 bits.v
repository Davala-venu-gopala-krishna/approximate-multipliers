// Testbench for approx_mult_16x16

module tb_approx_mult_16x16;
    reg [15:0] A, B;
    wire [31:0] P;

    // Instantiate the multiplier
    approx_mult_16x16 uut (
        .A(A),
        .B(B),
        .P(P)
    );

    initial begin
        $display("Time\tA\t\tB\t\tProduct");
        $monitor("%0t\t%h\t%h\t%h", $time, A, B, P);

        A = 16'h0001; B = 16'h0001; #10;
        A = 16'h00F0; B = 16'h0003; #10;
        A = 16'h00FF; B = 16'h00FF; #10;
        A = 16'hAAAA; B = 16'h5555; #10;
        A = 16'h1234; B = 16'h4321; #10;
        A = 16'hFFFF; B = 16'hFFFF; #10;

        $finish;
    end
endmodule
