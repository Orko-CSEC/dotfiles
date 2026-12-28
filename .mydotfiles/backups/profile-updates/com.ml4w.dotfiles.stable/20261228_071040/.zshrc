# History & basic prompt
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory
PS1='%F{blue}%~%f %F{green}❯%f '

# Visual region selection helpers
r-delregion() {
  if ((REGION_ACTIVE)); then
    zle kill-region
  else
    local widget_name=$1
    shift
    zle $widget_name -- $@
  fi
}

r-deselect() {
  ((REGION_ACTIVE = 0))
  local widget_name=$1
  shift
  zle $widget_name -- $@
}

r-select() {
  ((REGION_ACTIVE)) || zle set-mark-command
  local widget_name=$1
  shift
  zle $widget_name -- $@
}

# Select entire active prompt with Ctrl+A
select-all-prompt() {
  CURSOR=0
  zle set-mark-command
  CURSOR=${#BUFFER}
}
zle -N select-all-prompt
bindkey '^A' select-all-prompt

# Bind Shift+Left, Shift+Right, Shift+Home, Shift+End, Home, End, Delete, Backspace
for key     kcap   seq        mode      widget (
    sleft   kLFT   $'\e[1;2D' select    backward-char
    sright  kRIT   $'\e[1;2C' select    forward-char
    shome   kHOM   $'\e[1;2H' select    beginning-of-line
    send    kEND   $'\e[1;2F' select    end-of-line
    left    kcub1  $'\e[D'    deselect  backward-char
    right   kcuf1  $'\e[C'    deselect  forward-char
    home    khome  $'\e[H'    deselect  beginning-of-line
    end     kend   $'\e[F'    deselect  end-of-line
    del     kdch1  $'\e[3~'   delregion delete-char
    bs      kbs    $'^?'      delregion backward-delete-char
) {
  eval "key-$key() {
    r-$mode $widget \$@
  }"
  zle -N key-$key
  bindkey ${terminfo[$kcap]-$seq} key-$key
}

# Extra Home/End escape sequences for Konsole
bindkey '^[[1~' key-home
bindkey '^[[4~' key-end
bindkey '^[OH'  key-home
bindkey '^[OF'  key-end

webzfs() {
    local url="http://127.0.0.1:26619"
    if ! curl -s --head --request GET "$url" >/dev/null; then
        if systemctl list-unit-files 2>/dev/null | grep -q "^webzfs.service"; then
            sudo systemctl start webzfs
        else
            nohup command webzfs >/dev/null 2>&1 &
        fi
        for i in $(seq 1 20); do
            curl -s --head "$url" >/dev/null && break
            sleep 0.25
        done
    fi
    xdg-open "$url" >/dev/null 2>&1 &
}
bindkey "^[[3~" delete-char
bindkey "^[[3~" delete-char
