param(
    [string]$WheelhousePath = (Join-Path (Split-Path $PSScriptRoot -Parent) "wheelhouse\windows\core"),
    [string]$VenvPath = (Join-Path (Split-Path $PSScriptRoot -Parent) ".venv-hud")
)

$ErrorActionPreference = "Stop"
$python = Get-Command py -ErrorAction SilentlyContinue
if (-not $python) {
    throw "Python Launcher (py.exe) is required. Install Python 3.10 before running this offline installer."
}

$version = & py -3.10 -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')"
if ($LASTEXITCODE -ne 0 -or $version.Trim() -ne "3.10") {
    throw "Python 3.10 is required."
}

$wheelhouse = (Resolve-Path $WheelhousePath).Path
$wheels = Get-ChildItem -Path $wheelhouse -Filter *.whl
if ($wheels.Count -eq 0) {
    throw "No wheel files found in $wheelhouse"
}

& py -3.10 -m venv $VenvPath
if ($LASTEXITCODE -ne 0) { throw "Could not create virtual environment." }

$pythonExe = Join-Path $VenvPath "Scripts\python.exe"
$requirements = Join-Path (Split-Path $PSScriptRoot -Parent) "requirements-core.txt"
& $pythonExe -m pip install --no-index --find-links $wheelhouse -r $requirements
if ($LASTEXITCODE -ne 0) { throw "Offline package installation failed." }

& $pythonExe -c "from PySide6.QtCore import qVersion; print('PySide6 Qt runtime:', qVersion())"
if ($LASTEXITCODE -ne 0) { throw "PySide6 runtime verification failed." }

Write-Host "Offline HUD Python runtime installed at: $VenvPath"
