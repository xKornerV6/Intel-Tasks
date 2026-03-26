`include "quadra.vh"

module quadra
(
    input  ck_t clk, 
    input  rs_t rst, 
    input  x2_t x2,  
    input  a_t  a,   
    input  b_t  b,   
    input  c_t  c,   
    output y_t  y    
);

    // 1. x2^2 (u0.17 * u0.17 = u0.34)
    logic [33:0] x2_sq; 
    assign x2_sq = x2 * x2;

    // 2. b * x2 (s3.16 * s0.17 = s3.33)
    logic signed [35:0] b_x2;
    assign b_x2 = $signed(b) * $signed({1'b0, x2});

    // 3. c * x2_sq (s2.11 * s0.34 = s2.45)
    logic signed [46:0] c_x2sq;
    assign c_x2sq = $signed(c) * $signed({1'b0, x2_sq});

    // 4. Sumowanie z zachowaniem znaku (Shift Arithmetic <<< oraz >>>)
    /* verilator lint_off WIDTH */
    assign y = ($signed(a) <<< 1) + (b_x2 >>> 10) + (c_x2sq >>> 22);
    /* verilator lint_on WIDTH */

endmodule