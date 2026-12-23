#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_BIN="$HOME/.local/bin/switch-monitor"

echo "Installing ddcutil..."
sudo apt-get update
sudo apt-get install -y ddcutil

echo "Enabling i2c-dev kernel module..."
sudo modprobe i2c-dev
echo "i2c-dev" | sudo tee /etc/modules-load.d/i2c-dev.conf >/dev/null

if getent group i2c >/dev/null 2>&1; then
  sudo usermod -aG i2c "$USER"
fi

mkdir -p "$HOME/.local/bin"
cp "$SCRIPT_DIR/switch-monitor.sh" "$TARGET_BIN"
chmod +x "$TARGET_BIN"

if command -v gsettings >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  BASE="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"
  MAC_PATH="${BASE}/monitor-switch-mac/"
  UBUNTU_PATH="${BASE}/monitor-switch-ubuntu/"

  CURRENT="$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)"
  UPDATED="$(python3 - "$CURRENT" "$MAC_PATH" "$UBUNTU_PATH" <<'PY'
import ast, sys
raw, mac_p, ubu_p = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    items = ast.literal_eval(raw.replace("@as ", ""))
except Exception:
    items = []
for p in (mac_p, ubu_p):
    if p not in items:
        items.append(p)
print("[" + ", ".join(f"'{p}'" for p in items) + "]")
PY
)"
  gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$UPDATED"

  SCHEMA="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding"
  gsettings set "${SCHEMA}:${MAC_PATH}" name "Monitor - Mac (HDMI)"
  gsettings set "${SCHEMA}:${MAC_PATH}" command "$TARGET_BIN mac"
  gsettings set "${SCHEMA}:${MAC_PATH}" binding "<Control><Alt><Super>1"

  gsettings set "${SCHEMA}:${UBUNTU_PATH}" name "Monitor - Ubuntu (VGA)"
  gsettings set "${SCHEMA}:${UBUNTU_PATH}" command "$TARGET_BIN ubuntu"
  gsettings set "${SCHEMA}:${UBUNTU_PATH}" binding "<Control><Alt><Super>2"

  echo "Configured GNOME shortcuts: Ctrl+Alt+Super+1 (Mac) and Ctrl+Alt+Super+2 (Ubuntu)"
fi

echo "Done. Log out and back in once if i2c group membership was just added."
echo "Test detection with: ddcutil detect"
