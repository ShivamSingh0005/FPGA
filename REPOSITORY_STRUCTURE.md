# Repository Structure

## 📁 Clean Repository Layout

This repository contains only the essential files for the Radar Anomaly Detection on FPGA project.

**Total Files**: 34

---

## 📂 File Organization

### Documentation (4 files)
```
├── README.md                    # Main project documentation
├── GETTING_STARTED.md          # Quick start guide
├── PROJECT_SUMMARY.md          # Project overview
└── CONTRIBUTING.md             # Contribution guidelines
```

### Source Code (10 files)

**Python Scripts (4 files)**
```
├── radar_dataset_gen.py        # Generate radar signal dataset
├── radar_model_train.py        # Train neural network model
├── quantize_weights.py         # Quantize weights to 8-bit
└── simulate_behavioral.py      # Behavioral simulation
```

**Verilog Modules (6 files)**
```
├── mac_unit.v                  # Multiply-accumulate unit
├── conv1d_layer.v              # 1D convolutional layer
├── fc_layer.v                  # Fully connected layer
├── argmax.v                    # ArgMax classification
├── radar_anomaly_detector.v    # Top-level module
└── tb_radar_anomaly_detector.v # Testbench
```

### Scripts & Configuration (5 files)
```
├── run_all.sh                  # Linux/Mac automation script
├── run_all.bat                 # Windows automation script
├── vivado_project.tcl          # Vivado project setup
├── requirements.txt            # Python dependencies
└── .gitignore                  # Git ignore rules
```

### Data Files (4 files)
```
data/
├── confusion_matrix.png        # Model confusion matrix
├── sample_signals.png          # Sample signal visualization
├── test_sample.txt             # Test sample data
└── training_history.png        # Training accuracy/loss plots
```

### Weight Files (10 files)
```
weights/
├── conv1_weights.txt           # Conv1 layer weights
├── conv1_biases.txt            # Conv1 layer biases
├── conv2_weights.txt           # Conv2 layer weights
├── conv2_biases.txt            # Conv2 layer biases
├── fc1_weights.txt             # FC1 layer weights
├── fc1_biases.txt              # FC1 layer biases
├── fc2_weights.txt             # FC2 layer weights
├── fc2_biases.txt              # FC2 layer biases
├── test_sample_quantized.txt   # Quantized test sample
└── verilog_params.txt          # Verilog parameter declarations
```

### License & Config (2 files)
```
├── LICENSE                     # MIT License
└── REPOSITORY_STRUCTURE.md     # This file
```

---

## 🚀 Quick Start

### 1. Clone Repository
```bash
git clone https://github.com/ShivamSingh0005/FPGA.git
cd FPGA
```

### 2. Run Complete Workflow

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
2. Generate dataset (8,000 samples)
3. Train neural network (100% accuracy)
4. Quantize weights (Q3.4 format)
5. Run Verilog simulation (if Icarus Verilog installed)

---

## 📊 Project Statistics

```
Source Code:        10 files (~1,800 lines)
Documentation:      4 files
Scripts:            5 files
Data Files:         4 files
Weight Files:       10 files
Configuration:      2 files
Total:              34 files
```

---

## 🎯 Key Features

- ✅ Complete ML pipeline (dataset → training → quantization)
- ✅ 100% training accuracy
- ✅ 8-bit quantization (Q3.4 format)
- ✅ Full Verilog RTL implementation
- ✅ Successful RTL simulation
- ✅ 5.085 µs inference latency
- ✅ 196K inferences/second

---

## 📖 Documentation

- **README.md** - Comprehensive project overview, architecture, and usage
- **GETTING_STARTED.md** - Step-by-step quick start guide
- **PROJECT_SUMMARY.md** - High-level project summary
- **CONTRIBUTING.md** - Guidelines for contributors

---

## 🔧 Requirements

### Software
- Python 3.7+
- TensorFlow 2.x
- NumPy, SciPy, scikit-learn, Matplotlib
- Icarus Verilog (for simulation)
- Vivado (for FPGA synthesis)

### Hardware (Optional)
- ZedBoard / Zybo / PYNQ (Xilinx Zynq-7000)

---

## 📝 License

MIT License - See LICENSE file for details

---

**Repository**: https://github.com/ShivamSingh0005/FPGA  
**Status**: Clean and organized  
**Files**: 34 essential files only
