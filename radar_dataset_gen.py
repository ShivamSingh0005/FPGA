"""
Radar Signal Dataset Generator
Simulates radar return signals with chirp + Doppler shift modeling
Generates 4 classes: Normal Background, Drone, Aircraft, Ground Vehicle
Each sample: 128-point time-domain signal
"""

import numpy as np
import matplotlib.pyplot as plt
from scipy import signal
import os

# Configuration
NUM_SAMPLES_PER_CLASS = 2000
SIGNAL_LENGTH = 128
SAMPLE_RATE = 1e6  # 1 MHz
CLASSES = ['Normal', 'Drone', 'Aircraft', 'Vehicle']
NUM_CLASSES = len(CLASSES)

def generate_chirp_signal(duration, f_start, f_end, amplitude, sample_rate):
    """Generate a linear chirp signal"""
    t = np.linspace(0, duration, int(sample_rate * duration))
    chirp = signal.chirp(t, f_start, duration, f_end, method='linear')
    return amplitude * chirp

def add_doppler_shift(base_signal, doppler_freq, sample_rate):
    """Add Doppler shift to simulate moving targets"""
    t = np.linspace(0, len(base_signal)/sample_rate, len(base_signal))
    doppler = np.exp(1j * 2 * np.pi * doppler_freq * t)
    return base_signal * np.real(doppler)

def generate_normal_background(length, sample_rate):
    """Class 0: Normal background - low amplitude noise"""
    noise = np.random.normal(0, 0.1, length)
    # Add some low-frequency components
    t = np.linspace(0, length/sample_rate, length)
    background = 0.05 * np.sin(2 * np.pi * 1000 * t)
    return background + noise

def generate_drone_signal(length, sample_rate):
    """Class 1: Drone - high frequency chirp with moderate amplitude"""
    duration = length / sample_rate
    # Drones: 5-15 kHz chirp, small RCS
    chirp = generate_chirp_signal(duration, 5000, 15000, 0.4, sample_rate)
    # Add Doppler (slow moving)
    chirp = add_doppler_shift(chirp, 200, sample_rate)
    # Resample to desired length
    chirp_resampled = signal.resample(chirp, length)
    noise = np.random.normal(0, 0.05, length)
    return chirp_resampled + noise

def generate_aircraft_signal(length, sample_rate):
    """Class 2: Aircraft - lower frequency chirp with high amplitude"""
    duration = length / sample_rate
    # Aircraft: 2-8 kHz chirp, large RCS
    chirp = generate_chirp_signal(duration, 2000, 8000, 0.8, sample_rate)
    # Add Doppler (fast moving)
    chirp = add_doppler_shift(chirp, 800, sample_rate)
    # Resample to desired length
    chirp_resampled = signal.resample(chirp, length)
    noise = np.random.normal(0, 0.03, length)
    return chirp_resampled + noise

def generate_vehicle_signal(length, sample_rate):
    """Class 3: Ground Vehicle - mid frequency with distinct pattern"""
    duration = length / sample_rate
    # Vehicles: 3-10 kHz chirp, medium RCS
    chirp = generate_chirp_signal(duration, 3000, 10000, 0.6, sample_rate)
    # Add Doppler (moderate speed)
    chirp = add_doppler_shift(chirp, 400, sample_rate)
    # Add periodic component (engine vibration)
    t = np.linspace(0, duration, length)
    periodic = 0.1 * np.sin(2 * np.pi * 50 * t)
    chirp_resampled = signal.resample(chirp, length)
    noise = np.random.normal(0, 0.04, length)
    return chirp_resampled + periodic + noise

def normalize_signal(sig):
    """Normalize signal to [-1, 1] range"""
    max_val = np.max(np.abs(sig))
    if max_val > 0:
        return sig / max_val
    return sig

def generate_dataset():
    """Generate complete dataset for all classes"""
    print("Generating Radar Signal Dataset...")
    print(f"Samples per class: {NUM_SAMPLES_PER_CLASS}")
    print(f"Signal length: {SIGNAL_LENGTH}")
    print(f"Total samples: {NUM_SAMPLES_PER_CLASS * NUM_CLASSES}")
    
    all_signals = []
    all_labels = []
    
    generators = [
        generate_normal_background,
        generate_drone_signal,
        generate_aircraft_signal,
        generate_vehicle_signal
    ]
    
    for class_idx, (class_name, generator) in enumerate(zip(CLASSES, generators)):
        print(f"\nGenerating {class_name} signals (Class {class_idx})...")
        for i in range(NUM_SAMPLES_PER_CLASS):
            sig = generator(SIGNAL_LENGTH, SAMPLE_RATE)
            sig = normalize_signal(sig)
            all_signals.append(sig)
            all_labels.append(class_idx)
            
            if (i + 1) % 500 == 0:
                print(f"  Generated {i + 1}/{NUM_SAMPLES_PER_CLASS} samples")
    
    # Convert to numpy arrays
    all_signals = np.array(all_signals, dtype=np.float32)
    all_labels = np.array(all_labels, dtype=np.int32)
    
    # Shuffle dataset
    indices = np.random.permutation(len(all_signals))
    all_signals = all_signals[indices]
    all_labels = all_labels[indices]
    
    print("\n" + "="*50)
    print("Dataset Generation Complete!")
    print(f"Signal shape: {all_signals.shape}")
    print(f"Labels shape: {all_labels.shape}")
    print(f"Signal range: [{all_signals.min():.3f}, {all_signals.max():.3f}]")
    
    # Class distribution
    print("\nClass Distribution:")
    for i, class_name in enumerate(CLASSES):
        count = np.sum(all_labels == i)
        print(f"  {class_name}: {count} samples")
    
    return all_signals, all_labels

def save_dataset(signals, labels):
    """Save dataset to files"""
    os.makedirs('data', exist_ok=True)
    
    # Save as numpy files
    np.save('data/radar_signals.npy', signals)
    np.save('data/radar_labels.npy', labels)
    print("\nSaved to data/radar_signals.npy and data/radar_labels.npy")
    
    # Also save as CSV for inspection
    np.savetxt('data/radar_signals.csv', signals, delimiter=',', fmt='%.6f')
    np.savetxt('data/radar_labels.csv', labels, delimiter=',', fmt='%d')
    print("Saved to data/radar_signals.csv and data/radar_labels.csv")

def visualize_samples(signals, labels):
    """Visualize sample signals from each class"""
    fig, axes = plt.subplots(2, 2, figsize=(12, 8))
    axes = axes.flatten()
    
    for class_idx in range(NUM_CLASSES):
        # Find first sample of this class
        idx = np.where(labels == class_idx)[0][0]
        sig = signals[idx]
        
        axes[class_idx].plot(sig)
        axes[class_idx].set_title(f'Class {class_idx}: {CLASSES[class_idx]}')
        axes[class_idx].set_xlabel('Sample Index')
        axes[class_idx].set_ylabel('Amplitude')
        axes[class_idx].grid(True, alpha=0.3)
    
    plt.tight_layout()
    plt.savefig('data/sample_signals.png', dpi=150)
    print("Saved visualization to data/sample_signals.png")
    plt.close()

if __name__ == "__main__":
    # Generate dataset
    signals, labels = generate_dataset()
    
    # Save dataset
    save_dataset(signals, labels)
    
    # Visualize samples
    visualize_samples(signals, labels)
    
    print("\n" + "="*50)
    print("Dataset generation complete!")
    print("Next step: Run radar_model_train.py to train the neural network")
