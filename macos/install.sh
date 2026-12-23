#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$HOME/Applications/MonitorSwitch.app"
BIN_PATH="$APP_DIR/Contents/MacOS/MonitorSwitch"
PLIST_LABEL="com.monitorswitch.app"
PLIST_PATH="$HOME/Library/LaunchAgents/${PLIST_LABEL}.plist"

MONITOR_NAME="${MONITOR_NAME:-CHY}"
HDMI_VALUE="${HDMI_VALUE:-15}"
VGA_VALUE="${VGA_VALUE:-1}"
BETTERDISPLAY_BIN="${BETTERDISPLAY_BIN:-/Applications/BetterDisplay.app/Contents/MacOS/BetterDisplay}"

mkdir -p "$APP_DIR/Contents/MacOS" "$HOME/Library/LaunchAgents"

swiftc -O -framework Cocoa -framework Carbon \
  "$SCRIPT_DIR/MonitorSwitch.swift" \
  -o "$BIN_PATH"

cat > "$APP_DIR/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleExecutable</key>
	<string>MonitorSwitch</string>
	<key>CFBundleIdentifier</key>
	<string>${PLIST_LABEL}</string>
	<key>CFBundleName</key>
	<string>MonitorSwitch</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0.0</string>
	<key>CFBundleVersion</key>
	<string>1.0.0</string>
	<key>LSUIElement</key>
	<true/>
</dict>
</plist>
EOF

cat > "$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>EnvironmentVariables</key>
	<dict>
		<key>BETTERDISPLAY_BIN</key>
		<string>${BETTERDISPLAY_BIN}</string>
		<key>HDMI_VALUE</key>
		<string>${HDMI_VALUE}</string>
		<key>MONITOR_NAME</key>
		<string>${MONITOR_NAME}</string>
		<key>VGA_VALUE</key>
		<string>${VGA_VALUE}</string>
	</dict>
	<key>KeepAlive</key>
	<dict>
		<key>Crashed</key>
		<true/>
	</dict>
	<key>Label</key>
	<string>${PLIST_LABEL}</string>
	<key>ProgramArguments</key>
	<array>
		<string>${BIN_PATH}</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
	<key>StandardErrorPath</key>
	<string>/tmp/monitorswitch.err</string>
</dict>
</plist>
EOF

plutil -lint "$APP_DIR/Contents/Info.plist" "$PLIST_PATH"

launchctl bootout "gui/$(id -u)" "$PLIST_PATH" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST_PATH"

echo "Installed and started MonitorSwitch at $APP_DIR"
