export PATH="/usr/local/sbin:/usr/local/bin:/usr/bin:/mnt/l/qlora-cache/.venv/bin:$PATH"
export HF_HOME="/mnt/l/qlora-cache/hf"
export TORCH_HOME="/mnt/l/qlora-cache/torch"
export OLLAMA_HOST="0.0.0.0:11434"
alias qlora-activate='source /mnt/l/qlora-cache/.venv/bin/activate'
PS1='[\u@\h \W]\$ '
# DEV_API_EXPORTS_START
if [ -f "$HOME/.dev/config.json" ] && command -v python3 >/dev/null 2>&1; then
    eval "$(python3 -c '
import json, os, shlex
c = json.load(open(os.path.expanduser("~/.dev/config.json")))
if c.get("groq_api_key"): print("export GROQ_API_KEY=" + shlex.quote(c["groq_api_key"]))
if c.get("api_key"): print("export GEMINI_API_KEY=" + shlex.quote(c["api_key"]))
if c.get("github_token"): print("export GITHUB_TOKEN=" + shlex.quote(c["github_token"]))
')"
fi
# DEV_API_EXPORTS_END
[ -f /etc/profile.d/bm-aliases.sh ] && . /etc/profile.d/bm-aliases.sh




alias chromium='chromium --new-window'

# --- Live AI & Hardware Prompt + Aliases ---
_update_ai_prompt() {
    local ai_bar
    ai_bar="$("$HOME/.config/waybar/ai-prompt.sh" 2>/dev/null)"
    PS1="\n${ai_bar}\n\[\e[1;32m\][\u@\h \[\e[1;34m\]\W\[\e[1;32m\]]\$\[\e[0m\] "
}
PROMPT_COMMAND="_update_ai_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

alias ai-unload='for m in $(curl -sf http://localhost:11434/api/ps | jq -r ".models[].name"); do curl -sf http://localhost:11434/api/generate -d "{\"model\":\"$m\",\"keep_alive\":0}" >/dev/null; done && echo "VRAM unloaded."'
alias snap='sudo /usr/local/bin/snap-save'
alias restore='sudo /usr/local/bin/snap-restore'
alias lock='sudo /usr/local/bin/lock-os'
alias unlock='sudo /usr/local/bin/unlock-os'
