#!/usr/bin/env bash
# Install the mic-mute overlay: copies files into place, then enables and
# starts the systemd --user service. Safe to re-run (idempotent).
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN="$HOME/.local/bin"
UNITS="$CFG/systemd/user"

echo "==> Checking dependencies"
missing=()
for cmd in qml6 pactl wpctl pw-play; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
# layer-shell-qt provides the org.kde.layershell QML module; warn if absent.
if ! qml6 -e 'import org.kde.layershell as L; QtObject {}' >/dev/null 2>&1; then
    echo "   ! org.kde.layershell QML module not found — install 'layer-shell-qt'"
fi
if [ ${#missing[@]} -gt 0 ]; then
    echo "   ! Missing commands: ${missing[*]}"
    echo "     (qml6 -> qt6-declarative, pactl/pw-play -> pipewire-pulse/pipewire,"
    echo "      wpctl -> wireplumber)"
fi
# Optional: used to work out which monitor the pill belongs on. Without them the
# overlay still works, it just lands on whatever output the compositor picks.
for cmd in kscreen-doctor jq; do
    command -v "$cmd" >/dev/null 2>&1 || \
        echo "   ~ '$cmd' not found — overlay can't follow the primary monitor"
done

echo "==> Installing files"
install -Dm644 "$SRC/overlay.qml"             "$CFG/mic-mute-overlay/overlay.qml"
install -Dm755 "$SRC/mic-mute-watcher"        "$BIN/mic-mute-watcher"
install -Dm644 "$SRC/mic-mute-overlay.service" "$UNITS/mic-mute-overlay.service"

echo "==> Enabling service"
systemctl --user daemon-reload
systemctl --user enable --now mic-mute-overlay.service
systemctl --user restart mic-mute-overlay.service

echo
echo "Done. Service status:"
systemctl --user --no-pager status mic-mute-overlay.service | head -4 || true
echo
echo "Optional hotkey (KDE Plasma): bind 'Microphone Mute' under"
echo "System Settings > Shortcuts > Audio Volume (the kmix 'mic_mute' action)."
echo "The watcher reacts to ANY mute source, so the applet and apps work too."
