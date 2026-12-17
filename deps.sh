#!/usr/bin/env bash
packages=(quickshell qt6-base qt6-declarative qt6-imageformats qt6-svg qt6-wayland hyprland hyprlock python
          noto-fonts noto-fonts-extra noto-fonts-emoji ttf-dejavu networkmanager
          nm-connection-editor bluez bluez-utils blueman pipewire wireplumber
          pipewire-pulse libpulse pavucontrol brightnessctl systemd)
check_deps() {
    local failed=0 p version base
    for p in "${packages[@]}"; do
        if ! pacman -Q "$p" >/dev/null 2>&1; then
            echo "Missing package $p" >&2
            failed=1
        fi
    done
    for p in qs hyprctl hyprlock python3 wpctl pactl nmcli bluetoothctl brightnessctl systemctl blueman-manager pavucontrol nm-connection-editor; do
        if ! command -v "$p" >/dev/null; then echo "Missing command $p" >&2; failed=1; fi
    done
    for p in quickshell qt6-base qt6-declarative python; do
        case "$p" in
            quickshell) base=0.2.1 ;;
            python) base=3.11 ;;
            *) base=6.8 ;;
        esac
        version=$(pacman -Q "$p" 2>/dev/null | cut -d' ' -f2) || continue
        echo "$p $version (minimum $base)"
        if (( $(vercmp "$version" "$base") < 0 )); then failed=1; fi
    done
    qs --version || failed=1
    return "$failed"
}
