#!/usr/bin/env bash
set -euo pipefail
base=${XDG_CONFIG_HOME:-$HOME/.config}
dest=$base/quickshell/teyvat
[[ $base = /* && ! -L $dest && -f $dest/.teyvat-install ]] || { echo "No managed installation"; exit 1; }
mkdir -p "$base/teyvatshell"
bak=$(mktemp -d "$base/teyvatshell/removed.XXXXXXXX")
mv "$dest" "$bak/"
echo "Uninstalled. Backup at $bak. Preferences and system packages retained."
