/*
 * Fully Connected (Dense) Layer Module
 * Implements matrix-vector multiplication with ReLU activation
 * 
 * Configuration:
 *   - Input: Variable size flattened feature vector
 *   - Output: Configurable number of neurons
 *   - Activation: ReLU (can be disabled for output layer)
 * 
 * This module performs: output = ReLU(weights * input + bias)
 */

module fc_layer #(
    parameter INPUT_SIZE = 32,
    parameter OUTPUT_SIZE = 32,
    parameter USE_RELU = 1  // 1 for ReLU, 0 for linear (output layer)
)(
    input wire clk,
    input wire rst,
    input wire start,
    input wire signed [7:0] data_in,
    input wire data_valid,
    output reg signed [15:0] data_out,  // 16-bit output for logits
    output reg data_out_valid,
    output reg done
);

    // FSM states
    localparam IDLE    = 2'b00;
    localparam LOAD    = 2'b01;
    localparam COMPUTE = 2'b10;
    localparam OUTPUT  = 2'b11;
    
    reg [1:0] state;
    reg signed [7:0] input_buffer [0:INPUT_SIZE-1];
    reg [7:0] input_count;
    reg [7:0] output_count;
    reg [7:0] neuron_idx;
    reg [7:0] weight_idx;
    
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
    
    // Simplified weight storage (placeholder - real weights from training)
    // In actual implementation, these would be loaded from parameters
    reg signed [7:0] weights [0:OUTPUT_SIZE-1][0:INPUT_SIZE-1];
    reg signed [7:0] biases [0:OUTPUT_SIZE-1];
    reg signed [15:0] neuron_output [0:OUTPUT_SIZE-1];
    
    // Initialize placeholder weights
    integer i, j;
    initial begin
        for (i = 0; i < OUTPUT_SIZE; i = i + 1) begin
            biases[i] = 8'sd0;
            for (j = 0; j < INPUT_SIZE; j = j + 1) begin
                weights[i][j] = 8'sd1;  // Placeholder
            end
        end
    end
    
    // Main FSM
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            input_count <= 8'd0;
            output_count <= 8'd0;
            neuron_idx <= 8'd0;
            weight_idx <= 8'd0;
            data_out <= 16'sd0;
            data_out_valid <= 1'b0;
            done <= 1'b0;
            mac_en <= 1'b0;
            mac_clear <= 1'b1;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    data_out_valid <= 1'b0;
                    mac_clear <= 1'b1;
                    if (start) begin
                        state <= LOAD;
                        input_count <= 8'd0;
                    end
                end
                
                LOAD: begin
                    if (data_valid) begin
                        input_buffer[input_count] <= data_in;
                        input_count <= input_count + 8'd1;
                        if (input_count == INPUT_SIZE - 1) begin
                            state <= COMPUTE;
                            neuron_idx <= 8'd0;
                            weight_idx <= 8'd0;
                            mac_clear <= 1'b1;
                        end
                    end
                end
                
                COMPUTE: begin
                    if (neuron_idx < OUTPUT_SIZE) begin
                        if (weight_idx == 8'd0) begin
                            // Start new neuron computation
                            mac_clear <= 1'b1;
                            mac_en <= 1'b0;
                            weight_idx <= weight_idx + 8'd1;
                        end else if (weight_idx <= INPUT_SIZE) begin
                            // Accumulate weights * inputs
                            mac_clear <= 1'b0;
                            mac_en <= 1'b1;
                            mac_a <= weights[neuron_idx][weight_idx - 1];
                            mac_b <= input_buffer[weight_idx - 1];
                            weight_idx <= weight_idx + 8'd1;
                        end else begin
                            // Add bias and apply activation
                            mac_en <= 1'b0;
                            
                            // Add bias (scaled by Q3.4 format)
                            neuron_output[neuron_idx] <= mac_out + {biases[neuron_idx], 4'b0000};
                            
                            // Move to next neuron
                            neuron_idx <= neuron_idx + 8'd1;
                            weight_idx <= 8'd0;
                        end
                    end else begin
                        // All neurons computed
                        state <= OUTPUT;
                        output_count <= 8'd0;
                    end
                end
                
                OUTPUT: begin
                    if (output_count < OUTPUT_SIZE) begin
                        // Apply ReLU if enabled
                        if (USE_RELU && neuron_output[output_count][15]) begin
                            data_out <= 16'sd0;  // ReLU: max(0, x)
                        end else begin
                            data_out <= neuron_output[output_count];
                        end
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
