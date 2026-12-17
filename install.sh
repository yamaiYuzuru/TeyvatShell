#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ./deps.sh
[[ $EUID != 0 ]] || { echo "Run as your desktop user."; exit 1; }
command -v pacman >/dev/null || { echo "Arch Linux with pacman required"; exit 1; }
case "${1:-}" in
    --deps) sudo pacman -S --needed "${packages[@]}" ;;
    --check) check_deps; exit ;;
    "") ;;
    *) echo "Usage: bash install.sh [--check|--deps]"; exit 2 ;;
esac
check_deps || { echo "Resolve dependencies first. See README.md."; exit 1; }
base=${XDG_CONFIG_HOME:-$HOME/.config}
[[ $base = /* ]] || exit 2
dest=$base/quickshell/teyvat
mkdir -p "$base/quickshell" "$base/teyvatshell"
stage=$(mktemp -d "$base/quickshell/.teyvat.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cp teyvat/*.qml teyvat/backend.py teyvat/switch.py teyvat/lock.conf LICENSE "$stage/"
touch "$stage/.teyvat-install"
if [[ -e $dest || -L $dest ]]; then
    [[ -f $dest/.teyvat-install && ! -L $dest ]] || { echo "Unmanaged $dest, refusing replacement"; exit 1; }
    bak=$(mktemp -d "$base/teyvatshell/backup.XXXXXXXX")
    cp -a "$dest" "$bak/"
    if [[ -f $base/teyvatshell/preferences.json ]]; then cp -a "$base/teyvatshell/preferences.json" "$bak/"; fi
    echo "Backup in $bak"
    mv "$dest" "$stage.previous"
    if ! mv "$stage" "$dest"; then mv "$stage.previous" "$dest"; exit 1; fi
    rm -rf -- "$stage.previous"
else
    mv "$stage" "$dest"
fi
echo "Installed. Start with qs -c teyvat"
