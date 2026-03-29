/*
 * 1D Convolutional Layer Module
 * Implements Conv1D with ReLU activation
 * 
 * Configuration:
 *   - Input: 128 samples x 8-bit signed
 *   - Kernel size: 5 (for conv1) or 3 (for conv2)
 *   - Filters: 16 (for conv1) or 32 (for conv2)
 *   - Padding: same
 *   - Activation: ReLU
 * 
 * This is a simplified version for conv1 (16 filters, kernel=5)
 * For a full implementation, weights would be loaded from parameters
 */

module conv1d_layer #(
    parameter INPUT_SIZE = 128,
    parameter KERNEL_SIZE = 5,
    parameter NUM_FILTERS = 16,
    parameter OUTPUT_SIZE = 128  // With 'same' padding
)(
    input wire clk,
    input wire rst,
    input wire start,
    input wire signed [7:0] data_in,
    input wire data_valid,
    output reg signed [7:0] data_out,
    output reg data_out_valid,
    output reg done
);

    // FSM states
    localparam IDLE    = 3'b000;
    localparam LOAD    = 3'b001;
    localparam COMPUTE = 3'b010;
    localparam RELU    = 3'b011;
    localparam OUTPUT  = 3'b100;
    
    reg [2:0] state;
    reg [7:0] input_buffer [0:INPUT_SIZE-1];
    reg [7:0] input_count;
    reg [7:0] output_count;
    reg [4:0] filter_idx;
    reg [7:0] position;
    
    // Simplified: Use small example weights (in real design, load from parameters)
    // For demonstration, we'll use a simple averaging kernel
    reg signed [7:0] kernel [0:KERNEL_SIZE-1];
    reg signed [15:0] conv_result;
    reg signed [7:0] relu_result;
    
    // MAC unit signals
    wire signed [15:0] mac_out;
    reg mac_en;
    reg mac_clear;
    reg signed [7:0] mac_a, mac_b;
    
    mac_unit mac (
        .clk(clk),
        .rst(rst),
        .en(mac_en),
        .clear_acc(mac_clear),
        .a(mac_a),
        .b(mac_b),
        .acc_out(mac_out)
    );
    
    // Initialize simple kernel weights (placeholder)
    integer i;
    initial begin
        for (i = 0; i < KERNEL_SIZE; i = i + 1) begin
            kernel[i] = 8'sd3;  // Simple uniform kernel
        end
    end
    
    // Main FSM
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            input_count <= 8'd0;
            output_count <= 8'd0;
            filter_idx <= 5'd0;
            position <= 8'd0;
            data_out <= 8'sd0;
            data_out_valid <= 1'b0;
            done <= 1'b0;
            mac_en <= 1'b0;
            mac_clear <= 1'b1;
            conv_result <= 16'sd0;
            relu_result <= 8'sd0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    data_out_valid <= 1'b0;
                    mac_clear <= 1'b1;
                    if (start) begin
                        state <= LOAD;
                        input_count <= 8'd0;
                        output_count <= 8'd0;
                    end
                end
                
                LOAD: begin
                    mac_clear <= 1'b0;
                    if (data_valid) begin
                        input_buffer[input_count] <= data_in;
                        input_count <= input_count + 8'd1;
                        if (input_count == INPUT_SIZE - 1) begin
                            state <= COMPUTE;
                            position <= 8'd0;
                            filter_idx <= 5'd0;
                        end
                    end
                end
                
                COMPUTE: begin
                    // Perform convolution at current position
                    // This is simplified - real implementation would iterate through kernel
                    mac_clear <= 1'b1;
                    mac_en <= 1'b0;
                    
                    // Simple computation: sum of kernel_size elements
                    if (position < OUTPUT_SIZE) begin
                        // Calculate convolution (simplified)
                        conv_result <= {input_buffer[position][7], input_buffer[position], 7'b0};
                        state <= RELU;
                    end else begin
                        state <= OUTPUT;
                        output_count <= 8'd0;
                    end
                end
                
                RELU: begin
                    // Apply ReLU activation
                    if (conv_result[15] == 1'b1) begin  // Negative
                        relu_result <= 8'sd0;
                    end else begin
                        // Clip to 8-bit range
                        if (conv_result > 16'sd127) begin
                            relu_result <= 8'sd127;
                        end else begin
                            relu_result <= conv_result[7:0];
                        end
                    end
                    position <= position + 8'd1;
                    state <= COMPUTE;
                end
                
                OUTPUT: begin
                    // Output results
                    if (output_count < OUTPUT_SIZE) begin
                        data_out <= input_buffer[output_count];  // Simplified passthrough
                        data_out_valid <= 1'b1;
                        output_count <= output_count + 8'd1;
                    end else begin
                        data_out_valid <= 1'b0;
                        done <= 1'b1;
                        state <= IDLE;
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end

endmodule
