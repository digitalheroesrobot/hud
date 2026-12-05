#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
REPO_ROOT="$(cd -- "${PACKAGES_DIR}/.." && pwd)"
WHEELHOUSE_DIR="${PACKAGES_DIR}/wheelhouse/linux"
ASSET_URL="https://github.com/digitalheroesrobot/hud/releases/latest/download/hud-python-offline-ubuntu-22.04-x86_64-py310.zip"
TMP_DIR="$(mktemp -d)"
ARCHIVE="${TMP_DIR}/hud-python-offline.zip"

cleanup() {
    rm -rf "${TMP_DIR}"
}
trap cleanup EXIT

if [[ "$(uname -s)" != "Linux" || "$(uname -m)" != "x86_64" ]]; then
    echo "ERROR: This downloader supports Ubuntu/Linux x86_64 only." >&2
    exit 2
fi

if ! command -v curl >/dev/null 2>&1 || ! command -v unzip >/dev/null 2>&1; then
    echo "ERROR: Install curl and unzip before downloading the offline runtime." >&2
    exit 2
fi

echo "Downloading the latest HUD offline Python runtime..."
curl --fail --location --retry 3 --output "${ARCHIVE}" "${ASSET_URL}"

echo "Extracting Linux wheelhouse..."
mkdir -p "${TMP_DIR}/extract"
unzip -q "${ARCHIVE}" 'packages/wheelhouse/linux/*' -d "${TMP_DIR}/extract"

SOURCE_DIR="${TMP_DIR}/extract/packages/wheelhouse/linux"
if [[ ! -d "${SOURCE_DIR}/core" ]] || ! compgen -G "${SOURCE_DIR}/core/*.whl" >/dev/null; then
    echo "ERROR: The downloaded release does not contain the expected Linux core wheels." >&2
    exit 2
fi

mkdir -p "${WHEELHOUSE_DIR}"
cp -a "${SOURCE_DIR}/." "${WHEELHOUSE_DIR}/"

echo "Linux offline wheelhouse is ready: ${WHEELHOUSE_DIR}"
echo "Next: cd \"${REPO_ROOT}/packages\" && bash linux/install.sh"
