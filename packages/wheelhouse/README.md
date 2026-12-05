# Wheelhouse

The GitHub Actions workflow builds separate Linux and Windows wheelhouses for:
- `core/`: the minimal PySide6 desktop runtime.
- `visualization/`: optional PyVista/VTK dependencies, including the core requirements.

The generated wheelhouses are packaged into platform-specific ZIP files and published as permanent assets on the repository's GitHub Releases page. Do not commit generated wheels to Git history. Never mix Linux and Windows wheels.

Keep this directory free of generated environments, caches, model weights, and runtime data.
