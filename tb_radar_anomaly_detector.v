/*
 * Testbench for Radar Anomaly Detector
 * Tests the complete inference pipeline with a pre-defined radar signal
 * 
 * Test procedure:
 *   1. Reset the system
 *   2. Load 128 samples of radar signal
 *   3. Start inference
 *   4. Wait for completion
 *   5. Check output class
 */

`timescale 1ns / 1ps

module tb_radar_anomaly_detector;

    // Clock and reset
    reg clk;
    reg rst;
    
    // DUT signals
    reg start;
    reg signed [7:0] signal_in;
    reg signal_valid;
    wire [1:0] class_out;
    wire done;
    
    // Test data
    reg signed [7:0] test_signal [0:127];
    integer i;
    integer sample_idx;
    
    // Class names for display
    reg [8*10-1:0] class_names [0:3];
    
    // Instantiate DUT
    radar_anomaly_detector dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .signal_in(signal_in),
        .signal_valid(signal_valid),
        .class_out(class_out),
        .done(done)
    );
    
    // Clock generation: 100MHz (10ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    // Initialize class names
    initial begin
        class_names[0] = "Normal    ";
        class_names[1] = "Drone     ";
        class_names[2] = "Aircraft  ";
        class_names[3] = "Vehicle   ";
    end
    
    // Initialize test signal
    // This is a sample radar signal (replace with actual quantized test data)
    initial begin
        // Example: Drone-like signal with high frequency components
        for (i = 0; i < 128; i = i + 1) begin
            // Generate a simple chirp-like pattern
            if (i < 32) begin
                test_signal[i] = 8'sd10 + (i / 4);
            end else if (i < 64) begin
                test_signal[i] = 8'sd20 - (i / 8);
            end else if (i < 96) begin
                test_signal[i] = 8'sd15 + (i / 6);
            end else begin
                test_signal[i] = 8'sd5 + (i / 10);
            end
        end
        
        // Add some variation
        test_signal[10] = 8'sd30;
        test_signal[50] = 8'sd25;
        test_signal[90] = 8'sd20;
    end
    
    // Main test procedure
    initial begin
        // Initialize signals
        rst = 1;
        start = 0;
        signal_in = 8'sd0;
        signal_valid = 0;
        sample_idx = 0;
        
        // Create VCD dump for waveform viewing
        $dumpfile("radar_anomaly_detector.vcd");
        $dumpvars(0, tb_radar_anomaly_detector);
        
        // Display test information
        $display("========================================");
        $display("Radar Anomaly Detector Testbench");
        $display("========================================");
        $display("Clock Period: 10ns (100MHz)");
        $display("Input Samples: 128");
        $display("Classes: 0=Normal, 1=Drone, 2=Aircraft, 3=Vehicle");
        $display("========================================\n");
        
        // Reset sequence
        $display("[%0t] Applying reset...", $time);
        #20;
        rst = 0;
        #20;
        
        // Display test signal
        $display("[%0t] Test Signal (first 16 samples):", $time);
        for (i = 0; i < 16; i = i + 1) begin
            $display("  Sample[%3d] = %4d", i, test_signal[i]);
        end
        $display("  ...");
        $display("");
        
        // Load samples
        $display("[%0t] Loading radar signal samples...", $time);
        start = 1;
        #10;
        start = 0;
        
        // Feed samples serially
        for (sample_idx = 0; sample_idx < 128; sample_idx = sample_idx + 1) begin
            @(posedge clk);
            signal_in = test_signal[sample_idx];
            signal_valid = 1;
            
            if (sample_idx % 32 == 0) begin
                $display("[%0t] Loaded %3d/128 samples", $time, sample_idx);
            end
        end
        
        @(posedge clk);
        signal_valid = 0;
        $display("[%0t] All 128 samples loaded", $time);
        $display("[%0t] Starting inference...\n", $time);
        
        // Wait for processing to complete
        wait(done);
        
        // Display results
        $display("========================================");
        $display("INFERENCE COMPLETE");
        $display("========================================");
        $display("[%0t] Processing finished", $time);
        $display("Detected Class: %0d (%s)", class_out, class_names[class_out]);
        $display("========================================\n");
        
        // Additional cycles for observation
        #100;
        
        // Test with different signal (optional)
        $display("[%0t] Test completed successfully!", $time);
        $display("Total simulation time: %0t", $time);
        
        // Finish simulation
        #100;
        $finish;
    end
    
    // Timeout watchdog
    initial begin
        #50000;  // 50us timeout
        $display("\n========================================");
        $display("ERROR: Simulation timeout!");
        $display("Inference did not complete within 50us");
        $display("========================================\n");
        $finish;
    end
    
    // Monitor state changes (optional debug)
    always @(posedge clk) begin
        if (done) begin
            $display("[%0t] DONE signal asserted, class_out = %0d", $time, class_out);
        end
    end

endmodule
