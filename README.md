# COSMIC Terminal tab reorder (unofficial)

Prebuilt **cosmic-term** with keyboard shortcuts to reorder tabs, while upstream PR is pending:

- [pop-os/cosmic-term#842](https://github.com/pop-os/cosmic-term/pull/842)

## Quick install (Fedora / COSMIC, x86_64)

```bash
curl -fsSL https://github.com/erik-balfe/cosmic-term-tab-reorder/releases/latest/download/install.sh | bash
```

Or download a release tarball and run:

```bash
tar xzf cosmic-term-tab-reorder-x86_64-*.tar.gz
cd x86_64
./install.sh
```

Installs to `~/.local/bin` and `~/.local/share` — overrides the RPM copy when `~/.local/bin` is before `/usr/bin` in `PATH` (default on Fedora COSMIC).

Restart any open COSMIC Terminal windows after installing.

## Default shortcuts

| Shortcut | Action |
|----------|--------|
| Ctrl+Shift+PageUp | Move tab left |
| Ctrl+Shift+PageDown | Move tab right |

Also available in the View menu. Rebindable in COSMIC Terminal settings.

## Build from source

```bash
git clone https://github.com/erik-balfe/cosmic-term -b feat/keyboard-tab-reorder-441 cosmic-term
git clone https://github.com/erik-balfe/cosmic-term-tab-reorder

cd cosmic-term-tab-reorder
COSMIC_TERM_SRC=../cosmic-term ./scripts/install.sh --build
```

**Build deps (Fedora):** `rust cargo just libxkbcommon-devel wayland-devel clang`

## Uninstall

```bash
rm -f ~/.local/bin/cosmic-term
rm -f ~/.local/share/applications/com.system76.CosmicTerm.desktop
# optional: remove metainfo/icons if you want a full cleanup
```

## Publishing a release (maintainers)

```bash
./scripts/build-release.sh
gh release create vYYYY.MM.DD cosmic-term-tab-reorder-x86_64-*.tar.gz install.sh --notes "..."
```