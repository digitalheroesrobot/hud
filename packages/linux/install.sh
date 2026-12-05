#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
WHEELHOUSE="${1:-${PACKAGES_DIR}/wheelhouse/linux/core}"
VENV_DIR="${HUD_VENV_DIR:-${PACKAGES_DIR}/.venv-hud}"

if ! command -v python3.10 >/dev/null 2>&1; then
    echo "ERROR: Python 3.10 is required. Install Python 3.10 before running this offline installer." >&2
    exit 2
fi
if [[ ! -d "${WHEELHOUSE}" ]]; then
    echo "ERROR: Wheelhouse directory not found: ${WHEELHOUSE}" >&2
    exit 2
fi
if ! compgen -G "${WHEELHOUSE}/*.whl" >/dev/null; then
    echo "ERROR: No wheel files found in ${WHEELHOUSE}" >&2
    exit 2
fi

python3.10 -m venv "${VENV_DIR}"
"${VENV_DIR}/bin/python" -m pip install --no-index --find-links "${WHEELHOUSE}" -r "${PACKAGES_DIR}/requirements-core.txt"
"${VENV_DIR}/bin/python" -c "from PySide6.QtCore import qVersion; print('PySide6 Qt runtime:', qVersion())"
echo "Offline HUD Python runtime installed at: ${VENV_DIR}"
