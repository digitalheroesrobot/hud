# HUD

HUD is the shared foundation for high-performance, HUD-style desktop applications for integrated robot and UAV command and monitoring systems.

## Offline Python packages

Platform-specific Python 3.10 / PySide6 offline runtime bundles and installation instructions are maintained in [packages](packages/README.md). Download the Linux or Windows wheelhouse from the **Build offline Python packages** workflow artifacts.

The existing OpenArmX desktop applications use PySide6. The package baseline standardizes on PySide6 and keeps optional 3D visualization dependencies separate to preserve startup speed and reduce memory use on low-spec computers.
