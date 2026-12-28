#!/usr/bin/env bash
# Fast (<30ms) live AI + VRAM + RAM status line for bash PROMPT_COMMAND
VRAM=$(nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | head -n1 | awk -F', ' '{printf "%.1f/%.0fG", $1/1024, $2/1024}' || echo "N/A")
RAM=$(free -m | awk '/^Mem:/ {printf "%.1f/%.0fG", $3/1024, $2/1024}')
CFG_MODEL=$(jq -r '.model // "default"' "$HOME/.dev/config.json" 2>/dev/null || echo "default")
CFG_CTX=$(jq -r '.num_ctx // 16384' "$HOME/.dev/config.json" 2>/dev/null || echo "16384")
CTX_K=$(awk "BEGIN {printf \"%.0fk\", $CFG_CTX/1024}")
TOK_S=$(jq -r '.tok_s // "--"' "$HOME/.dev/last_metrics.json" 2>/dev/null || echo "--")

printf "\033[38;5;39m[   %s | ctx:%s | ⚡%s t/s | VRAM %s | RAM %s]\033[0m" \
    "$CFG_MODEL" "$CTX_K" "$TOK_S" "$VRAM" "$RAM"
