# Offline Python Desktop and Native Build Packages

This directory provides reproducible, platform-specific offline Python runtimes and native executable build environments for HUD-style desktop applications built with **PySide6**.

## Supported baseline

| Target | Python | Architecture | Package format |
|---|---:|---|---|
| Ubuntu 22.04 LTS | 3.10 | x86_64 | manylinux wheels and Linux ELF executables |
| Windows 10/11 | 3.10 | x86_64 | win_amd64 wheels and Windows EXE bundles |

PySide6 is the standard Qt binding because the existing OpenArmX Control Station, Motor Manager, and painting GUI already use it. PyQt6 is intentionally not mixed into this baseline.

## Package profiles

- `requirements-core.txt`: minimal PySide6 desktop runtime.
- `requirements-visualization.txt`: optional PyVista/VTK add-ons; keep separate on low-spec machines.
- `requirements-build.txt`: core runtime plus pinned PyInstaller native executable compiler.
- `linux/` and `windows/`: offline runtime installation scripts.
- `build/`: offline build-environment installers, generic PyInstaller build driver, and a sample PySide6 application.
- `wheelhouse/<platform>/core`: platform-specific core wheels.
- `wheelhouse/<platform>/visualization`: optional 3D visualization wheels.
- `wheelhouse/<platform>/build`: platform-specific PyInstaller build-tool wheels.

## Download from GitHub

Open the repository's [Releases](https://github.com/digitalheroesrobot/hud/releases) page and select the latest release named **Offline Python Runtime and Native Build Kits**. Each supported platform has three ZIP files:

1. `hud-python-offline-...`: lightweight runtime dependencies.
2. `hud-python-build-kit-...`: offline compiler environment and all matching wheels.
3. `hud-demo-app-...`: a compiled, ready-to-run PySide6 demonstration application.

Extract the ZIP matching the target OS. Linux and Windows wheels/executables are not interchangeable.

## Install a runtime

Linux:

    cd packages
    bash linux/install.sh

Windows PowerShell:

    cd packages
    .\windows\install.ps1

## Install the native build environment

Linux:

    cd packages
    bash build/install-env.sh

Windows PowerShell:

    cd packages
    .\build\install-env.ps1

The build scripts create a dedicated `.venv-hud-build` virtual environment and install PySide6 and PyInstaller from the local platform wheelhouse with `--no-index`. No PyPI connection is required.

## Compile an application

Linux:

    .venv-hud-build/bin/python build/build.py --entrypoint /path/to/app/main.py --name MyControlStation --clean

Windows PowerShell:

    .\.venv-hud-build\Scripts\python.exe .\build\build.py --entrypoint C:\src\app\main.py --name MyControlStation --clean

The default output is an **onedir** distribution under `dist/<ApplicationName>/`. Copy the entire folder to the target computer. Onedir is recommended for faster startup, simpler diagnostics, and lower extraction overhead on low-performance machines.

Useful options:

- `--onefile`: create one executable; startup may be slower.
- `--console`: keep a console window for diagnostics; GUI mode is the default.
- `--icon PATH`: application icon.
- `--add-data SOURCE=DEST`: include assets or configuration files; repeat as needed.
- `--hidden-import MODULE`: include dynamic imports; repeat as needed.
- `--collect-all PACKAGE`: include package data and binaries; repeat as needed.
- `--exclude-module MODULE`: omit unused dependencies.
- `--app-requirements requirements.txt --wheelhouse PATH`: install application-specific dependencies from a local wheelhouse without internet access.
- `--smoke-test`: launch the generated executable in Qt offscreen mode and verify startup.

Build on the operating system you are targeting. Linux builds produce Linux executables; Windows builds produce Windows EXE distributions. This kit does not cross-compile between operating systems.

## Integration boundary

PyInstaller packages Python and discovered Python/Qt dependencies. It does not package external services, kernel drivers, hardware firmware, or every system library. ROS 2 Humble, MoveIt 2, RViz, CAN drivers, RealSense SDK, GPU/CUDA components, and MegaPose model weights retain separate OS/hardware deployment requirements. In particular, packaging a Windows Qt application does not make the ROS 2 Humble robot-control stack Windows-compatible.

For fully offline builds, every application-specific dependency must have a compatible wheel in the selected local wheelhouse. Always test the final distribution on a clean target machine without the development environment installed.

## Licensing

PySide6 is distributed under Qt's applicable LGPL/GPL and commercial licensing terms. Review Qt licensing obligations before redistribution or embedding it in a commercial product. Third-party wheel licenses remain applicable.
