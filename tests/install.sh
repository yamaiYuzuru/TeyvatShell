#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export XDG_CONFIG_HOME="$tmp/config"
mkdir -p "$tmp/bin" "$XDG_CONFIG_HOME/quickshell/sekaipop" "$XDG_CONFIG_HOME/hypr"
cat > "$tmp/bin/pacman" <<'MOCK'
#!/bin/sh
case "$2" in
    qt6-base) echo "$2 ${QT_TEST_VERSION:-6.12.1}-2" ;;
    qt6-wayland) echo "$2 ${WAYLAND_TEST_VERSION:-${QT_TEST_VERSION:-6.12.1}}-1" ;;
    qt6-*) echo "$2 ${QT_TEST_VERSION:-6.12.1}-1" ;;
    *) echo "$2 9.9.9" ;;
esac
MOCK
cat > "$tmp/bin/vercmp" <<'MOCK'
#!/bin/bash
if [[ $1 == "$2" ]]; then echo 0
elif [[ $(printf '%s\n' "$1" "$2" | sort -V | head -1) == "$1" ]]; then echo -1
else echo 1
fi
MOCK
chmod +x "$tmp/bin/"*
for p in qs hyprctl hyprlock wpctl pactl nmcli bluetoothctl brightnessctl systemctl blueman-manager pavucontrol nm-connection-editor; do ln -s /bin/true "$tmp/bin/$p"; done
export PATH="$tmp/bin:$PATH"
if QT_TEST_VERSION=6.12.0 ./install.sh --check >"$tmp/log" 2>&1; then exit 1; fi
grep -q 'requires 6.12.1' "$tmp/log"
if WAYLAND_TEST_VERSION=6.12.2 ./install.sh --check >"$tmp/log" 2>&1; then exit 1; fi
grep -q 'Mixed Qt versions' "$tmp/log"
QT_TEST_VERSION=6.12.2 ./install.sh --check
touch "$XDG_CONFIG_HOME/hypr/original" "$XDG_CONFIG_HOME/quickshell/sekaipop/original"
./install.sh
test -f "$XDG_CONFIG_HOME/quickshell/teyvat/switch.py"
test -f "$XDG_CONFIG_HOME/quickshell/teyvat/Switcher.qml"
touch "$XDG_CONFIG_HOME/quickshell/teyvat/custom"
./install.sh
test -f "$XDG_CONFIG_HOME/quickshell/teyvat/switch.py"
test -f "$XDG_CONFIG_HOME/quickshell/teyvat/Switcher.qml"
test -f "$XDG_CONFIG_HOME"/teyvatshell/backup.*/teyvat/custom
./uninstall.sh
test ! -e "$XDG_CONFIG_HOME/quickshell/teyvat"
test -f "$XDG_CONFIG_HOME/hypr/original"
test -f "$XDG_CONFIG_HOME/quickshell/sekaipop/original"
mkdir "$XDG_CONFIG_HOME/quickshell/teyvat"
if ./install.sh; then exit 1; fi
