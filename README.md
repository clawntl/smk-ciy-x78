# SMK for the CIY X78

Open firmware for the **CIY X78** (the UK ISO version of the CIY X77 TKL), built on
[SMK](https://github.com/karstx/smk), a QMK-like firmware for SinoWealth 8051 keyboards.

The goal: **VIA support**, so [OpenPeriph](https://github.com/clawntl/openperiph) can change the
keymap on every layer, the lighting (any colour, per key) and macros, and update the firmware,
the same way it does for the Cooler Master SK620 with
[qmk-sk620](https://github.com/clawntl/qmk-sk620).

## Status

| | |
| --- | --- |
| Builds SMK's X77 UK ISO firmware | ✅ (CI, with Arch's SDCC 4.6) |
| Tried on an X78 | ✅ all keys and lighting; lock lights fixed in patch 0003 |
| VIA protocol | ✅ keymap (4 layers) and lighting, 0.2.0 ([docs/via.md](docs/via.md)) |
| OpenPeriph support | ✅ OpenPeriph 0.6.0 (shows as "CIY X78 (SMK)") |
| Updates from OpenPeriph | ✅ from the first GitHub release on; waiting to be tried |
| Macros, tap-hold keys | not yet |

## Hardware

| | |
| --- | --- |
| Chip | BYK816 = SinoWealth SH68F89 (8051, 60 KB flash + 4 KB bootloader, 2 KB data block) |
| Settings memory | 24C02 EEPROM (256 bytes) |
| USB | 258A:0016; update mode 0603:1020 |
| Layout | TKL, UK ISO, per-key RGB |

## Building

```fish
git clone --recurse-submodules https://github.com/clawntl/smk-ciy-x78
cd smk-ciy-x78
./build.sh            # -> out/smk-ciy-x78-iso.hex
```

Needs `git sdcc meson ninja python` (Arch/CachyOS: `sudo pacman -S --needed git sdcc meson ninja python`).
Everything else comes from this repository: SMK is a pinned submodule, and our changes are the
patches in [patches/smk](patches/smk).

**Before flashing anything, read [docs/flashing.md](docs/flashing.md)**: back up CIY's firmware
first, and check the bootloader's MD5. What VIA can change, and how it is carried, is in
[docs/via.md](docs/via.md).

## Licence

SMK is GPL-2.0, and so is everything built from it here. CIY's firmware is not in this
repository and must never be added (`.gitignore` keeps `*.hex` and `*.bin` out).
