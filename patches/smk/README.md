# Patches to SMK

`build.sh` applies these, in order, to a copy of the pinned `smk` submodule (official SMK,
github.com/karstx/smk). They are ordinary `git format-patch` files.

| Patch | Why |
| --- | --- |
| 0001-const-code-pointers-for-sdcc-4.6 | SDCC 4.6 (Arch/CachyOS) rejects non-const pointers into code space under `--Werror` (error 357). Makes them const; the firmware is byte-for-byte the same with SDCC 4.5. |
| 0002-build-without-sinowisp | SMK's build requires the `sinowisp` flasher even to make a .hex. Makes it optional, so CI can build. |
| 0003-lock-lights | On the X78, Caps Lock lit the Scroll light and the other way round. Swaps them, and shows the Windows-key lock (Fn+Win) on the third light, which is marked W, instead of Num Lock. |
| 0004-via | VIA (protocol 12) for boards that set the `via` option: messages as feature report 8 on the second interface (no endpoint is free for QMK's raw HID interface), multi-packet EP0 OUT, GET_REPORT, a 4-layer keymap in xdata stored in the on-chip data flash, keys with modifiers, and VIA's bootloader command. See [docs/via.md](../../docs/via.md). |
| 0005-ciy-x77-via | Turns VIA on for the X77/X78: backlight values on VIA's custom channel, board keycodes moved to `QK_KB`, and a colour (hue and saturation) for the solid effect. |
| 0006-p3-only-on-change | Writes P3 (lock lights, which share the port with four backlight PWM outputs) only when a lock light changes, not on every pass of the main loop: the likely cause of a flicker towards white on the solid effect. |
| 0007-usb-strings | USB manufacturer and product strings "CIY" and "X78", in place of SMK's defaults (the maintainer's e-mail address and "SMK Keyboard"). |
| 0008-sdcc46-led-pointer | Works around an SDCC 4.6.0 miscompile in the X77 LED code: the solid effect's blue value was stored through a generic pointer whose memory-type byte the compiler overwrote, so it went to the wrong memory and the LEDs showed stack leftovers (the solid-colour flicker). The colour now goes through an xdata pointer. |
| 0009-via-during-enumeration | Answers VIA while SMK waits for USB enumeration to go quiet, and ends that wait on the first VIA message. An app talking to the keyboard as soon as it appeared kept the wait going and its requests waiting, which held up plugging in (most noticeably on Windows) for up to 4 seconds. |
| 0010-lights-off-when-suspended | Turns the backlight and lock lights off while the USB bus is suspended (the PC is shut down or asleep but still powering the port), and back on when the host wakes the bus. Adds `usb_bus_idle`, set by the suspend interrupt whether or not the keyboard was configured. |

To move to a newer SMK: update the submodule (`git -C smk fetch origin && git -C smk checkout <commit>`),
run `./build.sh`, and if a patch no longer applies, fix it in `.build/smk` and regenerate it
with `git -C .build/smk format-patch`.
