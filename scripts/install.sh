#!/usr/bin/env bash
set -euo pipefail

# Install tab-reorder cosmic-term build to ~/.local
# Usage:
#   ./install.sh                 # from a release tarball
#   ./install.sh --build         # compile from sibling source checkout

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "${SCRIPT_DIR}/cosmic-term" ]]; then
    ROOT="${SCRIPT_DIR}"
else
    ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
fi

PREFIX="${HOME}/.local"
BIN_DIR="${PREFIX}/bin"
BUILD=0

usage() {
    cat <<'EOF'
Install tab-reorder cosmic-term to ~/.local

Options:
  --build       Build from source instead of using packaged binary
  -h, --help    Show this help

Source layout for --build (override with env var):
  COSMIC_TERM_SRC   default: ../cosmic-term
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --build) BUILD=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
    esac
    shift
done

mkdir -p "${BIN_DIR}"

install_packaged() {
    local dir="${ROOT}"

    if [[ ! -f "${dir}/cosmic-term" ]]; then
        echo "Missing packaged binary in ${dir}." >&2
        echo "Run scripts/build-release.sh or pass --build." >&2
        exit 1
    fi

    install -Dm0755 "${dir}/cosmic-term" "${BIN_DIR}/cosmic-term"

    if [[ -d "${dir}/share" ]]; then
        while IFS= read -r -d '' path; do
            rel="${path#${dir}/share/}"
            install -Dm0644 "${path}" "${PREFIX}/share/${rel}"
        done < <(find "${dir}/share" -type f -print0)
    fi
}

install_from_source() {
    local src="${COSMIC_TERM_SRC:-${ROOT}/../cosmic-term}"

    if [[ ! -d "${src}" ]]; then
        echo "Source checkout not found: ${src}" >&2
        exit 1
    fi

    export PKG_CONFIG_PATH="${PKG_CONFIG_PATH:-}:/usr/lib64/pkgconfig:/usr/share/pkgconfig"
    export PATH="${HOME}/.cargo/bin:${PATH}"

    echo "Building cosmic-term..."
    (cd "${src}" && just build-release && just "rootdir=${PREFIX}" prefix='' install)
}

echo "Installing to ${PREFIX}..."

if [[ "${BUILD}" -eq 1 ]]; then
    install_from_source
else
    install_packaged
fi

echo
echo "Installed: ${BIN_DIR}/cosmic-term"
echo
echo "Shortcuts (built in):"
echo "  Ctrl+Shift+PageUp   move tab left"
echo "  Ctrl+Shift+PageDown move tab right"
echo
echo "Restart open COSMIC Terminal windows to use the new binary."
echo "Verify PATH includes ${BIN_DIR} (should be before /usr/bin)."