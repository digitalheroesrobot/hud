# Offline Python Desktop Packages

This directory provides reproducible, platform-specific offline Python runtimes for HUD-style desktop applications built with **PySide6**.

## Supported baseline

| Target | Python | Architecture | Package format |
|---|---:|---|---|
| Ubuntu 22.04 LTS | 3.10 | x86_64 | manylinux wheels |
| Windows 10/11 | 3.10 | x86_64 | win_amd64 wheels |

PySide6 is the standard Qt binding because the existing OpenArmX Control Station, Motor Manager, and painting GUI already use it. PyQt6 is intentionally not mixed into this baseline.

## Contents

- requirements-core.txt: minimal desktop UI runtime.
- requirements-visualization.txt: optional 3D visualization add-ons; do not install on low-spec machines unless needed.
- linux/ and windows/: offline installation scripts.
- wheelhouse/: destination for downloaded wheel files. Binary wheels are generated as platform-specific GitHub Actions artifacts rather than committed to Git.

## Build the offline bundles

1. Open the repository's Actions tab.
2. Run **Build offline Python packages** (or push a change under packages/).
3. Download the artifact matching the target operating system.
4. Extract it on the offline computer.

The workflow downloads binary wheels for the selected OS and Python 3.10. Linux and Windows wheels are not interchangeable. The workflow never attempts to build packages from source.

## Install on an offline computer

Linux:

    cd packages
    bash linux/install.sh /path/to/extracted/wheelhouse

Windows PowerShell:

    cd packages
    .\\windows\\install.ps1 -WheelhousePath C:\\path\\to\\extracted\\wheelhouse

Both scripts install into a local virtual environment named .venv-hud and use --no-index; they do not contact PyPI.

## Important integration boundary

These bundles provide the Python/Qt desktop layer, not an entire robot software image. ROS 2 Humble, MoveIt 2, RViz, CAN drivers, RealSense SDK, camera firmware, GPU/CUDA components, and MegaPose model weights have separate OS/hardware/system dependencies. In particular, the existing ROS 2 Humble deployment is Ubuntu 22.04; a Windows Qt runtime does not make ROS 2 robot-control features portable to Windows.

Keep the core environment small for low-performance computers. Install optional visualization packages only on machines that need them. Do not place robot credentials, calibration data, model weights, or runtime recordings in this repository's wheelhouse.

## Licensing

PySide6 is distributed under Qt's applicable LGPL/GPL and commercial licensing terms. Review Qt licensing obligations before redistributing or embedding it in a commercial product. Third-party wheel licenses remain applicable.
