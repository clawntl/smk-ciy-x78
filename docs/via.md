# VIA on the X78

From version 0.2.0 the firmware speaks VIA (protocol 12, as QMK), so
[OpenPeriph](https://github.com/clawntl/openperiph) can change the keymap on four layers and the
backlight while the keyboard is plugged in. Changes are kept in the keyboard and survive unplugging.

## What works

| | |
| --- | --- |
| Keymap, 4 layers | ✅ any QMK basic keycode, media keys, `MO(n)`, keys with modifiers such as `LCTL(KC_C)`, and the board's own keys below |
| Lighting | ✅ effect, brightness (4 steps), speed (4 steps), colour |
| Restart into the bootloader | ✅ VIA's bootloader command (then flash with sinowisp) |
| Macros | not yet (SMK has nothing to play them back) |
| Tap and hold keys (`LT`, `MT`), `TG`, `TO` | not yet: only `MO` switches layers, and only from layer 0 |

### The board's own keys

They sit at `QK_KB_0` upwards, in this order, which is the order of `customKeycodes` in the VIA
definition:

| Code | Name | Does |
| --- | --- | --- |
| QK_KB_0 | FX_NEXT | next lighting effect |
| QK_KB_1 | GUI_LOCK | Windows key lock (shown on the W light) |
| QK_KB_2 / 3 | BRI_UP / BRI_DN | brightness |
| QK_KB_4 / 5 | SPD_UP / SPD_DN | effect speed |
| QK_KB_6 / 7 | CLR_FWD / CLR_BAK | colour |
| QK_KB_8 | FX_RST | lighting back to its defaults |
| QK_KB_9 to 12 | FX_SET_0 to 3 | radial, horizontal wave, vertical wave, solid |
| QK_KB_13 | FX_SET_OFF | lighting off |

### Lighting values

On VIA's custom channel (0):

| Id | Value | Range |
| --- | --- | --- |
| 1 | effect | 0 radial, 1 horizontal wave, 2 vertical wave, 3 solid, 4 off |
| 2 | brightness | 0 to 3 |
| 3 | speed | 0 to 3 |
| 4 | colour | hue, saturation (0 to 255 each) |

The solid effect shows the colour; saturation 0 is white. On the animated effects the hue moves
the rainbow round. Values change straight away and are stored when VIA sends its save command
(OpenPeriph does this once you stop changing them).

## How it works

SMK's USB has three endpoints and all are in use, so there is no room for the separate raw HID
interface QMK uses. Instead VIA's 32-byte messages travel as **feature report 8** on the
keyboard's second interface, in a collection with VIA's usage page and usage (FF60, 61):

1. the app sends the message with SET_REPORT (feature, ID 8, 33 bytes with the ID);
2. the firmware answers it in its main loop;
3. the app reads the answer with GET_REPORT. If it asks before the answer is ready, the
   keyboard holds the request (NAKs) until it is.

The keymap lives in RAM and in the chip's 2 KB data flash: one 256-byte sector per layer from
0x400, each with a header and checksum. A layer is written one second after the last change to
it. A layer with nothing valid stored starts from the built-in keymap, so a new keyboard, or one
reset from the app, has the usual layout. Before writing, the firmware checks that the data
flash really is switched in (it must not read the same as the firmware's own code); if it isn't,
nothing is written and changes last until the keyboard is unplugged.

Lighting settings stay in the 24C02 EEPROM, as before. Version 0.2.0 adds a byte to them
(saturation), so the lighting goes back to its defaults once after updating.

The changes are patches 0004 (VIA in SMK) and 0005 (the X77/X78 parts) in
[patches/smk](../patches/smk). `tests/via/run.sh` runs the VIA command handling and the keymap
store on the build machine (CI does this on every push).

## Trying it

1. Build and flash 0.2.0 ([flashing.md](flashing.md)).
2. Check typing still works, then unplug and replug.
3. Open OpenPeriph: the keyboard shows as **CIY X78 (SMK)**. Change a key, wait a couple of
   seconds, unplug and replug, and check it kept the change.
4. If a change does not survive a replug, the data flash is not being written: say so and
   keep using the built-in keymap (nothing else is affected).
