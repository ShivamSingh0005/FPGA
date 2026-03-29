# Getting Started Guide

## Quick Start (5 minutes)

### Option 1: Automated (Recommended)

**Windows:**
```cmd
run_all.bat
```

**Linux/Mac:**
```bash
chmod +x run_all.sh
./run_all.sh
```

This will:
1. Install Python dependencies
2. Generate radar dataset (2000 samples × 4 classes)
3. Train the neural network (20 epochs)
4. Quantize weights to 8-bit fixed-point
5. Run Verilog simulation (if Icarus Verilog is installed)

### Option 2: Step-by-Step

#### Stage 1: Python (AI Model)

1. **Install dependencies:**
```bash
pip install -r requirements.txt
```

2. **Generate dataset:**
```bash
python radar_dataset_gen.py
```
Expected output: `data/radar_signals.npy`, `data/radar_labels.npy`

3. **Train model:**
```bash
python radar_model_train.py
```
Expected output: `models/radar_anomaly_model.h5`, accuracy ~85-95%

4. **Quantize weights:**
```bash
python quantize_weights.py
```
Expected output: `weights/*.txt` files with 8-bit quantized parameters

#### Stage 2: Verilog (Hardware)

**Using Vivado (Recommended for Xilinx FPGAs):**

1. Open Vivado
2. In TCL console:
```tcl
source vivado_project.tcl
```
3. Simulation will run automatically
4. View waveforms in simulation window

**Using Icarus Verilog (Open Source):**

```bash
# Compile
iverilog -o radar_sim \
    mac_unit.v \
    conv1d_layer.v \
    fc_layer.v \
    argmax.v \
    radar_anomaly_detector.v \
    tb_radar_anomaly_detector.v

# Run
vvp radar_sim

# View waveforms
gtkwave radar_anomaly_detector.vcd
```

**Using ModelSim:**

```bash
vlib work
vlog mac_unit.v conv1d_layer.v fc_layer.v argmax.v radar_anomaly_detector.v tb_radar_anomaly_detector.v
vsim -c tb_radar_anomaly_detector -do "run 5000ns; quit"
```

---

## Understanding the Output

### Python Stage

After running the Python scripts, you should see:

**Dataset Generation:**
- 8,000 total samples (2,000 per class)
- Signal range: [-1.0, 1.0]
- Visualization: `data/sample_signals.png`

**Model Training:**
- Training accuracy: 85-95%
- Validation accuracy: 80-90%
- Plots: `data/training_history.png`, `data/confusion_matrix.png`

**Weight Quantization:**
- Q3.4 format (8-bit signed)
- Range: -8.0 to +7.9375
- Files in `weights/` directory

### Verilog Stage

**Testbench Output:**
```
========================================
Radar Anomaly Detector Testbench
========================================
Clock Period: 10ns (100MHz)
Input Samples: 128
Classes: 0=Normal, 1=Drone, 2=Aircraft, 3=Vehicle
========================================

[20] Applying reset...
[60] Loading radar signal samples...
[100] Loaded   0/128 samples
[420] Loaded  32/128 samples
[740] Loaded  64/128 samples
[1060] Loaded  96/128 samples
[1290] All 128 samples loaded
[1290] Starting inference...

========================================
INFERENCE COMPLETE
========================================
[3500] Processing finished
Detected Class: 1 (Drone)
========================================
```

---

## Troubleshooting

### Python Issues

**Problem:** `ModuleNotFoundError: No module named 'tensorflow'`

**Solution:**
```bash
pip install tensorflow
# Or for GPU support:
pip install tensorflow-gpu
```

---

**Problem:** Training accuracy is very low (<50%)

**Solution:**
- Check dataset generation - signals should have distinct patterns
- Increase training epochs (change `EPOCHS = 20` to `EPOCHS = 50`)
- Verify dataset is shuffled properly

---

**Problem:** `MemoryError` during training

**Solution:**
- Reduce `NUM_SAMPLES_PER_CLASS` in `radar_dataset_gen.py`
- Reduce `BATCH_SIZE` in `radar_model_train.py`
- Close other applications

---

### Verilog Issues

**Problem:** Simulation hangs / never completes

**Solution:**
- Check FSM state transitions in waveform viewer
- Verify `done` signal is asserted
- Increase timeout in testbench (change `#50000` to `#100000`)

---

**Problem:** Wrong classification output

**Solution:**
- This is expected in the simplified demo version
- The provided Verilog uses placeholder weights
- To get correct results, you need to:
  1. Parse quantized weights from `weights/*.txt`
  2. Load them into Verilog parameters
  3. Implement full MAC operations in conv/fc layers

---

**Problem:** Compilation errors in Vivado

**Solution:**
- Ensure all `.v` files are in the same directory
- Check Vivado version (tested on 2020.1+)
- Verify FPGA part number matches your board

---

## Next Steps

### 1. Verify Results

- Check training accuracy in `data/training_history.png`
- Review confusion matrix in `data/confusion_matrix.png`
- Examine quantized weights in `weights/` directory

### 2. Improve the Model

- Increase dataset size (change `NUM_SAMPLES_PER_CLASS`)
- Add data augmentation (noise, scaling, shifting)
- Experiment with different architectures
- Try different quantization formats (Q2.5, Q4.3)

### 3. Enhance Hardware

- Load actual quantized weights into Verilog modules
- Add parallelization (multiple MAC units)
- Implement pipelining for higher throughput
- Add AXI interface for Zynq integration

### 4. Deploy to FPGA

**Synthesis:**
```tcl
# In Vivado
launch_runs synth_1
wait_on_run synth_1
```

**Implementation:**
```tcl
launch_runs impl_1
wait_on_run impl_1
```

**Generate Bitstream:**
```tcl
launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1
```

**Program FPGA:**
```tcl
open_hw_manager
connect_hw_server
open_hw_target
program_hw_devices [get_hw_devices xc7z020_1]
```

---

## Performance Expectations

### Software (Python)
- Dataset generation: ~10-30 seconds
- Model training: ~2-5 minutes (CPU), ~30-60 seconds (GPU)
- Inference: ~1-5 ms per sample

### Hardware (FPGA)
- Simulation: ~5-10 seconds
- Synthesis: ~5-10 minutes
- Implementation: ~10-20 minutes
- Inference latency: ~30-50 µs @ 100MHz
- Throughput: ~20,000-33,000 inferences/second

---

## Resources

### Documentation
- [AMD/Xilinx Vivado User Guide](https://www.xilinx.com/support/documentation/sw_manuals/xilinx2020_1/ug893-vivado-ide.pdf)
- [TensorFlow Quantization Guide](https://www.tensorflow.org/model_optimization/guide/quantization/training)
- [Verilog HDL Basics](https://www.asic-world.com/verilog/veritut.html)

### Tools
- [Vivado Design Suite](https://www.xilinx.com/support/download.html)
- [Icarus Verilog](http://iverilog.icarus.com/)
- [GTKWave](http://gtkwave.sourceforge.net/)

### Tutorials
- [FPGA Neural Network Tutorial](https://github.com/topics/fpga-neural-network)
- [Fixed-Point Arithmetic](https://en.wikipedia.org/wiki/Fixed-point_arithmetic)

---

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Review the README.md for detailed documentation
3. Examine the code comments in each file
4. Check Vivado/simulator logs for error messages

---

## Tips for Hackathon Success

1. **Start Early**: Run the automated script first to ensure everything works
2. **Focus on Demo**: Get basic functionality working before optimization
3. **Document Well**: Keep notes on what works and what doesn't
4. **Test Incrementally**: Verify each module independently
5. **Have Backup**: Keep working versions before making major changes
6. **Visualize**: Use waveforms and plots to understand behavior
7. **Measure**: Report actual performance numbers (latency, throughput, accuracy)

Good luck with your hackathon! 🚀
