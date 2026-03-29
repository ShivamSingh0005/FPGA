/*
 * MAC (Multiply-Accumulate) Unit
 * 8-bit signed inputs, 16-bit accumulator output
 * Pipelined: 1 clock cycle per multiply-accumulate operation
 * 
 * Ports:
 *   clk       - Clock input
 *   rst       - Active high reset
 *   en        - Enable signal
 *   clear_acc - Clear accumulator
 *   a         - 8-bit signed input A
 *   b         - 8-bit signed input B
 *   acc_out   - 16-bit signed accumulator output
 */

module mac_unit (
    input wire clk,
    input wire rst,
    input wire en,
    input wire clear_acc,
    input wire signed [7:0] a,
    input wire signed [7:0] b,
    output reg signed [15:0] acc_out
);

    // Internal signals
    reg signed [15:0] product;
    reg signed [15:0] accumulator;
    
    // Multiply and accumulate
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            product <= 16'sd0;
            accumulator <= 16'sd0;
            acc_out <= 16'sd0;
        end else if (clear_acc) begin
            accumulator <= 16'sd0;
            acc_out <= 16'sd0;
        end else if (en) begin
            // Multiply stage
            product <= a * b;
            // Accumulate stage
            accumulator <= accumulator + product;
            acc_out <= accumulator + product;
        end
    end

endmodule
