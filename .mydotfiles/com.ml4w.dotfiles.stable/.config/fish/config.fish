set term=xterm-256color
bindkey -k home   \r
bindkey -k end    \e[F
bindkey -k insert \e[2~
bindkey -X undo \x15
set -g fish_escape_delay_ms 10
