# Backing up, flashing and going back

Everything here is done over USB with [sinowisp](https://github.com/karstx/sinowisp), through
the update mode (ISP bootloader) that's already on the keyboard. No soldering is needed until you
install SMK's own bootloader (see the end).

Commands are for Arch / CachyOS. Everything installs into your home folder or from the official
repositories.

## 0. Tools

```fish
sudo pacman -Syu
sudo pacman -S --needed rust git sdcc meson ninja python
cargo install sinowisp --locked
```

`sudo` is needed for sinowisp: in update mode the keyboard shows up as a different USB device
(0603:1020), which ordinary users can't open. Close OpenPeriph first; it talks to the keyboard
every few seconds.

## 1. Back up CIY's firmware (once, before anything else)

```fish
sudo ~/.cargo/bin/sinowisp read -d ciy-x77 -s full ciy-x78-stock-full.hex
```

That reads the whole 64 KB chip: CIY's firmware and its bootloader. Keep the file safe (two
places), and **never commit it**: it's CIY's firmware (`.gitignore` keeps `*.hex` out).

The keyboard stays in update mode afterwards: unplug it and plug it back in.

## 2. Check the bootloader is the one sinowisp knows

sinowisp undoes a scrambling step that's specific to the bootloader version. Its `ciy-x77`
profile is for the bootloader with MD5 `571ea8b315654c39046e4cc3b1e43777`:

```fish
sudo ~/.cargo/bin/sinowisp read -d ciy-x77 -s bootloader ciy-x78-stock-bootloader.hex
```

**Only go on if the MD5 it prints is `571ea8b315654c39046e4cc3b1e43777`.** If not, writing over
USB with this profile would scramble the firmware: stop and open an issue with the MD5.

## 3. Build

```fish
git clone --recurse-submodules https://github.com/clawntl/smk-ciy-x78
cd smk-ciy-x78
./build.sh
```

That gives `out/smk-ciy-x78-iso.hex`. (Or download it from the latest successful run in the
Actions tab.)

## 4. Flash

```fish
sudo ~/.cargo/bin/sinowisp write -d ciy-x77 --force out/smk-ciy-x78-iso.hex
```

`--force` skips one question: SMK is smaller than the 60 KB firmware area, so sinowisp fills
the rest with zeros (SMK's own flash target does the same). sinowisp then reads everything back
and checks it before switching the firmware on.

Unplug and replug the keyboard. Check every key (including `#` next to Enter and `\` next to
Left Shift) and the lighting: Fn+F9 next effect, Fn+1…5 pick one, Fn+PgUp/PgDn brightness.

## Updating

Once SMK is on the keyboard, [OpenPeriph](https://github.com/clawntl/openperiph) offers new
releases of this firmware on the keyboard's Device page. It switches the keyboard into update
mode, checks the bootloader is the one above (MD5 `571ea8b3…`, and stops before erasing anything
if it isn't), writes, reads back and checks, and only then lets the new firmware start. When it
says so, unplug the keyboard and plug it back in: this bootloader doesn't restart the keyboard
by itself. Your VIA keymap is kept (it's in the data flash, which updates don't touch), and so is
the lighting.

"More options → Flash a .hex file…" on the same page writes a build of your own, such as
`out/smk-ciy-x78-iso.hex`. sinowisp, as in step 4, still works too.

Releases are made from the Actions tab (Release → Run workflow): it raises `VERSION`, which VIA
reports as the firmware version, and publishes `smk-ciy-x78-iso.hex` with the notes from
[CHANGELOG.md](../CHANGELOG.md).

## Going back to CIY's firmware

```fish
sudo ~/.cargo/bin/sinowisp write -d ciy-x77 ciy-x78-stock-full.hex
```

This writes the firmware part only; the bootloader is never touched over USB.

From 0.2.0, SMK keeps your VIA keymap in the upper half of the chip's 2 KB data flash, which a
firmware write doesn't clear. CIY's firmware keeps its settings in the 24C02 EEPROM as far as we
know, but if its lighting or keys act oddly after going back, use the reset in CIY's app.

SMK lets sinowisp switch it into update mode, just like CIY's firmware does. If a build ever
doesn't start (no keyboard at all), CIY's bootloader has **no key combination** to get into
update mode, so the way back is the Arduino Nano below.

## SMK's bootloader (Arduino Nano)

SMK has its own bootloader: hold **S + M + K** while plugging the keyboard in to get into
update mode, whatever the firmware is doing. It has to be installed once over the chip's
programming pins (ICP), with an Arduino Nano running
[sinodude-serial](https://github.com/karstx/sinodude/tree/main/firmware):

- Nano D2 → TDO, D3 → TMS, D4 → TDI, D5 → TCK, GND → GND, on the 6-pad header next to the chip.
- The keyboard's power (VDD pad) must be switched by the Nano: a **P-channel MOSFET** with a
  **10 kΩ** resistor, gate on D6 (see sinodude-serial's README for the circuit). sinodude
  power-cycles the chip to put it into programming mode.

This part is written up in detail once it's done on this keyboard.
