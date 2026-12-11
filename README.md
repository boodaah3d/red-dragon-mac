# Redragon M811 Pro Battery

A small macOS menu bar utility for the Redragon M811 Pro. It reads the battery
percentage through the mouse's 2.4 GHz receiver every 60 seconds. No button or
lighting controls, account, or network connection are needed.

## Build and run

Requires macOS 13 or later and Xcode command line tools.

```sh
sh build-app.sh
open 'dist/Redragon Battery.app'
```

The app appears only in the menu bar. Click it to refresh or quit. It does not
start automatically at login. To do that, add the app in System Settings >
General > Login Items.

macOS may require **Input Monitoring** access because the receiver exposes its
battery report through a keyboard HID interface. If the menu bar says `Allow`,
click the app and choose **Open Input Monitoring Settings…**, then enable
**Redragon Battery** in System Settings > Privacy & Security > Input Monitoring.
Quit and reopen the app afterward if Refresh does not update the reading.
This local build uses an ad hoc signature. If you replace the app with a rebuilt
version, macOS may keep the old Input Monitoring grant but reject the new
binary. Remove the old Redragon Battery entry in that settings pane, add the
current app from Applications, and enable it again.

When the mouse is connected by USB, the menu bar shows `USB`. Redragon's wired
report includes a connection flag but does not provide a trustworthy charge
percentage. When the receiver is disconnected or cannot return a valid reading,
the menu bar shows a dash. The app never guesses a percentage.

To check the current reading in Terminal without opening the app:

```sh
.build/release/RedragonBattery --once
```

To run the tests (no mouse needed). The plugin path is needed only when
building with the Command Line Tools rather than full Xcode:

```sh
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

The query protocol was identified in Redragon's M811RGB-PRO Windows utility and
confirmed with a connected M811 Pro: feature report `05 90 00 00 00 00 00 00`
returns `05 90 11 XX ...` in wireless mode, where `XX` is the percentage.
The wired response uses `10` in place of `11`; its following byte is not treated
as a percentage.
