# TeyvatShell

A Quickshell desktop for Arch Linux and Hyprland. The bar opens a phone with a home screen and nine tools. Each connected output has its own bar and wallpaper surface. Only the selected output takes keyboard focus when the phone opens.

**Validation status** – Qt 6.12.1 rendered the bar, phone and widget cards offscreen with test inputs. The Linux backend was exercised separately. No live Arch, Quickshell, Hyprland, D-Bus or Hyprlock session was available for end-to-end testing. Treat this as a release candidate. Keep your existing desktop launch command and lock binding until you have tested the replacement.

## Install

Use an up-to-date Arch installation with a functioning Hyprland session. Run as your desktop user. The optional package step uses sudo. Review any pacman conflict prompts, especially if you use another audio stack. Avoid partial upgrades.

```bash
cd TeyvatShell
bash install.sh --check
# To install missing packages and deploy the shell
bash install.sh --deps
# With dependencies already installed, use bash install.sh instead
qs -c teyvat
```

Launch in a terminal first. Stop any other notification server and conflicting panel or wallpaper process for the test session. Choose when to stop SekaiPop yourself. No Hyprland config, keybinding, autostart, service state or SekaiPop file is changed by the installer. It refuses to overwrite an unmanaged target. It deploys to $XDG_CONFIG_HOME/quickshell/teyvat (default ~/.config/quickshell/teyvat). Keep this source folder for maintenance.

The package list in deps.sh is used by both checks and installation. Minimum targets are Quickshell 0.2.1, Qt 6.12.1 and Python 3.11. All five Qt packages must share the same upstream version. Different Arch package releases such as 6.12.1-1 and 6.12.1-2 are compatible with this check. For older or mixed versions run `sudo pacman -Syu` and restart the session before reinstalling. The checker uses pacman versions, executable checks and qs --version. A passing check cannot establish ABI compatibility or prove that session services are running.

| Function | Arch packages |
|---|---|
| Shell and graphics | quickshell, qt6-base, qt6-declarative, qt6-imageformats, qt6-svg, qt6-wayland, hyprland |
| Fonts | noto-fonts, noto-fonts-extra, noto-fonts-emoji, ttf-dejavu |
| Helper, power, lock | python, systemd, hyprlock |
| Sound and stream events | pipewire, pipewire-pulse, wireplumber, libpulse, pavucontrol |
| Networking | networkmanager, nm-connection-editor |
| Bluetooth | bluez, bluez-utils, blueman |
| Backlight | brightnessctl |

Standard Arch base tools, Bash, pacman, a user D-Bus session and a working polkit agent are assumed. Optional extras include sudo for --deps, nvidia-utils for nvidia-smi on compatible systems, libnotify for notify-send, unzip for extraction and pyside6 for Qt tests. Use an MPRIS-capable music player. No downloaded game assets, external theme server or AUR helper is required.

## Daily use

- Click the regional emblem or bottom clock to raise the phone. The bottom handle returns home and closes the phone from home. Choose Apps to search. Type a name, use the arrow keys and press Enter. Escape or a click on the dimmed background closes the phone.
- The seven colored symbols switch workspaces 1 through 7. Dim symbols indicate absent workspaces. Additional active IDs appear as numbers. The bar hides lower-priority controls at narrow logical widths. All pages remain accessible from the phone.
- Control exposes radio toggles, connection profiles, pairing, mixer, mute, microphone, volume and backlight. NetworkManager, BlueZ and the PipeWire user services must already be running. Use your existing network applet or nmtui to join new networks if needed.
- Journal keeps up to 80 active notifications in memory. Positive expiry requests and transient alerts expire. Do not disturb suppresses notification banners. Sound and brightness changes still display an OSD. Media follows the playing MPRIS client, falling back to the first client.
- Use the clock for Calendar. The month name resets to today. Wallpapers scans the top level of ~/Pictures/Wallpapers for PNG, JPEG and WebP files on entry. Choose an image to apply it to every output. Release background removes TeyvatShell's wallpaper surface.
- Power requires a second click for session changes except Lock. Lock runs Hyprlock with lock.conf. Test unlocking on every monitor before relying on it. Suspend calls systemctl directly. **Suspend does not itself lock the session.** Configure your own before-sleep lock policy in Hypridle or lock manually first.
- Settings changes the theme immediately. The constellation geometry, regional symbol, gradients, text accents and selected controls share one palette. Hyprlock uses a separate fixed navy and gold style.

### Switching shells

Open **Home → Switch desktop** or **Settings → Switch desktop**. The chooser also runs independently from a terminal in Hyprland, even with no other shell running.

```bash
qs -p "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/teyvat/Switcher.qml"
```

For access from all three modes you can optionally add this binding to your active Hyprland Lua config. Check for shortcut conflicts first.

```lua
hl.bind("SUPER + SHIFT + F12", hl.dsp.exec_cmd("qs -p " .. (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/quickshell/teyvat/Switcher.qml"))
```

TeyvatShell and SekaiPop both run on Hyprland. **Hyprland only** stops these two shells on the current display. Windows and compositor settings stay in place. Keep a working terminal shortcut. This does not change autostart, stop external services, or replace a Hyprland profile. A supervisor configured to restart a shell can bring it back. SekaiPop must already exist in quickshell/sekaipop. Each switch checks the config first and targets matching Quickshell instance IDs. If the new process exits during the initial check the helper attempts to restart the previous shell. Later crashes are outside this check. See $XDG_RUNTIME_DIR/teyvat-switch.log. The switcher cannot repair a Quickshell build mismatch.

### Widgets

Select **Home → Widgets** on the output you want to configure. The clock starts enabled. Toggle the calendar, media controls, system readings, notes or photo. Choose **Move and resize widgets**, drag a card by its background and use −, + or ×. Click **Finish editing** at the bottom. Reset restores the default layout on just this output. Positions are relative to the available space. The layout is stored under `layouts` by output name. Notes and the selected photo are shared across outputs. Use **Save note** to persist text in plain JSON under `memo` and choose a gallery image for `photo`. A fullscreen or tiled application can cover desktop widgets.

### IPC and optional integration

Run these in a terminal, or use them as commands in your own Hyprland bindings. The installer intentionally leaves startup manual.

```bash
qs -c teyvat ipc call teyvat open Apps
qs -c teyvat ipc call teyvat open Control
qs -c teyvat ipc call teyvat close
qs -c teyvat ipc call teyvat lock
```

Open toggles the named page on the focused output. Names are case-sensitive. Use Home, Widgets, Apps, Control, Journal, Media, Calendar, Wallpapers, Settings or Power. For autostart use the command `qs -c teyvat` in your chosen session launcher after testing.

### Configuration

The helper saves $XDG_CONFIG_HOME/teyvatshell/preferences.json atomically on changes and retains the first existing copy as preferences.previous. Stop the shell before manual edits. Missing keys take defaults.

```json
{"region":0,"opacity":94,"motion":true,"dnd":false,"wallpaper":"","compact":false}
```

Regions 0–7 correspond to Mondstadt, Liyue, Inazuma, Sumeru, Fontaine, Natlan, Snezhnaya and Nod-Krai. Opacity is 70–100. Wallpaper is an absolute file URI or the empty string. Motion controls page fades. Compact changes bar height. Set TEYVAT_WALLS to an absolute directory before starting to change the gallery. Set TEYVAT_NVIDIA=1 to enable an nvidia-smi fallback when DRM busy counters are missing. This may wake a sleeping GPU.

## Structure and design

| File | Responsibility |
|---|---|
| teyvat/shell.qml | Screen variants, layer surfaces, focus, toast and wallpaper |
| teyvat/Hub.qml | Shared state, IPC, desktop entries, clock, MPRIS and notifications |
| teyvat/TeyvatPalette.qml | Regional tokens and motifs |
| teyvat/Bar.qml, Chip.qml | Adaptive navigation and reusable buttons |
| teyvat/Switcher.qml, switch.py | Standalone session chooser and guarded switch helper |
| teyvat/DesktopCards.qml | Draggable, resizable desktop cards |
| teyvat/Phone.qml, DrawerPane.qml | Lazy page components, search, calendar and settings |
| teyvat/backend.py | Async command allowlist, metrics and preference storage |
| teyvat/lock.conf | Hyprlock appearance |
| deps.sh, install.sh, uninstall.sh | Package checks and reversible deployment |
| tests/ | Qt rendering, service, installer and session checks |

The helper exchanges newline-delimited JSON over private process pipes. Requests use [operation, value]. Responses contain changed fields. Audio follows pactl events with an eight-second reconnect fallback. Backlight reads sysfs every 600 ms. CPU and memory use /proc every four seconds, with hwmon CPU or ACPI temperatures, DRM GPU busy counters and power_supply batteries when available. Radio status refreshes every 15 seconds and after actions. Missing readings show a dash. The gallery loads on demand. No shell command string is evaluated from user text.

## Testing and troubleshooting

```bash
python tests/backend.py
python tests/switch.py
python tests/ui.py
bash tests/install.sh
# With the installed shell already running in Hyprland
bash tests/live.sh
```

The switch test simulates Quickshell instance discovery, stopping, startup and rollback. The installer test uses temporary directories and simulated package commands. The Qt test supplies isolated fixture data and checks renderability and warnings. The live script opens each page for visual inspection and sends a test notification if possible. It does not activate power actions or test authentication. Check the following manually before enabling autostart.

1. Read the foreground log while launching apps, switching outputs and unplugging a monitor. Verify workspace focus, fractional scaling and Escape.
2. Change regional settings and a wallpaper, restart and verify persistence. Test volume keys, microphone, brightness, pairing and network changes with available devices.
3. Check album art, playback, notification dismissal and DND. Test lock and unlock separately while you have local access.

| Symptom | Check |
|---|---|
| Import or symbol error | Compare qs --version with pacman -Q quickshell qt6-base qt6-declarative. Fully update Arch and rebuild any locally built Quickshell against the installed Qt. |
| No alerts | Check ownership of org.freedesktop.Notifications with busctl --user status org.freedesktop.Notifications. Run only one notification daemon. |
| No sound or OSD | Check wpctl status and pactl info. Check the user services for WirePlumber and pipewire-pulse. |
| Disabled radios or denied operations | Check nmcli general status, bluetoothctl show and the session polkit agent. |
| Missing sensor | Check /sys/class/hwmon, /sys/class/backlight and /sys/class/drm. External DDC monitors and Intel-specific GPU performance counters are outside this backend. |
| Wallpaper hidden | Stop competing background layers, check file permissions and reopen Wallpapers. |
| Settings unavailable | Look for Bridge stopped or Teyvat messages in the foreground log. Verify Python and the configuration directory permissions. Invalid JSON is logged and falls back to defaults. |
| Lock fails | Run hyprlock -c ~/.config/quickshell/teyvat/lock.conf in a terminal and inspect its output. Retain your known-working lock command. |

## Upgrades and removal

Stop the foreground instance with Ctrl+C. Rerun bash install.sh from the new source folder. The installer keeps the previous managed folder and existing preferences in a unique backup.* directory under $XDG_CONFIG_HOME/teyvatshell. To remove, stop the shell and run bash uninstall.sh. It moves the managed folder to removed.* and keeps preferences and packages. To roll back, uninstall the current version and copy the desired backup's teyvat folder back into $XDG_CONFIG_HOME/quickshell. Restore the corresponding preferences.json if needed.

## Attribution and scope

[Blapples/SekaiPop](https://github.com/Blapples/SekaiPop) is the primary architectural reference, distributed under GPL-3.0. Reviewed its README, LICENSE, install.sh, sekaipop/shell.qml, services/SettingsService.qml and modules/sekai/quickPanel/QuickPanel.qml. Its screen variants, service ownership of preferences, IPC routes and shared animated phone informed this design. TeyvatShell uses an original sliding phone, a wider settings view and a per-output widget editor. It omits the original 3D rotation, plugin system, EQ and shader pipeline. No upstream implementation files or artwork were vendored.

TeyvatShell is distributed under GPL-3.0-only. See LICENSE. Genshin Impact and its regional names belong to their respective owners. This unofficial fan project has no affiliation with HoYoverse.

API references include [Quickshell](https://quickshell.org/docs/), [Hyprland](https://wiki.hypr.land/) and [Hyprlock](https://wiki.hypr.land/Hypr-Ecosystem/hyprlock/).
