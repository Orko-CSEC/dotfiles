#!/usr/bin/env bash
set -euo pipefail

ACTION=$(printf "%s\n" \
    "    Lock Screen (Super+L)" \
    "    Logout Hyprland" \
    "    Reboot System" \
    "⏻  Shut Down" \

    | wofi --dmenu --prompt "Session & Power" --width 320 --height 210) || exit 0

case "$ACTION" in
    *"Lock Screen"*) hyprlock ;;
    *"Logout"*)      hyprctl dispatch exit ;;
    *"Reboot"*)      systemctl reboot ;;
    *"Shut Down"*)   systemctl poweroff ;;
esac
