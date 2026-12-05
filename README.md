# HUD

HUD is the shared foundation for high-performance, HUD-style desktop applications for integrated robot and UAV command, control, and monitoring systems.

## Offline Python runtimes and native executable builds

The `packages/` directory provides a reproducible Python 3.10 / PySide6 desktop runtime and an offline PyInstaller toolchain for:

- Ubuntu 22.04 LTS, x86_64
- Windows 10/11, x86_64

It includes platform-specific wheelhouses, offline installation scripts, a reusable PyInstaller build driver, and a small PySide6 demonstration application. The CI workflow builds and smoke-tests the demo independently on Linux and Windows, then publishes downloadable ZIP bundles.

### Published packages

For each supported platform, the latest GitHub Release contains:

1. **Offline runtime ZIP** — the PySide6 runtime wheels and runtime installer.
2. **Native build-kit ZIP** — PySide6, PyInstaller, all required build-tool wheels, and build scripts.
3. **Compiled demo ZIP** — a ready-to-run native HUD demo application built on that operating system.

See [GitHub Releases](https://github.com/digitalheroesrobot/hud/releases) for downloads and [packages/README.md](packages/README.md) for complete installation, build, command-line, and deployment instructions.

### Build strategy

The build driver uses PyInstaller and defaults to an **onedir** distribution. This is the recommended option for lower-spec computers because it avoids one-file extraction at every launch and generally starts faster. A **onefile** option is also available when a single executable is preferred.

Native builds must be produced on the target operating system: Linux builds produce Linux binaries, and Windows builds produce Windows executables. These bundles target x86_64 and Python 3.10.

The current desktop baseline is **PySide6**. It is intentionally consistent with the existing OpenArmX desktop applications; PyQt6 is not mixed into this environment.

### Runtime and hardware integration boundary

The Python/Qt package and PyInstaller do not replace the operating system's robotics and hardware stack. ROS 2 Humble, MoveIt 2, RViz, CAN/CAN-FD drivers, camera SDKs, GPU/CUDA runtimes, firmware, and MegaPose model assets have separate system, hardware, and deployment requirements. Packaging a Windows Qt desktop application does not make a ROS 2 Humble robot-control stack available on Windows.

Optional PyVista/VTK visualization dependencies are kept separate from the minimal desktop profile to avoid increasing installation size, memory use, and startup cost for applications that do not need 3D visualization.

### CI verification

The GitHub Actions workflow `.github/workflows/build-offline-packages.yml` creates platform-specific wheelhouses, installs the build toolchain offline, compiles the PySide6 demo, runs its startup smoke test, and publishes the runtime, build-kit, and demo ZIPs as a GitHub Release.

See [packages/build/README.md](packages/build/README.md) for the build driver and application integration details.
