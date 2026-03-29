"""
Radar Anomaly Detection Model Training
1D CNN for classifying radar signals into 4 classes
Architecture: Conv1D -> MaxPool -> Conv1D -> MaxPool -> Dense -> Dense
"""

import numpy as np
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report, confusion_matrix
import matplotlib.pyplot as plt
import os

# Configuration
CLASSES = ['Normal', 'Drone', 'Aircraft', 'Vehicle']
NUM_CLASSES = len(CLASSES)
EPOCHS = 20
BATCH_SIZE = 32
VALIDATION_SPLIT = 0.2

def load_dataset():
    """Load the generated radar dataset"""
    print("Loading dataset...")
    signals = np.load('data/radar_signals.npy')
    labels = np.load('data/radar_labels.npy')
    
    print(f"Loaded {len(signals)} samples")
    print(f"Signal shape: {signals.shape}")
    print(f"Labels shape: {labels.shape}")
    
    return signals, labels

def build_model(input_shape):
    """Build 1D CNN model for radar signal classification"""
    model = keras.Sequential([
        # Input layer
        layers.Input(shape=input_shape),
        
        # First Conv1D block
        layers.Conv1D(filters=16, kernel_size=5, activation='relu', 
                     padding='same', name='conv1'),
        layers.MaxPooling1D(pool_size=2, name='pool1'),
        
        # Second Conv1D block
        layers.Conv1D(filters=32, kernel_size=3, activation='relu', 
                     padding='same', name='conv2'),
        layers.MaxPooling1D(pool_size=2, name='pool2'),
        
        # Flatten and Dense layers
        layers.Flatten(name='flatten'),
        layers.Dense(32, activation='relu', name='fc1'),
        layers.Dense(NUM_CLASSES, activation='softmax', name='fc2')
    ])
    
    return model

def plot_training_history(history):
    """Plot training and validation accuracy/loss"""
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12, 4))
    
    # Accuracy plot
    ax1.plot(history.history['accuracy'], label='Train Accuracy')
    ax1.plot(history.history['val_accuracy'], label='Val Accuracy')
    ax1.set_title('Model Accuracy')
    ax1.set_xlabel('Epoch')
    ax1.set_ylabel('Accuracy')
    ax1.legend()
    ax1.grid(True, alpha=0.3)
    
    # Loss plot
    ax2.plot(history.history['loss'], label='Train Loss')
    ax2.plot(history.history['val_loss'], label='Val Loss')
    ax2.set_title('Model Loss')
    ax2.set_xlabel('Epoch')
    ax2.set_ylabel('Loss')
    ax2.legend()
    ax2.grid(True, alpha=0.3)
    
    plt.tight_layout()
    plt.savefig('data/training_history.png', dpi=150)
    print("Saved training history to data/training_history.png")
    plt.close()

def plot_confusion_matrix(cm, classes):
    """Plot confusion matrix"""
    fig, ax = plt.subplots(figsize=(8, 6))
    im = ax.imshow(cm, interpolation='nearest', cmap=plt.cm.Blues)
    ax.figure.colorbar(im, ax=ax)
    
    ax.set(xticks=np.arange(cm.shape[1]),
           yticks=np.arange(cm.shape[0]),
           xticklabels=classes, yticklabels=classes,
           title='Confusion Matrix',
           ylabel='True label',
           xlabel='Predicted label')
    
    # Rotate the tick labels
    plt.setp(ax.get_xticklabels(), rotation=45, ha="right", rotation_mode="anchor")
    
    # Add text annotations
    thresh = cm.max() / 2.
    for i in range(cm.shape[0]):
        for j in range(cm.shape[1]):
            ax.text(j, i, format(cm[i, j], 'd'),
                   ha="center", va="center",
                   color="white" if cm[i, j] > thresh else "black")
    
    fig.tight_layout()
    plt.savefig('data/confusion_matrix.png', dpi=150)
    print("Saved confusion matrix to data/confusion_matrix.png")
    plt.close()

def train_model():
    """Main training function"""
    # Load dataset
    signals, labels = load_dataset()
    
    # Reshape for Conv1D: (samples, timesteps, channels)
    signals = signals.reshape(-1, 128, 1)
    
    # Split into train and test sets
    X_train, X_test, y_train, y_test = train_test_split(
        signals, labels, test_size=0.2, random_state=42, stratify=labels
    )
    
    print(f"\nTrain set: {X_train.shape[0]} samples")
    print(f"Test set: {X_test.shape[0]} samples")
    
    # Build model
    print("\nBuilding model...")
    model = build_model(input_shape=(128, 1))
    model.summary()
    
    # Compile model
    model.compile(
        optimizer='adam',
        loss='sparse_categorical_crossentropy',
        metrics=['accuracy']
    )
    
    # Train model
    print(f"\nTraining for {EPOCHS} epochs...")
    history = model.fit(
        X_train, y_train,
        batch_size=BATCH_SIZE,
        epochs=EPOCHS,
        validation_split=VALIDATION_SPLIT,
        verbose=1
    )
    
    # Evaluate on test set
    print("\n" + "="*50)
    print("Evaluating on test set...")
    test_loss, test_accuracy = model.evaluate(X_test, y_test, verbose=0)
    print(f"Test Loss: {test_loss:.4f}")
    print(f"Test Accuracy: {test_accuracy:.4f}")
    
    # Predictions
    y_pred = model.predict(X_test, verbose=0)
    y_pred_classes = np.argmax(y_pred, axis=1)
    
    # Classification report
    print("\n" + "="*50)
    print("Classification Report:")
    print(classification_report(y_test, y_pred_classes, target_names=CLASSES))
    
    # Confusion matrix
    cm = confusion_matrix(y_test, y_pred_classes)
    print("\nConfusion Matrix:")
    print(cm)
    
    # Save model
    os.makedirs('models', exist_ok=True)
    model.save('models/radar_anomaly_model.h5')
    print("\nModel saved to models/radar_anomaly_model.h5")
    
    # Plot training history
    plot_training_history(history)
    
    # Plot confusion matrix
    plot_confusion_matrix(cm, CLASSES)
    
    # Save test sample for hardware verification
    test_sample_idx = 0
    test_sample = X_test[test_sample_idx].flatten()
    test_label = y_test[test_sample_idx]
    test_pred = y_pred_classes[test_sample_idx]
    
    np.save('data/test_sample.npy', test_sample)
    np.savetxt('data/test_sample.txt', test_sample, fmt='%.6f')
    
    print(f"\nTest sample saved:")
    print(f"  True label: {CLASSES[test_label]} (class {test_label})")
    print(f"  Predicted: {CLASSES[test_pred]} (class {test_pred})")
    print(f"  Confidence: {y_pred[test_sample_idx][test_pred]:.4f}")
    
    return model, history

if __name__ == "__main__":
    print("="*50)
    print("Radar Anomaly Detection Model Training")
    print("="*50)
    
    # Train model
    model, history = train_model()
    
    print("\n" + "="*50)
    print("Training complete!")
    print("Next step: Run quantize_weights.py to extract and quantize weights")
