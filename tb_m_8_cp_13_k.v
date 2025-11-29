// Testbench for m8_cp13_k: 8x8 Approximate Multiplier with configurable accurate MSBs

module tb_m8_cp13_k;

    reg  [7:0] A, B;
    wire [15:0] P;

    // Instantiate the multiplier with k = 4 accurate MSBs
    m8_cp13_k #( .k(4) ) uut (
        .A(A),
        .B(B),
        .P(P)
    );

    initial begin
        $display("Time\tA\t\tB\t\tP (Product)");
        $monitor("%0t\t%h\t%h\t%h", $time, A, B, P);

        // Test Vectors
        A = 8'h01; B = 8'h01; #10;
        A = 8'h0F; B = 8'h03; #10;
        A = 8'hFF; B = 8'hFF; #10;
        A = 8'hAA; B = 8'h55; #10;
        A = 8'h12; B = 8'h34; #10;
        A = 8'h00; B = 8'hFF; #10;
        A = 8'h80; B = 8'h02; #10;

        $finish;
    end
endmodule
