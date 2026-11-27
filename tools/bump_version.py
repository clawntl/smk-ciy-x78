#!/usr/bin/env python3
"""Raises the firmware version: python3 tools/bump_version.py patch|minor|major|none

Changes VERSION (which build.sh gives VIA as the firmware version, so OpenPeriph can tell an
update is available), and turns "## Unreleased" in CHANGELOG.md into "## vX.Y.Z (date)".
Used by the Release workflow; works the same locally."""

import datetime
import pathlib
import sys

root = pathlib.Path(__file__).resolve().parent.parent
part = (sys.argv[1] if len(sys.argv) > 1 else "patch").split()[0]

version = root / "VERSION"
major, minor, patch = (int(x) for x in version.read_text().strip().split("."))
if part == "major":
    major, minor, patch = major + 1, 0, 0
elif part == "minor":
    minor, patch = minor + 1, 0
elif part == "patch":
    patch += 1
elif part != "none":
    sys.exit(f"unknown part {part!r}: use patch, minor, major or none")
new = f"{major}.{minor}.{patch}"
if not all(0 <= n < 256 for n in (major, minor, patch)):
    sys.exit("each part of the version must fit in a byte (VIA reports it as 0xMMmmpp)")
version.write_text(new + "\n")

log = root / "CHANGELOG.md"
today = datetime.date.today().isoformat()
t = log.read_text()
if f"## v{new} " not in t and f"## v{new}\n" not in t:
    t = t.replace("## Unreleased", f"## Unreleased\n\n## v{new} ({today})", 1)
log.write_text(t)
print(new)
