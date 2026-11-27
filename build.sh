#!/usr/bin/env bash
# Build SMK firmware for the CIY X78 (UK ISO) from this repository alone.
#
#   ./build.sh          -> out/smk-ciy-x78-iso.hex
#   ./build.sh clean    -> remove .build/ (the patched SMK copy and its build folder)
#
# What it does (nothing outside this folder is touched, no sudo):
#   1. checks out the smk submodule (official SMK, pinned commit)
#   2. copies it to .build/smk and applies patches/smk/*.patch
#   3. builds it with meson and copies the .hex to out/
#
# Needs: git, sdcc (4.5 or newer), meson, ninja, python3. See docs/flashing.md.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD="$ROOT/.build"
TREE="$BUILD/smk"
OUT="$ROOT/out"
KEYBOARD="ciy-x77"   # SMK's port; the X78 is the X77's UK ISO version
LAYOUT="iso"

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

if [ "${1:-}" = clean ]; then
    rm -rf "$BUILD"
    say "removed .build/"
    exit 0
fi

# ---- 0. tools -----------------------------------------------------------------------------
missing=()
for t in git sdcc meson ninja python3; do
    command -v "$t" >/dev/null 2>&1 || missing+=("$t")
done
if [ ${#missing[@]} -gt 0 ]; then
    cat >&2 <<EOF
Missing: ${missing[*]}

Install them from your distribution's official packages, e.g.
  Arch / CachyOS:  sudo pacman -Syu
                   sudo pacman -S --needed git sdcc meson ninja python
  Fedora:          sudo dnf install git sdcc meson ninja-build python3
SDCC must be 4.5 or newer (SMK uses --std-c23).
EOF
    exit 1
fi

# ---- 1. pinned official SMK ---------------------------------------------------------------
if [ -d "$ROOT/.git" ] || [ -f "$ROOT/.git" ]; then
    say "checking out the smk submodule"
    git -C "$ROOT" submodule update --init smk
fi
[ -f "$ROOT/smk/meson.build" ] \
    || die "smk/ is empty. Clone with: git clone --recurse-submodules https://github.com/clawntl/smk-ciy-x78"
BASE="$(git -C "$ROOT/smk" rev-parse HEAD)"

# ---- 2. patched copy (rebuilt only when the base commit or the patches change) ------------
STAMP="$BASE $(cat "$ROOT"/patches/smk/*.patch | sha256sum | cut -d' ' -f1)"
if [ ! -f "$TREE/.x78-stamp" ] || [ "$(cat "$TREE/.x78-stamp")" != "$STAMP" ]; then
    say "preparing patched SMK in .build/smk (base ${BASE:0:12})"
    rm -rf "$TREE"
    mkdir -p "$BUILD"
    git clone -q --no-checkout "$ROOT/smk" "$TREE" 2>/dev/null \
        || git clone -q --no-checkout "file://$ROOT/smk" "$TREE"
    git -C "$TREE" checkout -q --detach "$BASE"
    git -C "$TREE" remote set-url origin https://github.com/karstx/smk
    for p in "$ROOT"/patches/smk/*.patch; do
        say "  applying $(basename "$p")"
        git -C "$TREE" -c user.name=x78-build -c user.email=build@localhost \
            am -q --3way --committer-date-is-author-date "$p" \
            || die "patch $(basename "$p") does not apply; see patches/smk/README.md"
    done
    echo "$STAMP" > "$TREE/.x78-stamp"
fi

# ---- 3. build -----------------------------------------------------------------------------
if [ ! -f "$TREE/build/build.ninja" ]; then
    say "configuring (meson)"
    meson setup "$TREE/build" "$TREE" >/dev/null
fi
# VIA reports the version in VERSION (1.2.3 -> 0x010203), so apps can tell builds apart
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
IFS=. read -r V_MAJ V_MIN V_PAT <<< "$VERSION"
meson configure "$TREE/build" -Dvia_firmware_version="$(printf '0x%02x%02x%02x' "$V_MAJ" "$V_MIN" "${V_PAT:-0}")" >/dev/null
TARGET="${KEYBOARD}_${LAYOUT}_smk.hex"
say "building $TARGET with $(sdcc --version | head -n1 | sed 's/.* \([0-9]\+\.[0-9]\+\.[0-9]\+\).*/SDCC \1/')"
meson compile -C "$TREE/build" "$TARGET"

mkdir -p "$OUT"
cp "$TREE/build/$TARGET" "$OUT/smk-ciy-x78-$LAYOUT.hex"
say "done: out/smk-ciy-x78-$LAYOUT.hex"
( cd "$OUT" && sha256sum "smk-ciy-x78-$LAYOUT.hex" )
echo "Flash it (see docs/flashing.md first):"
echo "  sudo ~/.cargo/bin/sinowisp write -d $KEYBOARD --force out/smk-ciy-x78-$LAYOUT.hex"
