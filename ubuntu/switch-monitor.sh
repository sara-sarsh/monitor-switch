#!/usr/bin/env bash
set -euo pipefail

HDMI_VCP="${HDMI_VCP:-0x0f}"
VGA_VCP="${VGA_VCP:-0x01}"
DISPLAY_ARG=()

if [[ -n "${DISPLAY_NUM:-}" ]]; then
  DISPLAY_ARG=(--display "$DISPLAY_NUM")
fi

case "${1:-}" in
  mac|hdmi)
    ddcutil "${DISPLAY_ARG[@]}" setvcp 60 "$HDMI_VCP"
    ;;
  ubuntu|vga)
    ddcutil "${DISPLAY_ARG[@]}" setvcp 60 "$VGA_VCP"
    ;;
  *)
    echo "Usage: $(basename "$0") <mac|ubuntu>" >&2
    exit 1
    ;;
esac
