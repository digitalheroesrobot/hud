# Native Desktop Executable Build Kit

This kit compiles a Python/PySide6 application into a native executable distribution for the operating system on which the build is run.

## Supported build targets

- Ubuntu 22.04 x86_64, Python 3.10
- Windows 10/11 x86_64, Python 3.10

Build on the target operating system. A Linux build produces Linux binaries; a Windows build produces Windows executables. The build kit does not cross-compile between operating systems.

## Download and prepare

Download the matching **HUD Python Build Kit** ZIP from the repository Releases page and extract it. The ZIP contains platform-specific offline wheels for PySide6 and PyInstaller.

Linux:

    cd packages
    bash build/install-env.sh

Windows PowerShell:

    cd packages
    .\build\install-env.ps1

The scripts create a dedicated `.venv-hud-build` environment and install dependencies without contacting PyPI.

## Build a desktop application

Run from the extracted package directory. Example:

Linux:

    .venv-hud-build/bin/python build/build.py --entrypoint /path/to/my_app/main.py --name MyControlStation --clean

Windows PowerShell:

    .\.venv-hud-build\Scripts\python.exe .\build\build.py --entrypoint C:\src\my_app\main.py --name MyControlStation --clean

The default output is an **onedir** distribution under `dist/<ApplicationName>/`. Copy the entire directory to the target computer; do not copy only the executable. Onedir is the recommended default for faster startup, easier diagnostics, and fewer one-file extraction problems on lower-performance machines.

Optional switches:

- `--onefile`: create a single executable. Startup can be slower and temporary extraction is required.
- `--console`: keep a console window for diagnostic output. The default is a windowed GUI build.
- `--icon PATH`: set the application icon.
- `--add-data SOURCE=DEST`: include assets/configuration files; repeat as needed.
- `--hidden-import MODULE`: add a dynamic import; repeat as needed.
- `--collect-all PACKAGE`: include package data and binaries; repeat as needed.
- `--exclude-module MODULE`: omit an unused dependency; repeat as needed.
- `--app-requirements requirements.txt --wheelhouse PATH`: install application-specific dependencies from a local wheelhouse without network access.
- `--smoke-test`: launch the produced executable in Qt offscreen mode with `--smoke-test` and verify clean startup.

For example, optional PyVista/VTK application dependencies can be installed into the build environment using the platform visualization wheelhouse and `requirements-visualization.txt`. Larger application-specific dependencies must also have matching wheels in a local wheelhouse for a fully offline build.

## Example

    .venv-hud-build/bin/python build/build.py --entrypoint build/examples/hud_demo.py --name HUD-Demo --clean --smoke-test

The CI pipeline builds this sample on both operating systems and publishes ready-to-run demo distributions alongside the build kits.

## Application integration notes

PyInstaller bundles Python and discovered Python/Qt dependencies, but it does not bundle external system services or drivers. ROS 2 Humble, MoveIt 2, RViz, CAN drivers, camera SDKs, GPU/CUDA runtimes, model weights, and device firmware require separate deployment and validation. A packaged Windows Qt application does not make the ROS 2 Humble robot-control stack Windows-compatible.

Always test the final distribution on a clean target machine without the development environment installed. Review Qt and third-party licenses before redistribution.
