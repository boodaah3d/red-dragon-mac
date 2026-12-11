# Redragon M811 Pro battery utility handoff

## Goal and current status

This project provides a small macOS menu bar readout for the Redragon M811 Pro mouse battery. The user wants only a charge indicator, not button, DPI, or lighting controls. The Swift app was built and previously verified with a live wireless percentage on the user's Mac mini M4. That past result does not establish its current device or permission state.

The Omarchy Quattro version is being developed in a separate repository. This repository is for the macOS utility; any Linux notes below are background context only.

## Project map

- `Sources/RedragonBattery/BatteryReader.swift`: device matching, feature report request, and battery states. `BatteryReader.state(from:)` holds the hardware-free response validation and interpretation.
- `Sources/RedragonBattery/main.swift`: `--once` output and app startup.
- `Sources/RedragonBattery/AppDelegate.swift`: the AppKit menu bar UI; refreshes every 60 seconds.
- `Tests/RedragonBatteryTests/`: Swift Testing tests for response interpretation (see README for the `swift test` command).
- `Package.swift`: Swift package definition; macOS 13 minimum.
- `build-app.sh`: release build, app bundle creation, and ad hoc signing.
- `README.md`: macOS usage and permission instructions.
- `dist/` and `.build/`: generated artifacts, not source.

This directory is an initialized Git repository on `main`, with `origin` set to `https://github.com/boodaah3d/red-dragon-mac.git`. No commit has been created or pushed yet.

## Confirmed device protocol

The M811 Pro exposes SINO WEALTH HID devices with vendor ID `0x258a`. The wired mouse has product ID `0x002e`; the 2.4 GHz receiver has product ID `0x002f`. On macOS, the relevant HID device is the keyboard interface with primary usage page `1` and usage `6`.

Send eight bytes as HID **feature report ID `0x05`**:

```text
05 90 00 00 00 00 00 00
```

After about 50 ms, read an eight-byte feature report with the same ID. Validate report ID `05` and marker `90` before interpreting the response:

- `05 90 11 XX ...` from the receiver: `XX` is the wireless charge percentage, valid from 0 through 100.
- `05 90 10 ...` from the wired device: USB/wired state. The following byte is **not** a reliable percentage.
- Any missing, malformed, or out-of-range response: unavailable. Do not guess a percentage.

If both devices answer, the wired state takes precedence because the receiver can retain a stale wireless reading while USB is connected. The request was derived from Redragon's Windows utility and confirmed with the user's device. See `BatteryReader.swift` for the working macOS implementation.

## macOS behavior and verification

Build with `sh build-app.sh`. Probe with `.build/release/RedragonBattery --once`; open `dist/Redragon Battery.app` for the menu bar UI. The previously installed copy is at `/Applications/Redragon Battery.app`, but verify that it still exists and matches the current build before relying on it.

The menu bar displays the mouse icon plus a percentage, `USB`, `Allow`, or a dash. Its icon is drawn one point higher to align visually with adjacent menu bar items. The menu offers Refresh, Quit, and an Input Monitoring settings shortcut when needed.

macOS may require Input Monitoring because the report is on a keyboard HID interface. Ad hoc signing can cause a rebuilt app to lose effective permission even when an old grant remains visible. If a future rebuild stops reading the mouse, check the current grant and app identity first. Do not reset system permission state without user approval.

## Related Omarchy Quattro project

The Linux utility belongs to a different repository. These protocol and integration notes may help an agent working there:

1. Inspect the installed Omarchy version, the active shell/bar, the existing `~/.config/omarchy/shell.json`, and the connected mouse's actual HID nodes and interface descriptors. Preserve existing user configuration.
2. Use a small local CLI that finds the matching VID/PID/interface dynamically and sends/reads the report through Linux `hidraw` (`HIDIOCSFEATURE` and `HIDIOCGFEATURE`). The first byte of each buffer is the report ID. Do not hard-code `/dev/hidrawN`.
3. Show the percentage only for a validated wireless response. Show a clear USB state for wired mode and an unavailable state for missing/invalid data. Keep the UI to a small icon or text readout; poll about every 60 seconds.
4. For Quattro's Quickshell-based bar, prefer a `type: "command"` widget in the existing `bar.layout.<section>` of `~/.config/omarchy/shell.json`, with an `exec` command and `interval`. Check the installed shell's exact command-widget format before editing. Do not replace `shell.json` with a partial file or assume Waybar is active.
5. Grant access only to the needed HID device through an appropriately scoped rule/group if necessary. Avoid a root service or broad device permissions. Verify the command with the mouse attached, then verify the bar displays the same state.

No Linux hardware, permission rule, or bar change has been tested in this macOS project. Do not add the Quattro implementation here unless the user explicitly changes the scope.

## Working preferences

Keep the scope to the battery indicator and preserve the existing architecture. Do not commit, push, reset persistent permissions, or delete existing work without the user's authorization. Report actual checks separately from unverified assumptions.
