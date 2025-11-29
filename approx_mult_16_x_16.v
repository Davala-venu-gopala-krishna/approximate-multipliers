// Top-level 16x16 approximate multiplier using CP3 (Class 2) in Stage 1 and CP1 (Class 1) in later stages
// Accurate compressors used for k most significant columns

module approx_mult_16x16 #(parameter k = 6) (
    input  wire [15:0] A,
    input  wire [15:0] B,
    output wire [31:0] P
);

    wire [15:0][15:0] pp;
    genvar i, j;
    generate
        for (i = 0; i < 16; i = i + 1) begin: pp_gen
            for (j = 0; j < 16; j = j + 1) begin: pp_row
                assign pp[i][j] = A[i] & B[j];
            end
        end
    endgenerate

    // First Reduction Stage using Class 2 Compressor (CP3)
    wire [15:0] stage1_sum [15:0];
    wire [15:0] stage1_carry [15:0];

    generate
        for (i = 0; i < 16; i = i + 1) begin: stage1
            for (j = 0; j < 14; j = j + 2) begin: col
                approx_42_cp3 u_cp3 (
                    .x1(pp[i][j]),
                    .x2(pp[i][j+1]),
                    .x3(1'b0),
                    .x4(1'b0),
                    .y1(stage1_sum[i][j >> 1]),
                    .y2(stage1_carry[i][j >> 1])
                );
            end
        end
    endgenerate

    // Second Reduction Stage using Class 1 Compressor (CP1) or Accurate FA/HA
    wire [31:0] reduced_sum = 0;
    wire [31:0] reduced_carry = 0;
    // Compress and reduce stage1_sum and stage1_carry here

    wire [31:0] final_sum;
    assign final_sum = reduced_sum + reduced_carry;
    assign P = final_sum;

endmodule

// Class 2 Approximate Compressor CP3
module approx_42_cp3 (
    input  wire x1, x2, x3, x4,
    output wire y1, y2
);
    assign y1 = x1 | x2;
    assign y2 = x3 | x4;
endmodule

// Class 1 Approximate Compressor CP1
module approx_42_cp1 (
    input wire x1, x2, x3, x4,
    output wire sum, carry
);
    assign carry = (x4 | x3) & (x2 | x1) | (x4 & x3) | (x2 & x1);
    assign sum   = x4 ^ x3 ^ x2 ^ x1 | (x4 & x3 & x2 & x1);
endmodule
