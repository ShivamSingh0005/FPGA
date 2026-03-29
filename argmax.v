/*
 * ArgMax Module
 * Finds the index of the maximum value among 4 inputs
 * Used for final classification decision
 * 
 * Inputs: 4 signed 16-bit values (logits from output layer)
 * Output: 2-bit class index (00=Normal, 01=Drone, 10=Aircraft, 11=Vehicle)
 */

module argmax (
    input wire clk,
    input wire rst,
    input wire start,
    input wire signed [15:0] logit_0,
    input wire signed [15:0] logit_1,
    input wire signed [15:0] logit_2,
    input wire signed [15:0] logit_3,
    output reg [1:0] class_out,
    output reg done
);

    // Internal registers for comparison
    reg signed [15:0] max_value;
    reg [1:0] max_index;
    
    // Combinational logic for finding maximum
    always @(*) begin
        // Initialize with first value
        max_value = logit_0;
        max_index = 2'b00;
        
        // Compare with remaining values
        if (logit_1 > max_value) begin
            max_value = logit_1;
            max_index = 2'b01;
        end
        
        if (logit_2 > max_value) begin
            max_value = logit_2;
            max_index = 2'b10;
        end
        
        if (logit_3 > max_value) begin
            max_value = logit_3;
            max_index = 2'b11;
        end
    end
    
    // Sequential logic for output
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            class_out <= 2'b00;
            done <= 1'b0;
        end else if (start) begin
            class_out <= max_index;
            done <= 1'b1;
        end else begin
            done <= 1'b0;
        end
    end

endmodule
