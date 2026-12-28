#!/usr/bin/env bash
set -euo pipefail

# 1. RTX 2060 VRAM, GPU % & Temp
if command -v nvidia-smi >/dev/null 2>&1; then
    GPU_RAW=$(nvidia-smi --query-gpu=memory.used,memory.total,temperature.gpu,utilization.gpu --format=csv,noheader,nounits | head -n1)
    VRAM_USED=$(echo "$GPU_RAW" | awk -F', ' '{printf "%.1f", $1/1024}')
    VRAM_TOT=$(echo "$GPU_RAW" | awk -F', ' '{printf "%.0f", $2/1024}')
    GPU_TEMP=$(echo "$GPU_RAW" | awk -F', ' '{print $3}')
    GPU_UTIL=$(echo "$GPU_RAW" | awk -F', ' '{print $4}')
    GPU_STR="VRAM ${VRAM_USED}/${VRAM_TOT}G (${GPU_UTIL}% ${GPU_TEMP}°C)"
else
    GPU_STR="GPU N/A"
fi

# 2. System RAM (Used / Total)
RAM_STR=$(free -m | awk '/^Mem:/ {printf "RAM %.1f/%.0fG", $3/1024, $2/1024}')

# 3. Ollama Loaded Model(s) & Loaded Context Size
PS_JSON=$(curl -sf --max-time 1 http://localhost:11434/api/ps 2>/dev/null || echo '{"models":[]}')
LOADED=$(echo "$PS_JSON" | jq -r '[.models[].name] | join(", ")' 2>/dev/null || true)
LOADED_CTX=$(echo "$PS_JSON" | jq -r '([.models[].context_length // 0] | max | select(. > 0)) // empty' 2>/dev/null || true)
[ -z "$LOADED" ] && LOADED="idle"

# 4. Configured Model, Context (num_ctx), and Last Recorded tok/s
CFG_MODEL=$(jq -r '.model // "default"' "$HOME/.dev/config.json" 2>/dev/null || echo "default")
CFG_CTX=$(jq -r '.num_ctx // 16384' "$HOME/.dev/config.json" 2>/dev/null || echo "16384")
ACTIVE_CTX="${LOADED_CTX:-$CFG_CTX}"
CTX_K=$(awk "BEGIN {printf \"%.0fk\", $ACTIVE_CTX/1024}")

TOK_S=$(jq -r '.tok_s // empty' "$HOME/.dev/last_metrics.json" 2>/dev/null || true)
[ -z "$TOK_S" ] && TOK_S="--"

# 5. Snapshot count & free space in /var/arch-snapshots
SNAP_CNT=$(find /var/arch-snapshots -mindepth 1 -maxdepth 1 -type d ! -name "latest" ! -name "lost+found" 2>/dev/null | wc -l)
SNAP_FREE=$(df -h /var/arch-snapshots 2>/dev/null | awk 'NR==2 {print $4}' || echo "N/A")

TEXT="   ${LOADED} | ctx:${CTX_K} | ⚡${TOK_S} t/s |    ${GPU_STR} |    ${RAM_STR} |    ${SNAP_CNT}/10"
TOOLTIP="Configured Model: ${CFG_MODEL}\nLoaded in VRAM: ${LOADED}\nContext Window: ${ACTIVE_CTX} tokens (${CTX_K})\nLast Speed: ${TOK_S} tokens/sec\nRTX 2060: ${GPU_STR}\nSystem Memory: ${RAM_STR}\nSnapshots: ${SNAP_CNT}/10 (${SNAP_FREE} free)\nLeft-Click: AI Control Panel (Super+P)\nRight-Click: AI & System Menu (Super+X)"

jq -nc --arg text "$TEXT" --arg tooltip "$TOOLTIP" '{text: $text, tooltip: $tooltip}'
