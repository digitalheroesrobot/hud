# Platform Wheelhouses

The release workflow builds three independent wheel sets for each target:
- `core/`: minimal PySide6 runtime.
- `visualization/`: optional PyVista/VTK dependencies, including core requirements.
- `build/`: PySide6 plus PyInstaller and all native build-tool dependencies.

Generated wheels are stored in platform-specific directories (`linux/` and `windows/`) inside the release ZIP files. Never mix operating-system wheels.

The native build kit includes the matching build wheelhouse and scripts. Build applications on the same operating system as the target executable.
