#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$HOME/Applications/MonitorSwitch.app"
PLIST_PATH="$HOME/Library/LaunchAgents/com.monitorswitch.app.plist"

if [[ -f "$PLIST_PATH" ]]; then
  launchctl bootout "gui/$(id -u)" "$PLIST_PATH" 2>/dev/null || true
  rm -f "$PLIST_PATH"
fi

rm -rf "$APP_DIR"
echo "Uninstalled MonitorSwitch"
