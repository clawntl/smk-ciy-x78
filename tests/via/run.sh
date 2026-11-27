#!/usr/bin/env bash
# Runs the VIA host tests against the patched SMK in .build/smk (run ./build.sh first).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$HERE/../../.build/smk/src"
[ -f "$SRC/smk/via.c" ] || { echo "run ./build.sh first (needs the patched SMK in .build/smk)" >&2; exit 1; }
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
# the VIA sources and the headers they share with the firmware, next to the stand-ins
cp "$SRC/smk/via.c" "$SRC/smk/via.h" "$SRC/smk/dynamic_keymap.c" "$SRC/smk/dynamic_keymap.h" \
   "$SRC/smk/keycodes.h" "$SRC/sino51lib/flash.h" "$WORK/"
cp "$HERE"/*.h "$HERE"/*.c "$WORK/"
cc -std=c2x -Wall -Werror -include "$WORK/shim.h" -DVIA_FIRMWARE_VERSION=0x000200 -DISP_ENABLE \
   -I"$WORK" -o "$WORK/test" "$WORK/test.c" "$WORK/stubs.c" "$WORK/via.c" "$WORK/dynamic_keymap.c"
"$WORK/test"
