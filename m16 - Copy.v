// M16_CP13_k: 16x16 approximate multiplier with CP3 in early rows, CP1 in final approx row, and accurate MSBs

module m16_cp13_k #(parameter k = 8) (
    input  wire [15:0] A,
    input  wire [15:0] B,
    output wire [31:0] P
);
    wire [15:0][15:0] pp;
    genvar i, j;

    // Generate partial products
    generate
        for (i = 0; i < 16; i = i + 1) begin: pp_gen
            for (j = 0; j < 16; j = j + 1) begin: pp_row
                assign pp[i][j] = A[i] & B[j];
            end
        end
    endgenerate

    // Approximate compression: CP3 for early rows, CP1 for last approx row
    wire approx_sum [0:15][0:7];
    wire approx_carry [0:15][0:7];

    generate
        for (i = 0; i < 16; i = i + 1) begin: approx_stage
            if (i < (16 - k - 1)) begin
                for (j = 0; j < 8; j = j + 1) begin: cp3_row
                    approx_42_cp3 u_cp3 (
                        .x1(pp[i][2*j]),
                        .x2(pp[i][2*j+1]),
                        .x3(1'b0),
                        .x4(1'b0),
                        .y1(approx_sum[i][j]),
                        .y2(approx_carry[i][j])
                    );
                end
            end else if (i == (16 - k - 1)) begin
                for (j = 0; j < 8; j = j + 1) begin: cp1_row
                    approx_42_cp1 u_cp1 (
                        .x1(pp[i][2*j]),
                        .x2(pp[i][2*j+1]),
                        .x3(1'b0),
                        .x4(1'b0),
                        .sum(approx_sum[i][j]),
                        .carry(approx_carry[i][j])
                    );
                end
            end
        end
    endgenerate

    // Accurate partial products for MSB rows (16-k to 15)
    wire [31:0] accurate_sum [0:15];
    generate
        for (i = 0; i < 16; i = i + 1) begin: accurate_rows
            if (i < k) begin
                assign accurate_sum[i] = {16'b0, pp[16 - k + i]} << (16 - k + i);
            end else begin
                assign accurate_sum[i] = 32'b0;
            end
        end
    endgenerate

    // Sum all accurate and approximate rows
    reg [31:0] acc_total;
    reg [31:0] approx_total;
    reg [31:0] P_reg;
    integer m, n, t;

    always @(*) begin
        acc_total = 32'b0;
        for (m = 0; m < k; m = m + 1)
            acc_total = acc_total + accurate_sum[m];

        approx_total = 32'b0;
        for (n = 0; n < (16 - k); n = n + 1)
            for (t = 0; t < 8; t = t + 1)
                approx_total = approx_total + {28'b0, approx_sum[n][t]} + {28'b0, approx_carry[n][t]};

        P_reg = approx_total + acc_total;
    end

    assign P = P_reg;
endmodule

// Class 2 Approximate Compressor (CP3)
module approx_42_cp3 (
    input  wire x1, x2, x3, x4,
    output wire y1, y2
);
    assign y1 = x1 | x2;
    assign y2 = x3 | x4;
endmodule

// Class 1 Approximate Compressor (CP1)
module approx_42_cp1 (
    input wire x1, x2, x3, x4,
    output wire sum, carry
);
    assign carry = (x4 | x3) & (x2 | x1) | (x4 & x3) | (x2 & x1);
    assign sum   = x4 ^ x3 ^ x2 ^ x1 | (x4 & x3 & x2 & x1);
endmodule
