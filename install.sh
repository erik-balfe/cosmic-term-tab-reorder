#!/usr/bin/env bash
set -euo pipefail

# Bootstrap installer for GitHub releases.
#   curl -fsSL https://github.com/erik-balfe/cosmic-term-tab-reorder/releases/latest/download/install.sh | bash

REPO="erik-balfe/cosmic-term-tab-reorder"
ARCH="$(uname -m)"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

echo "Fetching latest ${REPO} release for ${ARCH}..."

if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
    TAG="$(gh release view --repo "${REPO}" --json tagName -q .tagName)"
    gh release download "${TAG}" --repo "${REPO}" --pattern "cosmic-term-tab-reorder-${ARCH}-*.tar.gz" --dir "${TMP}"
else
    URL="$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" | python3 -c "
import json, sys
data = json.load(sys.stdin)
arch = sys.argv[1]
for asset in data.get('assets', []):
    name = asset['name']
    if name.startswith(f'cosmic-term-tab-reorder-{arch}-') and name.endswith('.tar.gz'):
        print(asset['browser_download_url'])
        break
" "${ARCH}")"
    if [[ -z "${URL}" ]]; then
        echo "No release asset found for ${ARCH}." >&2
        exit 1
    fi
    curl -fsSL "${URL}" -o "${TMP}/release.tar.gz"
fi

TARBALL="$(find "${TMP}" -name 'cosmic-term-tab-reorder-*.tar.gz' | head -1)"
tar -xzf "${TARBALL}" -C "${TMP}"
bash "${TMP}/${ARCH}/install.sh" "$@"