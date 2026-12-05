param(
    [string]$WheelhousePath = (Join-Path (Split-Path $PSScriptRoot -Parent) "wheelhouse\windows\build"),
    [string]$VenvPath = $(if ($env:HUD_BUILD_VENV_DIR) { $env:HUD_BUILD_VENV_DIR } else { Join-Path (Split-Path $PSScriptRoot -Parent) ".venv-hud-build" })
)

$ErrorActionPreference = "Stop"
$null = Get-Command py -ErrorAction Stop
$version = & py -3.10 -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')"
if ($LASTEXITCODE -ne 0 -or $version.Trim() -ne "3.10") {
    throw "Python 3.10 is required."
}

$wheelhouse = (Resolve-Path $WheelhousePath).Path
$wheels = Get-ChildItem -Path $wheelhouse -Filter *.whl
if ($wheels.Count -eq 0) {
    throw "Build wheelhouse is empty: $wheelhouse"
}

& py -3.10 -m venv $VenvPath
if ($LASTEXITCODE -ne 0) { throw "Could not create the build virtual environment." }

$pythonExe = Join-Path $VenvPath "Scripts\python.exe"
$packagesDir = Split-Path $PSScriptRoot -Parent
& $pythonExe -m pip install --no-index --find-links $wheelhouse -r (Join-Path $packagesDir "requirements-build.txt")
if ($LASTEXITCODE -ne 0) { throw "Offline build-tool installation failed." }

& $pythonExe -m PyInstaller --version
if ($LASTEXITCODE -ne 0) { throw "PyInstaller verification failed." }
Write-Host "Offline native build environment installed at: $VenvPath"
