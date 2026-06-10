#!/usr/bin/env bash
set -euo pipefail

# Build release binary and stage dist/<arch>/ for publishing.
# Usage: ./scripts/build-release.sh

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ARCH="$(uname -m)"
DIST="${ROOT}/dist/${ARCH}"
SRC="${COSMIC_TERM_SRC:-${ROOT}/../cosmic-term}"
STAGE="${ROOT}/.stage-${ARCH}"

export PKG_CONFIG_PATH="${PKG_CONFIG_PATH:-}:/usr/lib64/pkgconfig:/usr/share/pkgconfig"
export PATH="${HOME}/.cargo/bin:${PATH}"

if [[ ! -d "${SRC}" ]]; then
    echo "Missing source checkout: ${SRC}" >&2
    exit 1
fi

rm -rf "${STAGE}" "${DIST}"
mkdir -p "${STAGE}" "${DIST}"

echo "Building cosmic-term..."
(
    cd "${SRC}"
    just build-release
    just "rootdir=${STAGE}" prefix='' install
)

install -Dm0755 "${STAGE}/bin/cosmic-term" "${DIST}/cosmic-term"
mkdir -p "${DIST}/share"
cp -a "${STAGE}/share/applications" "${DIST}/share/"
cp -a "${STAGE}/share/metainfo" "${DIST}/share/"
cp -a "${STAGE}/share/icons" "${DIST}/share/"

cp "${ROOT}/VERSION" "${DIST}/VERSION"
cp "${ROOT}/SHORTCUTS.md" "${DIST}/SHORTCUTS.md"
cp "${ROOT}/scripts/install.sh" "${DIST}/install.sh"
chmod +x "${DIST}/install.sh"

TARBALL="${ROOT}/cosmic-term-tab-reorder-${ARCH}-$(date +%Y%m%d).tar.gz"
tar -C "${ROOT}/dist" -czf "${TARBALL}" "${ARCH}"

rm -rf "${STAGE}"

echo "Staged: ${DIST}"
echo "Tarball: ${TARBALL}"
ls -lh "${DIST}/cosmic-term" "${TARBALL}"