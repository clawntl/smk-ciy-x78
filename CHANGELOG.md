# Changelog

Write changes under **Unreleased** as you make them. Releasing turns that heading into the new
version, and the section becomes the release notes on GitHub.

## Unreleased

## v0.2.3 (2026-11-27)

- The keyboard calls itself "CIY X78" over USB (it said "contact@carlossless.io SMK Keyboard",
  SMK's defaults).

## v0.2.2 (2026-11-27)

- Should fix a flicker towards white on the solid effect (the lock-light port, which shares pins with
  the backlight's PWM, is now only written when a lock light changes).

## v0.2.1 (2026-11-27)

- First release, for the CIY X78 (UK ISO), built on SMK.
- Every key, the media keys on Fn, the lock lights (Caps, Scroll and the Windows-key lock) and
  the backlight effects work as on CIY's firmware.
- VIA: the keymap on four layers and the backlight (effect, brightness, speed, colour) can be
  changed from [OpenPeriph](https://github.com/clawntl/openperiph) while plugged in, and are kept
  in the keyboard. The solid effect can be any colour.
- OpenPeriph can update the keyboard to a new release of this firmware (its Device page).
