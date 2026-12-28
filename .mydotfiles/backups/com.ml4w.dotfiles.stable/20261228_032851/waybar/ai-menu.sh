#!/usr/bin/env bash
set -euo pipefail

CHOICE=$(printf "%s\n" \
    "    Applications (Super+R)" \
    "    AI Terminal Chat (Super+A)" \
    "    AI Control Panel (Super+P)" \
    "    Run Full Self-Healing Audit (ai-heal)" \
    "    Unload Ollama Models from VRAM" \
    "    Network Manager (Super+W)" \
    "    Clipboard History (Super+H)" \
    "    Notification Center (Super+N)" \
    "    Screenshot Region (Print)" \
    "    Screenshot Full Screen (Shift+Print)" \
    "    Save NVMe + Offsite ZFS Snapshot" \
    "    Restore NVMe Snapshot" \
    "    Lock OS Critical Paths (lock-os)" \
    "    Unlock OS Critical Paths (unlock-os)" \
    "    Reload Hyprland & Waybar" \
    "⏻  Power & Session Menu..." \

    | wofi --dmenu --prompt "Command Center" --width 460 --height 440) || exit 0

case "$CHOICE" in
    *"Applications"*)          wofi --show drun ;;
    *"AI Terminal Chat"*)      hyprctl dispatch exec "kitty -e ai" ;;
    *"AI Control Panel"*)      hyprctl dispatch exec "/usr/local/bin/ai panel" ;;
    *"Self-Healing Audit"*)    kitty --title "AI Self-Heal" -e bash -c "/usr/local/bin/ai-heal; read -p 'Press Enter to close...'" ;;
    *"Unload Ollama"*)
        for m in $(curl -sf http://localhost:11434/api/ps | jq -r '.models[].name'); do
            jq -nc --arg m "$m" '{model: $m, keep_alive: 0}' | curl -sf http://localhost:11434/api/generate -d @- >/dev/null
        done
        notify-send "Ollama" "Unloaded all models from RTX 2060 VRAM." ;;
    *"Network Manager"*)       nm-connection-editor ;;
    *"Clipboard History"*)     cliphist list | wofi --dmenu --prompt "Clipboard" | cliphist decode | wl-copy ;;
    *"Notification Center"*)   swaync-client -t -sw ;;
    *"Screenshot Region"*)     /usr/local/bin/shot region ;;
    *"Screenshot Full"*)       /usr/local/bin/shot full ;;
    *"Save NVMe"*)             kitty --title "Snapshot Save" -e bash -c "sudo /usr/local/bin/snap-save manual; read -p 'Press Enter...'" ;;
    *"Restore NVMe"*)          kitty --title "Snapshot Restore" -e bash -c "sudo /usr/local/bin/snap-restore; read -p 'Press Enter...'" ;;
    *"Lock OS"*)               sudo /usr/local/bin/lock-os && notify-send "OS Guard" "Critical paths locked (chattr +i)." ;;
    *"Unlock OS"*)             sudo /usr/local/bin/unlock-os && notify-send "OS Guard" "Critical paths unlocked (chattr -i)." ;;
    *"Reload Hyprland"*)       pkill waybar || true; waybar & disown; hyprctl reload ;;
    *"Power & Session"*)       "$HOME/.config/waybar/power-menu.sh" ;;
esac
