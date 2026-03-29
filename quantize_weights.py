"""
Weight Extraction and Quantization
Extracts trained weights and quantizes to 8-bit fixed-point format
Q format: 1 sign bit, 3 integer bits, 4 fractional bits (Q3.4)
Range: -8.0 to +7.9375 with step size 0.0625
"""

import numpy as np
import tensorflow as tf
from tensorflow import keras
import os

# Q format configuration
SIGN_BITS = 1
INT_BITS = 3
FRAC_BITS = 4
TOTAL_BITS = SIGN_BITS + INT_BITS + FRAC_BITS  # 8 bits

# Quantization parameters
Q_SCALE = 2 ** FRAC_BITS  # 16
Q_MIN = -(2 ** (TOTAL_BITS - 1))  # -128
Q_MAX = (2 ** (TOTAL_BITS - 1)) - 1  # 127

def quantize_value(value):
    """Quantize a single floating-point value to Q3.4 format"""
    # Scale to fixed-point
    quantized = np.round(value * Q_SCALE)
    # Clip to valid range
    quantized = np.clip(quantized, Q_MIN, Q_MAX)
    return int(quantized)

def dequantize_value(quantized):
    """Convert quantized value back to floating-point"""
    return quantized / Q_SCALE

def quantize_array(array):
    """Quantize an entire array"""
    quantized = np.round(array * Q_SCALE)
    quantized = np.clip(quantized, Q_MIN, Q_MAX)
    return quantized.astype(np.int8)

def save_weights_to_file(weights, filename, layer_name):
    """Save quantized weights to text file"""
    flat_weights = weights.flatten()
    
    with open(filename, 'w') as f:
        f.write(f"// {layer_name}\n")
        f.write(f"// Shape: {weights.shape}\n")
        f.write(f"// Total values: {len(flat_weights)}\n")
        f.write(f"// Q3.4 format (8-bit signed)\n\n")
        
        for i, val in enumerate(flat_weights):
            # Write as signed decimal
            f.write(f"{val:4d}")
            if (i + 1) % 16 == 0:
                f.write("\n")
            else:
                f.write(" ")
        
        if len(flat_weights) % 16 != 0:
            f.write("\n")
    
    print(f"Saved {layer_name} to {filename}")
    print(f"  Shape: {weights.shape}, Values: {len(flat_weights)}")
    print(f"  Range: [{flat_weights.min()}, {flat_weights.max()}]")

def extract_and_quantize_weights(model):
    """Extract all weights and biases from the model and quantize them"""
    print("Extracting and quantizing weights...")
    print(f"Quantization format: Q{INT_BITS}.{FRAC_BITS}")
    print(f"Range: [{Q_MIN/Q_SCALE:.4f}, {Q_MAX/Q_SCALE:.4f}]")
    print(f"Step size: {1/Q_SCALE:.4f}\n")
    
    os.makedirs('weights', exist_ok=True)
    
    weight_dict = {}
    
    # Extract weights from each layer
    for layer in model.layers:
        if len(layer.get_weights()) > 0:
            print(f"\nProcessing layer: {layer.name}")
            weights = layer.get_weights()
            
            if len(weights) >= 1:
                # Weights (kernels)
                w = weights[0]
                print(f"  Weights shape: {w.shape}")
                print(f"  Weights range: [{w.min():.4f}, {w.max():.4f}]")
                
                # Quantize
                w_quantized = quantize_array(w)
                weight_dict[f'{layer.name}_weights'] = w_quantized
                
                # Save to file
                filename = f'weights/{layer.name}_weights.txt'
                save_weights_to_file(w_quantized, filename, f'{layer.name} weights')
            
            if len(weights) >= 2:
                # Biases
                b = weights[1]
                print(f"  Biases shape: {b.shape}")
                print(f"  Biases range: [{b.min():.4f}, {b.max():.4f}]")
                
                # Quantize
                b_quantized = quantize_array(b)
                weight_dict[f'{layer.name}_biases'] = b_quantized
                
                # Save to file
                filename = f'weights/{layer.name}_biases.txt'
                save_weights_to_file(b_quantized, filename, f'{layer.name} biases')
    
    return weight_dict

def verify_quantization(model, weight_dict):
    """Verify quantized inference on a test sample"""
    print("\n" + "="*50)
    print("Verifying quantized inference...")
    
    # Load test sample
    test_sample = np.load('data/test_sample.npy')
    test_sample_reshaped = test_sample.reshape(1, 128, 1)
    
    # Original model prediction
    original_pred = model.predict(test_sample_reshaped, verbose=0)
    original_class = np.argmax(original_pred)
    
    print(f"\nOriginal model prediction:")
    print(f"  Logits: {original_pred[0]}")
    print(f"  Class: {original_class}")
    print(f"  Confidence: {original_pred[0][original_class]:.4f}")
    
    # Quantize input
    input_quantized = quantize_array(test_sample)
    
    print(f"\nQuantized input:")
    print(f"  Range: [{input_quantized.min()}, {input_quantized.max()}]")
    print(f"  First 10 values: {input_quantized[:10]}")
    
    # Save quantized test sample for Verilog testbench
    with open('weights/test_sample_quantized.txt', 'w') as f:
        f.write("// Quantized test sample for Verilog testbench\n")
        f.write("// 128 values in Q3.4 format (8-bit signed)\n\n")
        for i, val in enumerate(input_quantized):
            f.write(f"{val:4d}")
            if (i + 1) % 16 == 0:
                f.write("\n")
            else:
                f.write(" ")
    
    print("\nSaved quantized test sample to weights/test_sample_quantized.txt")
    
    # Note: Full quantized inference would require implementing the entire
    # network in fixed-point arithmetic, which is complex in Python.
    # The Verilog implementation will perform the actual quantized inference.
    
    print("\nNote: Full quantized inference will be performed in Verilog RTL")

def generate_verilog_params(weight_dict):
    """Generate Verilog parameter declarations for weights"""
    print("\n" + "="*50)
    print("Generating Verilog parameter snippets...")
    
    with open('weights/verilog_params.txt', 'w') as f:
        f.write("// Verilog parameter declarations for quantized weights\n")
        f.write("// Copy these into your Verilog modules\n\n")
        
        for name, weights in weight_dict.items():
            flat = weights.flatten()
            f.write(f"// {name}\n")
            f.write(f"// Shape: {weights.shape}, Total: {len(flat)}\n")
            f.write(f"localparam [{len(flat)-1}:0][7:0] {name.upper()} = {{\n")
            
            for i, val in enumerate(flat):
                if i > 0 and i % 8 == 0:
                    f.write("\n")
                f.write(f"    8'sd{val}")
                if i < len(flat) - 1:
                    f.write(",")
            
            f.write("\n};\n\n")
    
    print("Saved Verilog parameters to weights/verilog_params.txt")

def print_summary(weight_dict):
    """Print summary of all quantized weights"""
    print("\n" + "="*50)
    print("Quantization Summary:")
    print("="*50)
    
    total_params = 0
    for name, weights in weight_dict.items():
        num_params = weights.size
        total_params += num_params
        print(f"{name:30s}: {str(weights.shape):20s} = {num_params:6d} params")
    
    print("="*50)
    print(f"Total parameters: {total_params}")
    print(f"Memory required: {total_params} bytes ({total_params/1024:.2f} KB)")

if __name__ == "__main__":
    print("="*50)
    print("Weight Extraction and Quantization")
    print("="*50)
    
    # Load trained model
    print("\nLoading trained model...")
    model = keras.models.load_model('models/radar_anomaly_model.h5')
    print("Model loaded successfully")
    
    # Extract and quantize weights
    weight_dict = extract_and_quantize_weights(model)
    
    # Verify quantization
    verify_quantization(model, weight_dict)
    
    # Generate Verilog parameters
    generate_verilog_params(weight_dict)
    
    # Print summary
    print_summary(weight_dict)
    
    print("\n" + "="*50)
    print("Quantization complete!")
    print("Weight files saved in weights/ directory")
    print("Next step: Implement Verilog RTL modules using these weights")
