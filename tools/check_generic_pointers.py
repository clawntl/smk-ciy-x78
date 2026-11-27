#!/usr/bin/env python3
"""Looks through SDCC's assembly for a generic-pointer access whose memory-type byte (B) holds
the same value as the address's high byte (DPH): what SDCC 4.6.0 produced in the X77 LED code,
sending a store to the wrong memory (patches/smk/0008). Run after ./build.sh; CI does.

python3 tools/check_generic_pointers.py [build dir]   exits 1 if it finds one"""

import pathlib
import re
import sys

build = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".build/smk/build")
BRANCH = ("lcall", "ljmp", "sjmp", "jc", "jnc", "jz", "jnz", "cjne", "djnz", "ret", "jb", "jnb", "jbc")


def norm(x):
    return x[1:] if re.fullmatch(r"ar\d", x) else x


found = 0
for asm in sorted(build.rglob("*.asm")):
    code = [l.split(";")[0].strip() for l in asm.read_text(errors="replace").splitlines()]
    for i, line in enumerate(code):
        if not re.match(r"lcall\s+__gptr(put|get)", line):
            continue
        src, acc = {}, None
        for seq, w in enumerate(code[max(0, i - 40):i]):
            m = re.match(r"(\S+)\s*(.*)", w)
            if not m:
                continue
            op, args = m.groups()
            if w.endswith(":") or op in BRANCH:
                src, acc = {}, None
                continue
            if op in ("push", "pop"):
                continue
            a = [norm(x.strip()) for x in args.split(",")]
            if op == "mov" and len(a) == 2:
                d, s = a
                val = f"mem{seq}" if s.startswith("@") else acc if s == "a" else src.get(s, f"{s}{seq}")
                if d == "a":
                    acc = val
                else:
                    src[d] = val
            else:
                if a and a[0] == "a":
                    acc = f"acc{seq}"
                if op in ("mul", "div"):
                    acc, src["b"] = f"acc{seq}", f"b{seq}"
                elif a and a[0] != "a":
                    src[a[0]] = f"{a[0]}{seq}"
        if src.get("dph") and src.get("dph") == src.get("b"):
            found += 1
            print(f"{asm.relative_to(build)}:{i + 1}: generic pointer type byte = address high byte")
            print("    " + " | ".join(code[max(0, i - 8):i + 1]))
print(f"{found} suspicious generic pointer access(es)" if found else "generic pointers: OK")
sys.exit(1 if found else 0)
