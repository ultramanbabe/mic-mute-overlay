#!/usr/bin/env bash
# Remove the mic-mute overlay: stops/disables the service and deletes the files.
set -euo pipefail

CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN="$HOME/.local/bin"
UNITS="$CFG/systemd/user"

systemctl --user disable --now mic-mute-overlay.service 2>/dev/null || true
pkill -f 'mic-mute-overlay/overlay.qml' 2>/dev/null || true

rm -f "$UNITS/mic-mute-overlay.service"
rm -f "$BIN/mic-mute-watcher"
rm -f "$CFG/mic-mute-overlay/overlay.qml"
rmdir "$CFG/mic-mute-overlay" 2>/dev/null || true

systemctl --user daemon-reload
echo "Removed. (Any KDE hotkey you bound to 'Microphone Mute' is left untouched.)"
