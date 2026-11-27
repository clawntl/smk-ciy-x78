# Patches to SMK

`build.sh` applies these, in order, to a copy of the pinned `smk` submodule (official SMK,
github.com/karstx/smk). They are ordinary `git format-patch` files.

| Patch | Why |
| --- | --- |
| 0001-const-code-pointers-for-sdcc-4.6 | SDCC 4.6 (Arch/CachyOS) rejects non-const pointers into code space under `--Werror` (error 357). Makes them const; the firmware is byte-for-byte the same with SDCC 4.5. |
| 0002-build-without-sinowisp | SMK's build requires the `sinowisp` flasher even to make a .hex. Makes it optional, so CI can build. |
| 0003-lock-lights | On the X78, Caps Lock lit the Scroll light and the other way round. Swaps them, and shows the Windows-key lock (Fn+Win) on the third light, which is marked W, instead of Num Lock. |

To move to a newer SMK: update the submodule (`git -C smk fetch origin && git -C smk checkout <commit>`),
run `./build.sh`, and if a patch no longer applies, fix it in `.build/smk` and regenerate it
with `git -C .build/smk format-patch`.
