# HUD

HUD is the shared foundation for high-performance, HUD-style desktop applications for integrated robot and UAV command and monitoring systems.

## Offline Python and native application packages

The [packages](packages/README.md) directory provides offline Python/PySide6 runtimes and PyInstaller build environments for Ubuntu 22.04 and Windows 10/11 (Python 3.10, x86_64). GitHub Releases publish platform-specific runtime ZIPs, native build-kit ZIPs, and compiled demo application bundles.

The build kit compiles Python desktop applications on their target operating system. It uses an onedir distribution by default for faster startup and lower extraction overhead. The existing OpenArmX applications use PySide6; optional 3D visualization dependencies remain separate to preserve startup speed and reduce memory use on low-spec computers.

ROS 2 Humble, MoveIt 2, RViz, hardware drivers, camera SDKs, GPU/CUDA components, and model weights retain separate system and hardware deployment requirements.
