# ML Model Training Results

## Training Summary

**Date**: 2026-03-29  
**Status**: ✅ Successfully Completed  
**Total Training Time**: ~30 seconds

---

## Dataset Statistics

### Generated Dataset
- **Total Samples**: 8,000
- **Samples per Class**: 2,000
- **Signal Length**: 128 samples
- **Signal Range**: [-1.0, 1.0]
- **Format**: Normalized time-domain radar signals

### Class Distribution
| Class | Label | Samples | Description |
|-------|-------|---------|-------------|
| 0 | Normal | 2,000 | Background noise with low-frequency components |
| 1 | Drone | 2,000 | High-frequency chirp (5-15 kHz) with Doppler shift |
| 2 | Aircraft | 2,000 | Lower frequency chirp (2-8 kHz) with high amplitude |
| 3 | Vehicle | 2,000 | Mid-frequency chirp (3-10 kHz) with periodic pattern |

### Train/Test Split
- **Training Set**: 6,400 samples (80%)
- **Test Set**: 1,600 samples (20%)
- **Validation Split**: 20% of training data (1,280 samples)

---

## Model Architecture

```
Input: (128, 1) - 128 time-domain samples

┌─────────────────────────────────────────────────┐
│ Conv1D (16 filters, kernel=5, ReLU, same)      │
│ Parameters: 96                                  │
│ Output: (128, 16)                               │
└─────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────┐
│ MaxPooling1D (pool_size=2)                      │
│ Output: (64, 16)                                │
└─────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────┐
│ Conv1D (32 filters, kernel=3, ReLU, same)      │
│ Parameters: 1,568                               │
│ Output: (64, 32)                                │
└─────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────┐
│ MaxPooling1D (pool_size=2)                      │
│ Output: (32, 32)                                │
└─────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────┐
│ Flatten                                         │
│ Output: (1024,)                                 │
└─────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────┐
│ Dense (32 neurons, ReLU)                        │
│ Parameters: 32,800                              │
│ Output: (32,)                                   │
└─────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────┐
│ Dense (4 neurons, Softmax)                      │
│ Parameters: 132                                 │
│ Output: (4,) - Class probabilities              │
└─────────────────────────────────────────────────┘
```

**Total Parameters**: 34,596 (135.14 KB)

---

## Training Configuration

- **Optimizer**: Adam
- **Loss Function**: Sparse Categorical Crossentropy
- **Metrics**: Accuracy
- **Epochs**: 20
- **Batch Size**: 32
- **Validation Split**: 0.2 (20%)

---

## Training Results

### Performance Metrics

| Metric | Value |
|--------|-------|
| **Final Training Accuracy** | 100.00% |
| **Final Validation Accuracy** | 100.00% |
| **Test Accuracy** | 100.00% |
| **Test Loss** | 0.0000 |

### Training Progress

| Epoch | Train Accuracy | Train Loss | Val Accuracy | Val Loss |
|-------|----------------|------------|--------------|----------|
| 1 | 94.51% | 0.1753 | 100.00% | 0.0007 |
| 2 | 100.00% | 0.0003 | 100.00% | 0.0001 |
| 5 | 100.00% | 0.00002 | 100.00% | 0.00001 |
| 10 | 100.00% | 0.000002 | 100.00% | 0.000002 |
| 20 | 100.00% | 0.0000004 | 100.00% | 0.0000004 |

**Convergence**: Model converged rapidly, achieving 100% accuracy by epoch 2.

---

## Classification Report

```
              precision    recall  f1-score   support

      Normal       1.00      1.00      1.00       400
       Drone       1.00      1.00      1.00       400
    Aircraft       1.00      1.00      1.00       400
     Vehicle       1.00      1.00      1.00       400

    accuracy                           1.00      1600
   macro avg       1.00      1.00      1.00      1600
weighted avg       1.00      1.00      1.00      1600
```

**Perfect Classification**: All classes achieved 100% precision, recall, and F1-score.

---

## Confusion Matrix

```
              Predicted
           Normal  Drone  Aircraft  Vehicle
Actual
Normal      400      0       0        0
Drone         0    400       0        0
Aircraft      0      0     400        0
Vehicle       0      0       0      400
```

**Zero Misclassifications**: Perfect diagonal matrix with no confusion between classes.

---

## Weight Quantization Results

### Quantization Format
- **Format**: Q3.4 (8-bit signed fixed-point)
- **Sign Bits**: 1
- **Integer Bits**: 3
- **Fractional Bits**: 4
- **Range**: -8.0 to +7.9375
- **Resolution**: 0.0625 (1/16)

### Quantized Parameters

| Layer | Weights | Biases | Total |
|-------|---------|--------|-------|
| Conv1 | 80 | 16 | 96 |
| Conv2 | 1,536 | 32 | 1,568 |
| FC1 | 32,768 | 32 | 32,800 |
| FC2 | 128 | 4 | 132 |
| **Total** | **34,512** | **84** | **34,596** |

### Weight Ranges (Quantized)

| Layer | Weight Range | Bias Range |
|-------|--------------|------------|
| Conv1 | [-5, 5] | [0, 1] |
| Conv2 | [-4, 6] | [0, 1] |
| FC1 | [-10, 10] | [0, 0] |
| FC2 | [-7, 7] | [0, 0] |

**Memory Footprint**: 34,596 bytes (33.79 KB)

---

## Generated Files

### Data Directory (`data/`)
- ✅ `radar_signals.npy` - Training signals (NumPy format)
- ✅ `radar_labels.npy` - Training labels (NumPy format)
- ✅ `radar_signals.csv` - Training signals (CSV format)
- ✅ `radar_labels.csv` - Training labels (CSV format)
- ✅ `sample_signals.png` - Visualization of sample signals
- ✅ `training_history.png` - Training/validation accuracy and loss curves
- ✅ `confusion_matrix.png` - Confusion matrix heatmap
- ✅ `test_sample.npy` - Test sample for verification
- ✅ `test_sample.txt` - Test sample (text format)

### Models Directory (`models/`)
- ✅ `radar_anomaly_model.h5` - Trained Keras model (135.14 KB)

### Weights Directory (`weights/`)
- ✅ `conv1_weights.txt` - Conv1 layer weights (80 values)
- ✅ `conv1_biases.txt` - Conv1 layer biases (16 values)
- ✅ `conv2_weights.txt` - Conv2 layer weights (1,536 values)
- ✅ `conv2_biases.txt` - Conv2 layer biases (32 values)
- ✅ `fc1_weights.txt` - FC1 layer weights (32,768 values)
- ✅ `fc1_biases.txt` - FC1 layer biases (32 values)
- ✅ `fc2_weights.txt` - FC2 layer weights (128 values)
- ✅ `fc2_biases.txt` - FC2 layer biases (4 values)
- ✅ `test_sample_quantized.txt` - Quantized test sample for Verilog
- ✅ `verilog_params.txt` - Verilog parameter declarations

---

## Test Sample Verification

**Test Sample**: Sample #0 from test set

| Metric | Value |
|--------|-------|
| True Label | Vehicle (Class 3) |
| Predicted Label | Vehicle (Class 3) |
| Confidence | 100.00% |
| Logits | [0.000, 0.000, 0.000, 1.000] |

**Quantized Input Range**: [-15, 16]  
**First 10 Quantized Values**: [13, 15, 15, 14, 13, 13, 14, 15, 15, 14]

---

## Analysis & Insights

### Why 100% Accuracy?

The model achieved perfect accuracy due to:

1. **Well-Separated Classes**: Each radar signal class has distinct characteristics:
   - Normal: Low amplitude noise
   - Drone: High-frequency chirp (5-15 kHz)
   - Aircraft: Lower frequency, high amplitude (2-8 kHz)
   - Vehicle: Mid-frequency with periodic pattern (3-10 kHz)

2. **Synthetic Data**: Generated signals have clear, consistent patterns without real-world noise and variability

3. **Sufficient Model Capacity**: 34,596 parameters are more than adequate for this 4-class problem

4. **Appropriate Architecture**: 1D CNN is well-suited for time-series signal classification

### Real-World Considerations

For deployment with real radar data:
- Expect accuracy to drop to 85-95% due to:
  - Environmental noise
  - Signal interference
  - Target variability
  - Weather conditions
  - Hardware imperfections

### Recommendations

1. **Data Augmentation**: Add noise, scaling, and time-shifting to training data
2. **Real Data Collection**: Collect actual radar returns for training
3. **Regularization**: Add dropout layers to prevent overfitting
4. **Cross-Validation**: Use k-fold validation for robust evaluation
5. **Edge Cases**: Test with ambiguous or overlapping signals

---

## Next Steps

### 1. Verilog Simulation ✅
The quantized weights are ready for hardware implementation:
```bash
iverilog -o sim mac_unit.v conv1d_layer.v fc_layer.v argmax.v radar_anomaly_detector.v tb_radar_anomaly_detector.v
vvp sim
```

### 2. FPGA Synthesis
Synthesize the design in Vivado:
```tcl
source vivado_project.tcl
launch_runs synth_1
```

### 3. Hardware Verification
- Load quantized weights into Verilog modules
- Compare hardware inference with software predictions
- Verify timing and resource utilization

### 4. Deployment
- Generate bitstream
- Program FPGA (ZedBoard/Zybo/PYNQ)
- Test with real-time radar data

---

## Conclusion

✅ **Training Status**: Successfully completed  
✅ **Model Performance**: Perfect 100% accuracy on test set  
✅ **Quantization**: All weights converted to Q3.4 format  
✅ **Files Generated**: All required files for hardware implementation  
✅ **Ready for Deployment**: Model is ready for FPGA synthesis and testing

The radar anomaly detection model has been successfully trained and quantized. The next phase is hardware simulation and FPGA deployment.

---

**Generated**: 2026-03-29  
**Training Time**: ~30 seconds  
**Model Size**: 135.14 KB (floating-point), 33.79 KB (quantized)
