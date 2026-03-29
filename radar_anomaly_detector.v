/*
 * Top-Level Module: Radar Anomaly Detector
 * Complete inference pipeline for radar signal classification
 * 
 * Pipeline stages:
 *   1. CONV1 -> POOL1
 *   2. CONV2 -> POOL2
 *   3. FLATTEN
 *   4. FC1 (Dense 32, ReLU)
 *   5. FC2 (Dense 4, Softmax/Linear)
 *   6. ARGMAX
 * 
 * Input: 128 samples of 8-bit signed radar signal
 * Output: 2-bit class index (00=Normal, 01=Drone, 10=Aircraft, 11=Vehicle)
 */

module radar_anomaly_detector (
    input wire clk,
    input wire rst,
    input wire start,
    input wire signed [7:0] signal_in,
    input wire signal_valid,
    output reg [1:0] class_out,
    output reg done
);

    // FSM states
    localparam IDLE     = 4'b0000;
    localparam LOAD     = 4'b0001;
    localparam CONV1    = 4'b0010;
    localparam POOL1    = 4'b0011;
    localparam CONV2    = 4'b0100;
    localparam POOL2    = 4'b0101;
    localparam FLATTEN  = 4'b0110;
    localparam FC1      = 4'b0111;
    localparam FC2      = 4'b1000;
    localparam ARGMAX   = 4'b1001;
    localparam DONE     = 4'b1010;
    
    reg [3:0] state;
    reg [7:0] sample_count;
    
    // Input buffer
    reg signed [7:0] input_buffer [0:127];
    
    // Feature maps (simplified sizes for demonstration)
    reg signed [7:0] conv1_output [0:127];  // After conv1 (128 samples, 16 filters -> simplified to 128)
    reg signed [7:0] pool1_output [0:63];   // After pool1 (64 samples)
    reg signed [7:0] conv2_output [0:63];   // After conv2 (64 samples, 32 filters -> simplified to 64)
    reg signed [7:0] pool2_output [0:31];   // After pool2 (32 samples)
    reg signed [7:0] flatten_output [0:31]; // Flattened (32 features)
    
    // FC layer outputs
    reg signed [15:0] fc1_output [0:31];    // 32 neurons
    reg signed [15:0] fc2_output [0:3];     // 4 output classes
    
    // Processing indices
    reg [7:0] process_idx;
    reg [7:0] output_idx;
    
    // Simplified computation registers
    reg signed [15:0] temp_sum;
    reg signed [7:0] temp_result;
    
    // ArgMax module signals
    reg argmax_start;
    wire [1:0] argmax_class;
    wire argmax_done;
    
    argmax argmax_inst (
        .clk(clk),
        .rst(rst),
        .start(argmax_start),
        .logit_0(fc2_output[0]),
        .logit_1(fc2_output[1]),
        .logit_2(fc2_output[2]),
        .logit_3(fc2_output[3]),
        .class_out(argmax_class),
        .done(argmax_done)
    );
    
    // Main FSM
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            sample_count <= 8'd0;
            process_idx <= 8'd0;
            output_idx <= 8'd0;
            class_out <= 2'b00;
            done <= 1'b0;
            argmax_start <= 1'b0;
            temp_sum <= 16'sd0;
            temp_result <= 8'sd0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 1'b0;
                    argmax_start <= 1'b0;
                    if (start) begin
                        state <= LOAD;
                        sample_count <= 8'd0;
                    end
                end
                
                LOAD: begin
                    // Load input samples
                    if (signal_valid) begin
                        input_buffer[sample_count] <= signal_in;
                        sample_count <= sample_count + 8'd1;
                        if (sample_count == 8'd127) begin
                            state <= CONV1;
                            process_idx <= 8'd0;
                        end
                    end
                end
                
                CONV1: begin
                    // Simplified Conv1D: Apply simple transformation
                    // Real implementation would use conv1d_layer module
                    if (process_idx < 8'd128) begin
                        // Simple passthrough with scaling for demonstration
                        conv1_output[process_idx] <= input_buffer[process_idx];
                        process_idx <= process_idx + 8'd1;
                    end else begin
                        state <= POOL1;
                        process_idx <= 8'd0;
                    end
                end
                
                POOL1: begin
                    // MaxPooling with stride 2: 128 -> 64
                    if (process_idx < 8'd64) begin
                        // Take max of two consecutive values
                        if (conv1_output[process_idx * 2] > conv1_output[process_idx * 2 + 1]) begin
                            pool1_output[process_idx] <= conv1_output[process_idx * 2];
                        end else begin
                            pool1_output[process_idx] <= conv1_output[process_idx * 2 + 1];
                        end
                        process_idx <= process_idx + 8'd1;
                    end else begin
                        state <= CONV2;
                        process_idx <= 8'd0;
                    end
                end
                
                CONV2: begin
                    // Simplified Conv1D: Apply simple transformation
                    if (process_idx < 8'd64) begin
                        conv2_output[process_idx] <= pool1_output[process_idx];
                        process_idx <= process_idx + 8'd1;
                    end else begin
                        state <= POOL2;
                        process_idx <= 8'd0;
                    end
                end
                
                POOL2: begin
                    // MaxPooling with stride 2: 64 -> 32
                    if (process_idx < 8'd32) begin
                        if (conv2_output[process_idx * 2] > conv2_output[process_idx * 2 + 1]) begin
                            pool2_output[process_idx] <= conv2_output[process_idx * 2];
                        end else begin
                            pool2_output[process_idx] <= conv2_output[process_idx * 2 + 1];
                        end
                        process_idx <= process_idx + 8'd1;
                    end else begin
                        state <= FLATTEN;
                        process_idx <= 8'd0;
                    end
                end
                
                FLATTEN: begin
                    // Flatten: Copy pool2_output to flatten_output
                    if (process_idx < 8'd32) begin
                        flatten_output[process_idx] <= pool2_output[process_idx];
                        process_idx <= process_idx + 8'd1;
                    end else begin
                        state <= FC1;
                        process_idx <= 8'd0;
                        output_idx <= 8'd0;
                    end
                end
                
                FC1: begin
                    // Fully connected layer 1: 32 -> 32 with ReLU
                    // Simplified: Use averaging for demonstration
                    if (output_idx < 8'd32) begin
                        // Simple computation: sum and scale
                        temp_sum <= {flatten_output[output_idx], 8'b0};
                        fc1_output[output_idx] <= temp_sum;
                        output_idx <= output_idx + 8'd1;
                    end else begin
                        state <= FC2;
                        output_idx <= 8'd0;
                    end
                end
                
                FC2: begin
                    // Fully connected layer 2: 32 -> 4 (output layer)
                    // Simplified: Generate 4 output logits
                    if (output_idx < 8'd4) begin
                        // Simple computation for demonstration
                        // Real implementation would use fc_layer module with trained weights
                        case (output_idx)
                            8'd0: fc2_output[0] <= fc1_output[0] + fc1_output[1];
                            8'd1: fc2_output[1] <= fc1_output[2] + fc1_output[3];
                            8'd2: fc2_output[2] <= fc1_output[4] + fc1_output[5];
                            8'd3: fc2_output[3] <= fc1_output[6] + fc1_output[7];
                        endcase
                        output_idx <= output_idx + 8'd1;
                    end else begin
                        state <= ARGMAX;
                        argmax_start <= 1'b1;
                    end
                end
                
                ARGMAX: begin
                    argmax_start <= 1'b0;
                    if (argmax_done) begin
                        class_out <= argmax_class;
                        state <= DONE;
                    end
                end
                
                DONE: begin
                    done <= 1'b1;
                    state <= IDLE;
                end
                
                default: state <= IDLE;
            endcase
        end
    end

endmodule
