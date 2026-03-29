#!/bin/bash

# Complete workflow script for Radar Anomaly Detection Project
# Runs both Stage 1 (Python) and Stage 2 (Verilog simulation)

echo "========================================"
echo "Radar Anomaly Detection - Complete Flow"
echo "========================================"
echo ""

# Check if Python is available
if ! command -v python &> /dev/null; then
    echo "ERROR: Python not found. Please install Python 3.7+"
    exit 1
fi

echo "Step 1: Installing Python dependencies..."
pip install -r requirements.txt
echo ""

echo "========================================"
echo "STAGE 1: AI MODEL TRAINING"
echo "========================================"
echo ""

echo "Step 2: Generating radar dataset..."
python radar_dataset_gen.py
if [ $? -ne 0 ]; then
    echo "ERROR: Dataset generation failed"
    exit 1
fi
echo ""

echo "Step 3: Training neural network..."
python radar_model_train.py
if [ $? -ne 0 ]; then
    echo "ERROR: Model training failed"
    exit 1
fi
echo ""

echo "Step 4: Quantizing weights..."
python quantize_weights.py
if [ $? -ne 0 ]; then
    echo "ERROR: Weight quantization failed"
    exit 1
fi
echo ""

echo "========================================"
echo "STAGE 2: HARDWARE SIMULATION"
echo "========================================"
echo ""

# Check for Verilog simulator
if command -v iverilog &> /dev/null; then
    echo "Step 5: Running Verilog simulation with Icarus Verilog..."
    iverilog -o radar_sim \
        mac_unit.v \
        conv1d_layer.v \
        fc_layer.v \
        argmax.v \
        radar_anomaly_detector.v \
        tb_radar_anomaly_detector.v
    
    if [ $? -ne 0 ]; then
        echo "ERROR: Verilog compilation failed"
        exit 1
    fi
    
    echo "Running simulation..."
    vvp radar_sim
    
    if [ -f radar_anomaly_detector.vcd ]; then
        echo ""
        echo "Simulation complete! Waveform saved to radar_anomaly_detector.vcd"
        echo "View with: gtkwave radar_anomaly_detector.vcd"
    fi
else
    echo "Icarus Verilog not found. Skipping hardware simulation."
    echo ""
    echo "To run Verilog simulation manually:"
    echo "  - Using Vivado: Open project and run simulation"
    echo "  - Using ModelSim: vlog *.v && vsim -c tb_radar_anomaly_detector -do 'run 5000ns; quit'"
    echo "  - Using Icarus: iverilog -o sim *.v && vvp sim"
fi

echo ""
echo "========================================"
echo "WORKFLOW COMPLETE!"
echo "========================================"
echo ""
echo "Generated files:"
echo "  - data/: Dataset and training results"
echo "  - models/: Trained neural network"
echo "  - weights/: Quantized weights for hardware"
echo ""
echo "Next steps:"
echo "  1. Review training accuracy in data/training_history.png"
echo "  2. Check confusion matrix in data/confusion_matrix.png"
echo "  3. Examine quantized weights in weights/ directory"
echo "  4. Run Verilog simulation if not done automatically"
echo "  5. Synthesize design in Vivado for FPGA deployment"
echo ""
