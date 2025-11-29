// M8_CP13_k: 8x8 approximate multiplier with configurable accurate MSB columns (parameter k)
// Uses CP3 in stage 1, CP1 in stage n, and full adder for k most significant columns

module m8_cp13_k #(parameter k = 4) (
    input  wire [7:0] A,
    input  wire [7:0] B,
    output wire [15:0] P
);
    wire [7:0][7:0] pp;
    genvar i, j;

    // Generate partial products
    generate
        for (i = 0; i < 8; i = i + 1) begin: pp_gen
            for (j = 0; j < 8; j = j + 1) begin: pp_row
                assign pp[i][j] = A[i] & B[j];
            end
        end
    endgenerate

    // Stage 1: Compress lower rows (0 to 7-k) using CP3
    wire [7:0] approx_sum [7-k-1:0];
    wire [7:0] approx_carry [7-k-1:0];
    generate
        for (i = 0; i < (8 - k); i = i + 1) begin: cp3_stage
            for (j = 0; j < 8; j = j + 2) begin: cp3_row
                approx_42_cp3 u_cp3 (
                    .x1(pp[i][j]),
                    .x2(pp[i][j+1]),
                    .x3(1'b0),
                    .x4(1'b0),
                    .y1(approx_sum[i][j >> 1]),
                    .y2(approx_carry[i][j >> 1])
                );
            end
        end
    endgenerate

    // Stage 2: Use accurate sum for MSB rows (8-k to 7)
    wire [15:0] accurate_sum [k-1:0];
    generate
        for (i = (8 - k); i < 8; i = i + 1) begin: accurate_stage
            assign accurate_sum[i - (8 - k)] = {8'b0, pp[i]} << i;
        end
    endgenerate

    // Combine all partial results
    wire [15:0] sum1 = approx_sum[0] + approx_sum[1] + approx_carry[0];
    wire [15:0] sum2 = accurate_sum[0] + accurate_sum[1];
    wire [15:0] sum3 = (k > 2) ? accurate_sum[2] + accurate_sum[3] : 16'b0;
    wire [15:0] result = sum1 + sum2 + sum3;

    assign P = result;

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
