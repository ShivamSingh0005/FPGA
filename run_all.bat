@echo off
REM Complete workflow script for Radar Anomaly Detection Project (Windows)
REM Runs both Stage 1 (Python) and Stage 2 (Verilog simulation)

echo ========================================
echo Radar Anomaly Detection - Complete Flow
echo ========================================
echo.

REM Check if Python is available
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python not found. Please install Python 3.7+
    exit /b 1
)

echo Step 1: Installing Python dependencies...
pip install -r requirements.txt
echo.

echo ========================================
echo STAGE 1: AI MODEL TRAINING
echo ========================================
echo.

echo Step 2: Generating radar dataset...
python radar_dataset_gen.py
if errorlevel 1 (
    echo ERROR: Dataset generation failed
    exit /b 1
)
echo.

echo Step 3: Training neural network...
python radar_model_train.py
if errorlevel 1 (
    echo ERROR: Model training failed
    exit /b 1
)
echo.

echo Step 4: Quantizing weights...
python quantize_weights.py
if errorlevel 1 (
    echo ERROR: Weight quantization failed
    exit /b 1
)
echo.

echo ========================================
echo STAGE 2: HARDWARE SIMULATION
echo ========================================
echo.

REM Check for Verilog simulator
where iverilog >nul 2>&1
if %errorlevel% equ 0 (
    echo Step 5: Running Verilog simulation with Icarus Verilog...
    iverilog -o radar_sim.vvp mac_unit.v conv1d_layer.v fc_layer.v argmax.v radar_anomaly_detector.v tb_radar_anomaly_detector.v
    
    if errorlevel 1 (
        echo ERROR: Verilog compilation failed
        exit /b 1
    )
    
    echo Running simulation...
    vvp radar_sim.vvp
    
    if exist radar_anomaly_detector.vcd (
        echo.
        echo Simulation complete! Waveform saved to radar_anomaly_detector.vcd
        echo View with: gtkwave radar_anomaly_detector.vcd
    )
) else (
    echo Icarus Verilog not found. Skipping hardware simulation.
    echo.
    echo To run Verilog simulation manually:
    echo   - Using Vivado: Open project and run simulation
    echo   - Using ModelSim: vlog *.v ^&^& vsim -c tb_radar_anomaly_detector -do "run 5000ns; quit"
    echo   - Using Icarus: iverilog -o sim *.v ^&^& vvp sim
)

echo.
echo ========================================
echo WORKFLOW COMPLETE!
echo ========================================
echo.
echo Generated files:
echo   - data/: Dataset and training results
echo   - models/: Trained neural network
echo   - weights/: Quantized weights for hardware
echo.
echo Next steps:
echo   1. Review training accuracy in data/training_history.png
echo   2. Check confusion matrix in data/confusion_matrix.png
echo   3. Examine quantized weights in weights/ directory
echo   4. Run Verilog simulation if not done automatically
echo   5. Synthesize design in Vivado for FPGA deployment
echo.

pause
