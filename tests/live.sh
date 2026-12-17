#!/usr/bin/env bash
set -euo pipefail
: "${HYPRLAND_INSTANCE_SIGNATURE:?Run inside a Hyprland session}"
hyprctl monitors
qs -c teyvat ipc call teyvat close
trap 'qs -c teyvat ipc call teyvat close' EXIT
for page in Home Widgets Apps Control Media Calendar Settings Wallpapers Journal Power; do
    echo "$page"
    qs -c teyvat ipc call teyvat open "$page"
    sleep 2
done
if command -v notify-send >/dev/null; then notify-send 'TeyvatShell' 'Notification transport check'; fi
