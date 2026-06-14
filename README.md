# mic-mute-overlay

A TV-style blinking **MIC MUTED** overlay for KDE Plasma 6 (Wayland), with
sound feedback on toggle. Whenever your default audio source (e.g. a Fifine
K669) is muted, a red pill blinks at the top-center of the primary monitor —
floating above everything, including fullscreen games — and a short cue plays.

It stays in sync with **any** mute source: a global hotkey, the Plasma volume
applet, or an app muting the source. Mute happens upstream of effects chains
(e.g. EasyEffects), so every app goes silent.

## How it works

| File | Installed to | Role |
|------|--------------|------|
| `overlay.qml` | `~/.config/mic-mute-overlay/overlay.qml` | The layer-shell overlay window (red blinking pill). |
| `mic-mute-watcher` | `~/.local/bin/mic-mute-watcher` | Watches `pactl subscribe`; shows/hides the overlay and plays cues on mute↔unmute transitions. |
| `mic-mute-overlay.service` | `~/.config/systemd/user/mic-mute-overlay.service` | systemd **user** service that runs the watcher at login. |

The watcher checks `wpctl get-volume @DEFAULT_SOURCE@` on each PipeWire
source/server event, launches/kills the `qml6` overlay accordingly, and plays a
cue (to the default **output**, so it's audible even while the mic is muted)
only on a genuine state change — never on the startup sync.

## Requirements

- KDE Plasma 6 on **Wayland**
- `qt6-declarative` (`qml6`)
- `layer-shell-qt` (provides the `org.kde.layershell` QML module)
- `pipewire` + `pipewire-pulse` (`pactl`, `pw-play`) and `wireplumber` (`wpctl`)

## Install

```sh
./install.sh
```

Then bind a hotkey (optional): **System Settings → Shortcuts → Audio Volume →
"Microphone Mute"** (the `mic_mute` action). Any binding works; the watcher
reacts to all mute sources regardless.

## Uninstall

```sh
./uninstall.sh
```

## Customizing

- **Look / position / text / blink speed** — edit `overlay.qml` (colors,
  `anchors.topMargin`, `MIC MUTED` text, the `SequentialAnimation` durations).
- **Sound cues** — edit `SOUND_MUTE` / `SOUND_UNMUTE` near the top of
  `mic-mute-watcher`. Audition the system sounds with, e.g.:
  ```sh
  for f in /usr/share/sounds/ocean/stereo/*.oga; do echo "$f"; pw-play "$f"; sleep 1; done
  ```

After editing, reload: `systemctl --user restart mic-mute-overlay.service`.

## Notes

- **Single monitor by design.** A layer-shell surface is pinned to the output
  it's first committed on, so the overlay maps to the primary monitor only.
- If the overlay ever doesn't appear over a fullscreen game, the cause would be
  KWin direct scanout; disable it per-game via a Window Rule, or globally with
  `KWIN_DRM_NO_DIRECT_SCANOUT=1` in `~/.config/environment.d/` (then relog).
