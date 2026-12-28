#!/usr/bin/env bash
pkill -f "auto-raise.sh" 2>/dev/null
socat -U - UNIX-CONNECT:"$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r line; do
  [[ $line == activewindowv2* ]] && hyprctl dispatch bringactivetotop >/dev/null 2>&1
done
