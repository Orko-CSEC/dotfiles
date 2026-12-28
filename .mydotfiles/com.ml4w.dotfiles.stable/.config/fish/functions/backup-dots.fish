function backup-dots
    set -l msg "Update dotfiles $(date '+%Y-%m-%d %H:%M')"
    if test (count $argv) -gt 0
        set msg "$argv"
    end
    git -C ~ add -f .mydotfiles/
    git -C ~ add -u
    git -C ~ commit -m "$msg"
    and git -C ~ push
end
