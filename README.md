# monitor-switch

Lightweight toolset to switch monitor input sources (HDMI / VGA) over **DDC/CI** without touching physical monitor buttons.

- **macOS:** Native Swift menu bar utility (`MonitorSwitch.app`) sitting next to Wi-Fi with one-click switching and global hotkeys (`⌃⌥⌘ 1` / `⌃⌥⌘ 2`), powered by [BetterDisplay](https://github.com/waydabber/BetterDisplay) CLI.
- **Ubuntu:** Shell wrapper around `ddcutil` plus an installer that configures `i2c-dev` and matching GNOME keyboard shortcuts.

## Features

- One-click **Mac (HDMI)** / **Ubuntu (VGA)** menu bar switcher on macOS (`display.2` SF Symbol).
- Global hotkeys registered via Carbon (`RegisterEventHotKey`):
  - `⌃⌥⌘ 1` → Switch to Mac (HDMI)
  - `⌃⌥⌘ 2` → Switch to Ubuntu (VGA)
- Auto-starts on macOS login via LaunchAgent (`RunAtLoad=true`) with crash-only restart (`KeepAlive.Crashed=true`), so choosing **Quit MonitorSwitch** cleanly exits.
- Matching Ubuntu CLI helper (`switch-monitor mac|ubuntu`) and GNOME shortcuts (`Ctrl+Alt+Super+1` / `2`).

## macOS Installation

Prerequisites: [BetterDisplay](https://github.com/waydabber/BetterDisplay) installed with DDC/CI enabled, and Xcode Command Line Tools (`swiftc`).

```bash
chmod +x macos/install.sh macos/uninstall.sh
MONITOR_NAME="CHY" HDMI_VALUE="15" VGA_VALUE="1" ./macos/install.sh
```

### How to Open / Relaunch

`MonitorSwitch` starts automatically every time you log in to macOS. If you quit it manually from the menu bar, reopen it using any of these:

- **Spotlight / Alfred:** Search `MonitorSwitch` and press Enter.
- **Finder:** Open `~/Applications/MonitorSwitch.app`.
- **Terminal:** `open ~/Applications/MonitorSwitch.app`

### Uninstall

```bash
./macos/uninstall.sh
```

## Ubuntu Installation

```bash
chmod +x ubuntu/switch-monitor.sh ubuntu/install-ubuntu.sh
./ubuntu/install-ubuntu.sh
```

Switch manually from the terminal at any time:

```bash
switch-monitor mac     # Switch to HDMI
switch-monitor ubuntu  # Switch to VGA
```

## Configuration (Environment Variables)

| Variable | Side | Default | Description |
| --- | --- | --- | --- |
| `MONITOR_NAME` | macOS | `CHY` | Display name shown in BetterDisplay |
| `HDMI_VALUE` | macOS | `15` | Decimal VCP `0x60` value written for HDMI |
| `VGA_VALUE` | macOS | `1` | Decimal VCP `0x60` value written for VGA |
| `BETTERDISPLAY_BIN` | macOS | `/Applications/BetterDisplay.app/Contents/MacOS/BetterDisplay` | Path to BetterDisplay binary |
| `HDMI_VCP` | Ubuntu | `0x0f` | Hex/dec VCP `0x60` value for HDMI |
| `VGA_VCP` | Ubuntu | `0x01` | Hex/dec VCP `0x60` value for VGA |
| `DISPLAY_NUM` | Ubuntu | *(auto)* | Optional `--display` index passed to `ddcutil` |

## Realtek (`RTK`) VCP `0x60` Firmware Quirk

Some generic/Realtek-based monitors report swapped or shifted MCCS input values for VCP `0x60`. For example, on the `CHY` monitor used with this project:

- Writing `17` (`0x11`, standard HDMI 1) briefly selects `15` (DP 1) and bounces back to `1` (VGA 1).
- Writing **`15` (`0x0f`)** reliably switches to **HDMI 1**, after which the monitor reports **`17` (`0x11`)**.
- Writing **`1` (`0x01`)** switches to **VGA 1** and reports **`1`**.

Check your own monitor's accepted values with:

- macOS: `/Applications/BetterDisplay.app/Contents/MacOS/BetterDisplay get -name=CHY -ddcCapabilities`
- Ubuntu: `ddcutil capabilities | grep -A 10 "Feature: 60"`
