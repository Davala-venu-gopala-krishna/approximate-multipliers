

module m8_cp13_k #(parameter k = 2) (
    input  wire [7:0] A,
    input  wire [7:0] B,
    output wire [15:0] P
);  
    wire [7:0][7:0] pp;
    genvar i, j;

  
    generate
        for (i = 0; i < 8; i = i + 1) begin: pp_gen
            for (j = 0; j < 8; j = j + 1) begin: pp_row
                assign pp[i][j] = A[i] & B[j];
            end
        end
    endgenerate

  
    wire approx_sum [0:7][0:3];
    wire approx_carry [0:7][0:3];

    generate
        for (i = 0; i < 8; i = i + 1) begin: approx_stage
            if (i < (8 - k - 1)) begin
                for (j = 0; j < 4; j = j + 1) begin: cp3_row
                    approx_42_cp3 u_cp3 (
                        .x1(pp[i][2*j]),
                        .x2(pp[i][2*j+1]),
                        .x3(1'b0),
                        .x4(1'b0),
                        .y1(approx_sum[i][j]),
                        .y2(approx_carry[i][j])
                    );
                end
            end else if (i == (8 - k - 1)) begin
                for (j = 0; j < 4; j = j + 1) begin: cp1_row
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

    // Accurate partial products for MSB rows (8-k to 7)
    wire [15:0] accurate_sum [0:7];
    generate
        for (i = 0; i < 8; i = i + 1) begin: accurate_rows
            if (i < k) begin
                assign accurate_sum[i] = {8'b0, pp[8 - k + i]} << (8 - k + i);
            end else begin
                assign accurate_sum[i] = 16'b0;
            end
        end
    endgenerate

    // Sum all accurate and approximate rows
    reg [15:0] acc_total;
    reg [15:0] approx_total;
    reg [15:0] P_reg;
    integer m, n, t;

    always @(*) begin
        acc_total = 16'b0;
        for (m = 0; m < k; m = m + 1)
            acc_total = acc_total + accurate_sum[m];

        approx_total = 16'b0;
        for (n = 0; n < (8 - k); n = n + 1)
            for (t = 0; t < 4; t = t + 1)
                approx_total = approx_total + {12'b0, approx_sum[n][t]} + {12'b0, approx_carry[n][t]};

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