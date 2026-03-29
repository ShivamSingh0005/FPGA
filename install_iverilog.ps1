# PowerShell script to download and install Icarus Verilog on Windows

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Icarus Verilog Installation Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Download URL (latest stable version)
$downloadUrl = "https://bleyer.org/icarus/iverilog-v12-20220611-x64_setup.exe"
$installerPath = "$env:TEMP\iverilog_setup.exe"

Write-Host "Step 1: Downloading Icarus Verilog..." -ForegroundColor Yellow
Write-Host "URL: $downloadUrl" -ForegroundColor Gray

try {
    # Download the installer
    Invoke-WebRequest -Uri $downloadUrl -OutFile $installerPath -UseBasicParsing
    Write-Host "✓ Download complete!" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "✗ Download failed: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please download manually from:" -ForegroundColor Yellow
    Write-Host "http://bleyer.org/icarus/" -ForegroundColor Cyan
    exit 1
}

Write-Host "Step 2: Installing Icarus Verilog..." -ForegroundColor Yellow
Write-Host "Please follow the installation wizard." -ForegroundColor Gray
Write-Host "Recommended: Install to C:\iverilog" -ForegroundColor Gray
Write-Host ""

try {
    # Run the installer
    Start-Process -FilePath $installerPath -Wait
    Write-Host "✓ Installation complete!" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "✗ Installation failed: $_" -ForegroundColor Red
    exit 1
}

Write-Host "Step 3: Verifying installation..." -ForegroundColor Yellow

# Common installation paths
$possiblePaths = @(
    "C:\iverilog\bin",
    "C:\Program Files\iverilog\bin",
    "C:\Program Files (x86)\iverilog\bin"
)

$iverilogPath = $null
foreach ($path in $possiblePaths) {
    if (Test-Path "$path\iverilog.exe") {
        $iverilogPath = $path
        break
    }
}

if ($iverilogPath) {
    Write-Host "✓ Icarus Verilog found at: $iverilogPath" -ForegroundColor Green
    
    # Add to PATH if not already there
    $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($currentPath -notlike "*$iverilogPath*") {
        Write-Host ""
        Write-Host "Step 4: Adding to PATH..." -ForegroundColor Yellow
        [Environment]::SetEnvironmentVariable("Path", "$currentPath;$iverilogPath", "User")
        $env:Path += ";$iverilogPath"
        Write-Host "✓ Added to PATH!" -ForegroundColor Green
    } else {
        Write-Host "✓ Already in PATH" -ForegroundColor Green
    }
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Installation Complete!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "To verify, run: iverilog -v" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Note: You may need to restart PowerShell for PATH changes to take effect." -ForegroundColor Yellow
    
} else {
    Write-Host "✗ Icarus Verilog not found in common locations" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please add the installation directory to your PATH manually:" -ForegroundColor Yellow
    Write-Host "1. Find where iverilog.exe is installed" -ForegroundColor Gray
    Write-Host "2. Add that directory to your PATH environment variable" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Press any key to continue..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
