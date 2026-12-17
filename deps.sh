#!/usr/bin/env bash
qt_min=6.12.1
qt_packages=(qt6-base qt6-declarative qt6-imageformats qt6-svg qt6-wayland)
packages=(quickshell "${qt_packages[@]}" hyprland hyprlock python
          noto-fonts noto-fonts-extra noto-fonts-emoji ttf-dejavu networkmanager
          nm-connection-editor bluez bluez-utils blueman pipewire wireplumber
          pipewire-pulse libpulse pavucontrol brightnessctl systemd)
check_deps() {
    local failed=0 p version base upstream qt_version=""
    for p in "${packages[@]}"; do
        if ! pacman -Q "$p" >/dev/null 2>&1; then
            echo "Missing package $p" >&2
            failed=1
        fi
    done
    for p in qs hyprctl hyprlock python3 wpctl pactl nmcli bluetoothctl brightnessctl systemctl blueman-manager pavucontrol nm-connection-editor; do
        if ! command -v "$p" >/dev/null; then echo "Missing command $p" >&2; failed=1; fi
    done
    for p in quickshell "${qt_packages[@]}" python; do
        case "$p" in
            quickshell) base=0.2.1 ;;
            python) base=3.11 ;;
            qt6-*) base=$qt_min ;;
        esac
        version=$(pacman -Q "$p" 2>/dev/null | cut -d' ' -f2) || continue
        echo "$p $version (minimum $base)"
        upstream=${version#*:}
        upstream=${upstream%-*}
        if (( $(vercmp "$upstream" "$base") < 0 )); then
            echo "$p requires $base or newer. Run a full Arch upgrade (sudo pacman -Syu)." >&2
            failed=1
        fi
        if [[ $p == qt6-* ]]; then
            if [[ -z $qt_version ]]; then
                qt_version=$upstream
            elif [[ $qt_version != "$upstream" ]]; then
                echo "Mixed Qt versions: $p $upstream vs $qt_version. Run sudo pacman -Syu." >&2
                failed=1
            fi
        fi
    done
    qs --version || failed=1
    return "$failed"
}
