# Real-Time Radar Signal Anomaly Detection on FPGA

## Project Overview

This project implements an end-to-end hardware-accelerated neural network for real-time radar signal classification on AMD/Xilinx FPGAs. The system classifies radar returns into 4 categories:
- **Class 0**: Normal Background
- **Class 1**: Drone
- **Class 2**: Aircraft  
- **Class 3**: Ground Vehicle

### Target Platforms
- ZedBoard
- Zybo
- PYNQ (AMD/Xilinx)

---

## Architecture

### Stage 1: AI Model (Python)
1. **Dataset Generation**: Simulates radar signals with chirp + Doppler modeling
2. **Model Training**: 1D CNN with TensorFlow/Keras
3. **Quantization**: 8-bit fixed-point (Q3.4 format)

### Stage 2: Hardware Accelerator (Verilog RTL)
1. **MAC Unit**: Multiply-accumulate for convolution operations
2. **Conv1D Layers**: Two convolutional layers with ReLU
3. **Pooling**: MaxPooling for dimensionality reduction
4. **FC Layers**: Fully connected layers for classification
5. **ArgMax**: Final decision logic

---

## Project Structure

```
.
├── README.md                          # This file
├── requirements.txt                   # Python dependencies
├── run_all.sh                         # Complete workflow script
│
├── Python Files (Stage 1)
│   ├── radar_dataset_gen.py          # Dataset generation
│   ├── radar_model_train.py          # Model training
│   └── quantize_weights.py           # Weight quantization
│
├── Verilog Files (Stage 2)
│   ├── mac_unit.v                    # MAC unit
│   ├── conv1d_layer.v                # Conv1D layer
│   ├── fc_layer.v                    # Fully connected layer
│   ├── argmax.v                      # ArgMax module
│   ├── radar_anomaly_detector.v      # Top-level module
│   └── tb_radar_anomaly_detector.v   # Testbench
│
└── Generated Directories
    ├── data/                          # Dataset and training outputs
    ├── models/                        # Trained model
    └── weights/                       # Quantized weights for Verilog
```

---

## Quick Start

### Prerequisites

**Python Environment:**
```bash
pip install numpy scipy tensorflow scikit-learn matplotlib
```

**Verilog Simulation:**
- Xilinx Vivado (recommended)
- ModelSim / QuestaSim
- Icarus Verilog (open-source alternative)

### Step-by-Step Execution

#### Stage 1: Train the AI Model

1. **Generate Dataset**
```bash
python radar_dataset_gen.py
```
Output: `data/radar_signals.npy`, `data/radar_labels.npy`

2. **Train Model**
```bash
python radar_model_train.py
```
Output: `models/radar_anomaly_model.h5`, training plots

3. **Quantize Weights**
```bash
python quantize_weights.py
```
Output: `weights/*.txt` files with 8-bit quantized weights

#### Stage 2: Simulate Hardware

**Using Vivado Simulator:**
```tcl
# In Vivado TCL console
cd /path/to/project
add_files {mac_unit.v conv1d_layer.v fc_layer.v argmax.v radar_anomaly_detector.v}
add_files -fileset sim_1 tb_radar_anomaly_detector.v
launch_simulation
run 5000ns
```

**Using Icarus Verilog:**
```bash
iverilog -o radar_sim \
    mac_unit.v \
    conv1d_layer.v \
    fc_layer.v \
    argmax.v \
    radar_anomaly_detector.v \
    tb_radar_anomaly_detector.v

vvp radar_sim
gtkwave radar_anomaly_detector.vcd
```

**Using ModelSim:**
```bash
vlib work
vlog mac_unit.v conv1d_layer.v fc_layer.v argmax.v radar_anomaly_detector.v tb_radar_anomaly_detector.v
vsim -c tb_radar_anomaly_detector -do "run 5000ns; quit"
```

---

## Model Architecture

### Neural Network Layers

```
Input: (128, 1) - 128 time-domain samples

Conv1D(16 filters, kernel=5, ReLU)
MaxPooling1D(pool_size=2)
  ↓ (64, 16)

Conv1D(32 filters, kernel=3, ReLU)
MaxPooling1D(pool_size=2)
  ↓ (32, 32)

Flatten
  ↓ (1024,)

Dense(32, ReLU)
  ↓ (32,)

Dense(4, Softmax)
  ↓ (4,) - Class probabilities
```

### Quantization Format

- **Format**: Q3.4 (8-bit signed fixed-point)
- **Sign bits**: 1
- **Integer bits**: 3
- **Fractional bits**: 4
- **Range**: -8.0 to +7.9375
- **Resolution**: 0.0625 (1/16)

---

## Hardware Implementation Details

### Module Hierarchy

```
radar_anomaly_detector (Top)
├── argmax
└── (Internal processing stages)
    ├── Conv1D layers
    ├── MaxPooling
    ├── Fully Connected layers
    └── MAC units
```

### FSM States (Top Module)

1. **IDLE**: Wait for start signal
2. **LOAD**: Load 128 input samples
3. **CONV1**: First convolution layer
4. **POOL1**: First max pooling
5. **CONV2**: Second convolution layer
6. **POOL2**: Second max pooling
7. **FLATTEN**: Flatten feature maps
8. **FC1**: First fully connected layer
9. **FC2**: Output layer
10. **ARGMAX**: Find maximum class
11. **DONE**: Output result

### Timing

- **Clock**: 100 MHz (10ns period)
- **Latency**: ~2000-3000 clock cycles (estimated)
- **Throughput**: ~30-50 µs per inference

---

## Customization Guide

### Modifying the Dataset

Edit `radar_dataset_gen.py`:
- Change `NUM_SAMPLES_PER_CLASS` for more/less data
- Modify signal generation functions for different radar characteristics
- Adjust noise levels and Doppler shifts

### Changing Model Architecture

Edit `radar_model_train.py`:
- Modify layer sizes in `build_model()`
- Adjust `EPOCHS` and `BATCH_SIZE`
- Change optimizer or loss function

### Hardware Optimization

1. **Parallelization**: Instantiate multiple MAC units for parallel computation
2. **Pipelining**: Add pipeline stages in conv/fc layers
3. **Memory**: Use BRAM for weight storage instead of registers
4. **Precision**: Experiment with different Q formats (Q2.5, Q4.3, etc.)

---

## Performance Metrics

### Software Model (Expected)
- **Accuracy**: 85-95% (depends on dataset quality)
- **Inference Time**: ~1-5 ms (CPU)

### Hardware Implementation (Estimated)
- **Latency**: 30-50 µs @ 100MHz
- **Throughput**: 20,000-33,000 inferences/sec
- **Power**: <1W (FPGA fabric only)
- **Resources**: 
  - LUTs: ~5,000-10,000
  - FFs: ~3,000-6,000
  - DSP48: 4-16 (depending on parallelization)
  - BRAM: 10-20 blocks

---

## Troubleshooting

### Python Issues

**Import Error: No module named 'tensorflow'**
```bash
pip install tensorflow
```

**Dataset generation fails**
- Check NumPy and SciPy versions
- Ensure sufficient disk space in `data/` directory

### Verilog Simulation Issues

**Simulation hangs**
- Check FSM state transitions
- Verify `done` signal is asserted
- Increase timeout in testbench

**Incorrect classification**
- Verify quantized weights are loaded correctly
- Check Q format scaling in MAC operations
- Compare with Python quantized inference

**Synthesis warnings**
- Ensure all registers are initialized
- Check for combinational loops
- Verify all case statements have defaults

---

## Future Enhancements

1. **AXI Interface**: Add AXI-Stream for integration with Zynq PS
2. **DMA Support**: Enable high-throughput data transfer
3. **Multi-Channel**: Process multiple radar channels in parallel
4. **Dynamic Weights**: Load weights from DDR memory
5. **Precision Tuning**: Experiment with mixed-precision quantization
6. **Power Optimization**: Clock gating and dynamic voltage scaling

---

## References

- AMD/Xilinx FPGA Documentation: https://www.xilinx.com/
- TensorFlow Quantization: https://www.tensorflow.org/model_optimization
- Fixed-Point Arithmetic: https://en.wikipedia.org/wiki/Fixed-point_arithmetic
- Radar Signal Processing: Standard radar textbooks

---

## License

This project is provided for educational and research purposes.

---

## Authors

FPGA Hackathon Project - Radar Anomaly Detection Team

---

## Acknowledgments

- AMD/Xilinx for FPGA tools and documentation
- TensorFlow team for ML framework
- Open-source Verilog community
