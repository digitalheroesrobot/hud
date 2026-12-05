# Offline Python Desktop Runtime and Native Executable Build Packages

This directory contains reproducible, platform-specific Python desktop runtimes and offline native executable build environments for HUD-style desktop applications built with **PySide6**.

The purpose is to let developers prepare a Python/Qt application on a connected build machine, compile it into a native distribution, and deploy that distribution to a matching target computer without requiring the target computer to have the Python development environment.

## 1. Supported targets and baseline

| Target | Python | Architecture | Native output |
|---|---:|---|---|
| Ubuntu 22.04 LTS | 3.10 | x86_64 | Linux ELF executable and shared-library bundle |
| Windows 10/11 | 3.10 | x86_64 | Windows EXE and supporting DLL bundle |

Use the package ZIP that matches the target operating system. Linux and Windows wheels, virtual environments, and executables are not interchangeable. Build on the same operating system family as the intended deployment target; this kit does not cross-compile.

### Why PySide6

PySide6 is the standard Qt binding for this repository because the existing OpenArmX desktop applications use it. The baseline pins PySide6 6.7.3 for reproducible Python 3.10 packaging. PyQt6 is not installed alongside PySide6 in this baseline; mixing Qt bindings in one process can create plugin and runtime conflicts.

## 2. Package layout

| Path | Purpose |
|---|---|
| `requirements-core.txt` | Minimal PySide6 desktop runtime |
| `requirements-visualization.txt` | Optional PyVista/VTK 3D visualization profile, including the core runtime |
| `requirements-build.txt` | Core runtime plus pinned PyInstaller compiler |
| `linux/install.sh` | Offline Linux runtime installer |
| `windows/install.ps1` | Offline Windows runtime installer |
| `build/install-env.sh` | Offline Linux native-build environment installer |
| `build/install-env.ps1` | Offline Windows native-build environment installer |
| `build/build.py` | Reusable PyInstaller build driver |
| `build/examples/hud_demo.py` | Small PySide6 demo used by CI and as a packaging example |
| `wheelhouse/linux/core/` | Linux core runtime wheels |
| `wheelhouse/linux/visualization/` | Linux optional visualization wheels |
| `wheelhouse/linux/build/` | Linux PyInstaller toolchain wheels |
| `wheelhouse/windows/core/` | Windows core runtime wheels |
| `wheelhouse/windows/visualization/` | Windows optional visualization wheels |
| `wheelhouse/windows/build/` | Windows PyInstaller toolchain wheels |

The published build-kit ZIP contains the matching platform wheelhouses and scripts. The smaller runtime ZIP omits the compiler and its build-only dependencies.

## 3. Choose the right download

Open the [GitHub Releases](https://github.com/digitalheroesrobot/hud/releases) page and select the latest release named **Offline Python Runtime and Native Build Kits**.

Each release publishes three ZIPs per target:

| ZIP name prefix | Intended use |
|---|---|
| `hud-python-offline-...` | Install the minimal offline PySide6 runtime in a Python virtual environment |
| `hud-python-build-kit-...` | Set up an offline PyInstaller environment and compile your own application |
| `hud-demo-app-...` | Run the already compiled demonstration application; no Python installation is needed for the demo itself |

Extract the ZIP on the matching operating system. For the runtime and build-kit ZIPs, the extracted directory contains the `packages/` directory. Open a terminal in that directory before running the commands below.

## 4.1 One-command Linux wheelhouse download from a repository clone

A normal Git clone does not contain the large platform wheelhouse files. Team members can still start from only the repository URL: clone the repository, then run the downloader below. It automatically fetches the latest Ubuntu 22.04 x86_64 runtime release and places the Linux wheels in the directory expected by `linux/install.sh`.

```bash
git clone https://github.com/digitalheroesrobot/hud.git
cd hud
bash packages/linux/download-wheelhouse.sh
cd packages
bash linux/install.sh
```

The downloader requires `curl` and `unzip`. It downloads the latest stable asset through GitHub's `releases/latest/download` URL, so team members do not need to open the Releases page or copy a version-specific URL. It only downloads the Linux core, visualization, and build wheelhouse directories; the standard runtime installation uses the core wheels.

For Windows, download the matching Windows runtime ZIP from [GitHub Releases](https://github.com/digitalheroesrobot/hud/releases) and extract it before running the PowerShell installer.

## 4. Install the minimal Python/Qt runtime

This profile is intended for developing or running Python source applications without the compiler.

### Ubuntu 22.04

Prerequisite: Python 3.10 and the Python venv support package must be installed by the system administrator.

```bash
cd packages
bash linux/install.sh
```

The installer creates `.venv-hud/`, installs the pinned PySide6 dependencies from `wheelhouse/linux/core` using pip's `--no-index` mode, and checks the Qt runtime version.

Activate it when needed:

```bash
source .venv-hud/bin/activate
python -c "from PySide6.QtWidgets import QApplication; print('PySide6 ready')"
```

### Windows 10/11 PowerShell

Prerequisite: install Python 3.10 and the Python Launcher (`py.exe`).

```powershell
cd packages
.\windows\install.ps1
.\.venv-hud\Scripts\Activate.ps1
python -c "from PySide6.QtWidgets import QApplication; print('PySide6 ready')"
```

Both installers work from the local wheelhouse and do not contact PyPI. The Python interpreter itself is a prerequisite and is not embedded in the runtime wheel ZIP.

## 5. Install the offline native executable build environment

Use the **native build-kit ZIP**, not the smaller runtime ZIP. It includes the build-only wheelhouse containing PyInstaller and its dependencies.

The installer creates a separate `.venv-hud-build/` virtual environment. It does not modify the system Python installation.

### Ubuntu 22.04

```bash
cd packages
bash build/install-env.sh

.venv-hud-build/bin/python -m PyInstaller --version
```

The script uses `python3.10`, creates the virtual environment, and installs `requirements-build.txt` from `wheelhouse/linux/build` with `--no-index`.

### Windows 10/11 PowerShell

```powershell
cd packages
.\build\install-env.ps1

.\.venv-hud-build\Scripts\python.exe -m PyInstaller --version
```

The script uses `py -3.10` and installs from `wheelhouse\windows\build` without accessing PyPI.

### Custom paths

The Linux build installer accepts an optional wheelhouse path as its first argument. Its virtual environment location can be overridden with `HUD_BUILD_VENV_DIR`.

The Windows installer accepts `-WheelhousePath` and `-VenvPath` parameters. The runtime installers also accept platform-specific wheelhouse and virtual-environment paths; see the scripts for their exact parameter/environment-variable names.

## 6. Compile your own PySide6 application

Run the build driver from the extracted `packages/` directory, using the build virtual environment created above.

### Linux example

```bash
.venv-hud-build/bin/python build/build.py \
  --entrypoint /path/to/my_app/main.py \
  --name MyControlStation \
  --clean
```

### Windows PowerShell example

```powershell
.\.venv-hud-build\Scripts\python.exe .\build\build.py `
  --entrypoint C:\src\my_app\main.py `
  --name MyControlStation `
  --clean
```

The default output is:

- Linux: `dist/MyControlStation/MyControlStation`
- Windows: `dist/MyControlStation/MyControlStation.exe`

The complete `dist/MyControlStation/` directory is the deployable **onedir** bundle. Copy the entire directory to the target computer; do not copy only the executable. Keep the files and subdirectories generated beside the executable because they contain the Python runtime, Qt libraries/plugins, and collected dependencies.

### Build the included demo

Linux:

```bash
.venv-hud-build/bin/python build/build.py \
  --entrypoint build/examples/hud_demo.py \
  --name HUD-Demo \
  --clean --console --smoke-test
```

Windows PowerShell:

```powershell
.\.venv-hud-build\Scripts\python.exe .\build\build.py `
  --entrypoint .\build\examples\hud_demo.py `
  --name HUD-Demo `
  --clean --console --smoke-test
```

The demo is also compiled and smoke-tested by the repository's GitHub Actions workflow on both supported operating systems.

## 7. Build driver options

The build driver accepts the following arguments:

| Option | Description |
|---|---|
| `--entrypoint FILE` | Required Python application entry-point file |
| `--name NAME` | Required application/distribution name |
| `--dist-dir DIR` | Output directory; defaults to `dist` |
| `--work-dir DIR` | PyInstaller temporary work directory; defaults to `build-work` |
| `--spec-dir DIR` | Generated spec-file directory; defaults to `build-spec` |
| `--onefile` | Create one executable instead of an onedir folder |
| `--console` | Keep a console window for diagnostic output; GUI/windowed mode is the default |
| `--icon PATH` | Set the application icon; use a Windows `.ico` file for Windows builds |
| `--add-data SOURCE=DEST` | Include a file or directory such as UI assets, configuration templates, or images; may be repeated |
| `--hidden-import MODULE` | Include a module imported dynamically at runtime; may be repeated |
| `--collect-all PACKAGE` | Collect package data and binaries; may be repeated |
| `--exclude-module MODULE` | Exclude an unused module to reduce bundle size; may be repeated |
| `--app-requirements FILE` | Install extra application requirements into the build environment before compilation |
| `--wheelhouse DIR` | Local wheel directory required together with `--app-requirements`; installation uses `--no-index` |
| `--smoke-test` | Launch the produced executable with `--smoke-test` and require a successful exit within 60 seconds |
| `--clean` | Remove the named app's previous distribution, work directory, spec directory, and spec file before building |

### Onedir or onefile?

**Onedir is the recommended default for the control station.** It starts without unpacking the complete application into a temporary directory on every launch, is easier to inspect and troubleshoot, and is usually friendlier to low-performance systems.

Use `--onefile` only when a single-file handoff is more important than startup speed. Onefile applications extract their contents at launch and can take longer to start. They may also trigger stricter endpoint-security scanning.

### Console and GUI mode

The default is `--windowed`, suitable for a desktop GUI. Add `--console` while diagnosing startup errors or when the application writes useful terminal logs. Do not suppress diagnostics until the packaged application has been tested on the target computer.

### Include application assets

For example, to place a local asset directory under `assets` in the bundle:

```bash
.venv-hud-build/bin/python build/build.py \
  --entrypoint /src/control_station/main.py \
  --name ControlStation \
  --add-data /src/control_station/assets=assets
```

Use the same `SOURCE=DEST` form on Windows. The build driver converts the separator to the one expected by the host operating system.

### Dynamic imports and package data

Some frameworks load modules, plugins, or data files dynamically. PyInstaller may not detect those automatically. Add the missing module with `--hidden-import MODULE`, or collect a package's data and binaries with `--collect-all PACKAGE`. Use `--exclude-module MODULE` only after confirming that the application never needs that module.

### Application-specific offline dependencies

Place all compatible wheels for additional application dependencies in a local directory, then run:

```bash
.venv-hud-build/bin/python build/build.py \
  --entrypoint /src/my_app/main.py \
  --name MyApplication \
  --app-requirements /src/my_app/requirements.txt \
  --wheelhouse /src/offline-wheels
```

The driver installs these dependencies into the build virtual environment using `pip install --no-index --find-links`. Every required dependency must be present in the wheelhouse and compatible with the selected OS, architecture, and Python version. The build driver does not download missing packages from the internet.

### Smoke-test contract

The smoke-test option runs the generated executable with the `--smoke-test` argument and sets Qt's platform to `offscreen` if it is not already set. Your application must recognize that argument, initialize the critical UI/runtime components, and exit with status 0 without waiting for interactive input. The included demo implements this contract. For a production application, implement a safe startup-only smoke-test path that does not connect to or move physical hardware.

## 8. Deployment checklist

Before handing a bundle to an operator:

1. Build on the same OS family and architecture as the target.
2. Use the complete onedir output directory, not just the main EXE/ELF file.
3. Test on a clean computer without the development virtual environment.
4. Confirm required system libraries, display services, fonts, permissions, and device access.
5. Test application startup, shutdown, logging, configuration loading, and all required UI screens.
6. Verify optional Qt plugins, dynamically imported modules, and application assets are present.
7. Verify that the application does not accidentally start robot motion or hardware communication during a packaging smoke test.
8. Keep a known-good previous release available for rollback.

For Linux, the target machine still needs compatible system-level Qt/X11/Wayland/OpenGL libraries where they are not bundled by PyInstaller. The CI runner installs Qt/XCB libraries for its own smoke test; that does not automatically install them on your deployed computer. The exact runtime packages depend on the Qt platform plugin and graphics stack used by the application.

## 9. Robotics and external dependency boundary

This package system bundles Python modules and dependencies discovered by PyInstaller. It does **not** bundle or provision all external operating-system services, kernel drivers, firmware, or hardware stacks.

The following remain separate deployment tasks and must be validated for each application and target:

- ROS 2 Humble and its system packages
- MoveIt 2 and RViz
- CAN/CAN-FD drivers, permissions, and device configuration
- Robot firmware and vendor communication libraries
- RealSense SDK and camera access
- GPU drivers, CUDA, and other hardware acceleration runtimes
- MegaPose model weights and other large model assets

In particular, this Windows desktop packaging toolchain does not make ROS 2 Humble, MoveIt 2, RViz, or Linux-specific robot drivers available on Windows. A Windows GUI may communicate with a separately deployed robot service, but that communication architecture must be designed and tested independently.

PyVista/VTK are an optional visualization profile. They are deliberately not part of the minimal runtime profile; include them only for applications that need 3D visualization and validate their size, startup time, GPU/CPU usage, and target-machine compatibility.

## 10. Rebuild and release automation

The workflow `.github/workflows/build-offline-packages.yml` runs on pushes affecting `packages/`, pull requests, and manual dispatch. It creates separate Linux and Windows wheelhouses, verifies offline dependency resolution, installs each build kit without PyPI, compiles the demo, and runs the demo smoke test.

For builds on `main`, the workflow publishes three ZIP artifacts per platform as a permanent GitHub Release. Temporary Actions artifacts are useful for CI inspection; use the GitHub Release assets for long-term downloads.

## 11. Licensing

PySide6/Qt and all third-party dependencies retain their own license terms. Review the applicable Qt LGPL/GPL or commercial licensing requirements, include required notices, and verify obligations for dynamic linking and redistribution before distributing a commercial or closed-source application. PyInstaller does not remove or replace third-party license obligations.
