#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export XDG_CONFIG_HOME="$tmp/config"
mkdir -p "$tmp/bin" "$XDG_CONFIG_HOME/quickshell/sekaipop" "$XDG_CONFIG_HOME/hypr"
printf '#!/bin/sh\necho "$2 9.9.9"\n' > "$tmp/bin/pacman"
printf '#!/bin/sh\necho 1\n' > "$tmp/bin/vercmp"
chmod +x "$tmp/bin/"*
for p in qs hyprctl hyprlock wpctl pactl nmcli bluetoothctl brightnessctl systemctl blueman-manager pavucontrol nm-connection-editor; do ln -s /bin/true "$tmp/bin/$p"; done
export PATH="$tmp/bin:$PATH"
touch "$XDG_CONFIG_HOME/hypr/original" "$XDG_CONFIG_HOME/quickshell/sekaipop/original"
./install.sh
touch "$XDG_CONFIG_HOME/quickshell/teyvat/custom"
./install.sh
test -f "$XDG_CONFIG_HOME"/teyvatshell/backup.*/teyvat/custom
./uninstall.sh
test ! -e "$XDG_CONFIG_HOME/quickshell/teyvat"
test -f "$XDG_CONFIG_HOME/hypr/original"
test -f "$XDG_CONFIG_HOME/quickshell/sekaipop/original"
mkdir "$XDG_CONFIG_HOME/quickshell/teyvat"
if ./install.sh; then exit 1; fi
