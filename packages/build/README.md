# Native Desktop Executable Build Kit

This directory contains the offline installers, reusable PyInstaller build driver, and a small PySide6 sample application used to verify native desktop packaging.

For the complete package overview, installation procedures, and deployment checklist, see [../README.md](../README.md).

## Supported build targets

- Ubuntu 22.04 LTS, x86_64, Python 3.10
- Windows 10/11, x86_64, Python 3.10

Build on the operating system family and architecture that will run the application. Linux builds produce Linux executables; Windows builds produce Windows EXE distributions. This kit does not cross-compile.

## Prepare the offline environment

Download the matching **HUD Python Build Kit** ZIP from [GitHub Releases](https://github.com/digitalheroesrobot/hud/releases), extract it, and open a terminal in its `packages/` directory.

Ubuntu:

```bash
bash build/install-env.sh
.venv-hud-build/bin/python -m PyInstaller --version
```

Windows PowerShell:

```powershell
.\build\install-env.ps1
.\.venv-hud-build\Scripts\python.exe -m PyInstaller --version
```

The installers require Python 3.10 to be present (`python3.10` on Linux; `py -3.10` and the Python Launcher on Windows). They create `.venv-hud-build/` and install the pinned requirements from the platform-specific local build wheelhouse using `--no-index`. No PyPI connection is used.

## Build an application

Ubuntu:

```bash
.venv-hud-build/bin/python build/build.py \
  --entrypoint /path/to/my_app/main.py \
  --name MyControlStation \
  --clean
```

Windows PowerShell:

```powershell
.\.venv-hud-build\Scripts\python.exe .\build\build.py `
  --entrypoint C:\src\my_app\main.py `
  --name MyControlStation `
  --clean
```

The default output is an **onedir** distribution:

- Linux: `dist/MyControlStation/MyControlStation`
- Windows: `dist/MyControlStation/MyControlStation.exe`

Copy the complete `dist/MyControlStation/` directory to the target computer. Do not copy only the main executable. Onedir is recommended for faster startup, easier diagnostics, and less launch-time extraction overhead on low-performance machines.

## Build the sample and run a smoke test

Ubuntu:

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

The smoke test launches the compiled program with `--smoke-test`, sets Qt to the offscreen platform when not already configured, and requires a successful exit within 60 seconds. Production applications should implement a safe non-interactive startup check that does not initiate hardware communication or robot motion.

## Build driver arguments

Run `python build/build.py --help` for the live argument list.

| Argument | Meaning |
|---|---|
| `--entrypoint FILE` | Required Python entry-point |
| `--name NAME` | Required output name |
| `--dist-dir DIR` | Distribution directory (default: `dist`) |
| `--work-dir DIR` | PyInstaller work directory (default: `build-work`) |
| `--spec-dir DIR` | Spec-file directory (default: `build-spec`) |
| `--onefile` | Create a single executable instead of onedir |
| `--console` | Keep a console window; default is windowed GUI |
| `--icon PATH` | Set the application icon |
| `--add-data SOURCE=DEST` | Include a data file or directory; repeatable |
| `--hidden-import MODULE` | Include a dynamic import; repeatable |
| `--collect-all PACKAGE` | Collect package data and binaries; repeatable |
| `--exclude-module MODULE` | Exclude an unused module; repeatable |
| `--app-requirements FILE` | Install application-specific requirements before packaging |
| `--wheelhouse DIR` | Local wheels required for offline application dependency installation |
| `--smoke-test` | Run the built executable with `--smoke-test` |
| `--clean` | Remove the named app's previous output and intermediate files |

Example with assets:

```bash
.venv-hud-build/bin/python build/build.py \
  --entrypoint /src/app/main.py \
  --name ControlStation \
  --add-data /src/app/assets=assets \
  --hidden-import my_dynamic_plugin \
  --collect-all my_plugin_package \
  --clean
```

Example with application-specific offline wheels:

```bash
.venv-hud-build/bin/python build/build.py \
  --entrypoint /src/app/main.py \
  --name ControlStation \
  --app-requirements /src/app/requirements.txt \
  --wheelhouse /src/offline-wheels
```

Every required wheel must already exist in the local wheelhouse and match the OS, architecture, and Python version. The build script deliberately uses pip's `--no-index` option and will fail rather than silently download missing dependencies.

## Onefile versus onedir

Use onedir by default for robot and UAV control-station software. It avoids extracting the entire application to a temporary directory on every launch, usually starts faster, and is easier to inspect when a Qt plugin or shared library is missing.

Use `--onefile` only when a single-file delivery is required. Onefile startup may be slower and it extracts files at runtime.

## Runtime considerations

PyInstaller bundles Python and dependencies that it discovers, but it does not install external OS services, kernel drivers, firmware, or all system libraries.

Linux targets may need compatible system Qt/XCB, display-server, OpenGL/EGL, and other shared libraries. The CI workflow installs Qt/XCB libraries on its Ubuntu runner for its own smoke test; those packages are not automatically installed on the deployed machine.

ROS 2 Humble, MoveIt 2, RViz, CAN/CAN-FD drivers, RealSense SDK, GPU/CUDA runtimes, firmware, and MegaPose model assets require separate deployment and testing. A packaged Windows Qt application does not make the ROS 2 Humble robotics stack Windows-compatible.

Keep PyVista/VTK optional unless the application needs 3D visualization. They increase package size and can affect memory use and startup.

## CI and licensing

The GitHub Actions workflow builds this sample independently on Ubuntu and Windows, installs each toolchain from its local wheelhouse, and runs the compiled executable smoke test. Successful main-branch runs publish runtime, build-kit, and demo ZIPs as GitHub Release assets.

Review Qt/PySide6 and all third-party license terms before redistribution, including any LGPL/GPL or commercial licensing obligations.
