@echo off
REM Git Setup Script for Windows
REM This script initializes the repository and prepares it for GitHub

echo ========================================
echo Git Repository Setup
echo ========================================
echo.

REM Check if git is installed
git --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Git is not installed!
    echo Please install Git from: https://git-scm.com/download/win
    pause
    exit /b 1
)

echo Step 1: Initializing Git repository...
git init
if errorlevel 1 (
    echo ERROR: Failed to initialize repository
    pause
    exit /b 1
)
echo   Done!
echo.

echo Step 2: Adding files to staging...
git add .
if errorlevel 1 (
    echo ERROR: Failed to add files
    pause
    exit /b 1
)
echo   Done!
echo.

echo Step 3: Creating initial commit...
git commit -m "Initial commit: Radar Anomaly Detection on FPGA - Complete implementation with RTL simulation"
if errorlevel 1 (
    echo ERROR: Failed to create commit
    pause
    exit /b 1
)
echo   Done!
echo.

echo ========================================
echo Repository initialized successfully!
echo ========================================
echo.
echo Next steps:
echo.
echo 1. Create a new repository on GitHub:
echo    https://github.com/new
echo.
echo 2. Repository name: radar-anomaly-detection-fpga
echo    Description: Real-time radar signal anomaly detection using neural networks on AMD/Xilinx FPGAs
echo    Public or Private: Your choice
echo.
echo 3. After creating the repository, run these commands:
echo.
echo    git remote add origin https://github.com/YOUR_USERNAME/radar-anomaly-detection-fpga.git
echo    git branch -M main
echo    git push -u origin main
echo.
echo Replace YOUR_USERNAME with your actual GitHub username
echo.
echo ========================================

pause
