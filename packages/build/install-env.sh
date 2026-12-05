#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
WHEELHOUSE="${1:-${PACKAGES_DIR}/wheelhouse/linux/build}"
VENV_DIR="${HUD_BUILD_VENV_DIR:-${PACKAGES_DIR}/.venv-hud-build}"

if ! command -v python3.10 >/dev/null 2>&1; then
    echo "ERROR: Python 3.10 is required." >&2
    exit 2
fi
if [[ ! -d "${WHEELHOUSE}" ]] || ! compgen -G "${WHEELHOUSE}/*.whl" >/dev/null; then
    echo "ERROR: Build wheelhouse is missing or empty: ${WHEELHOUSE}" >&2
    exit 2
fi

python3.10 -m venv "${VENV_DIR}"
"${VENV_DIR}/bin/python" -m pip install --no-index --find-links "${WHEELHOUSE}" -r "${PACKAGES_DIR}/requirements-build.txt"
"${VENV_DIR}/bin/python" -m PyInstaller --version
echo "Offline native build environment installed at: ${VENV_DIR}"
