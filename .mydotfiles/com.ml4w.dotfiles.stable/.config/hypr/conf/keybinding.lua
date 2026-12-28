local name = "default.lua"
load_variant(name,"keybindings")
-- DIRECT CLIPBOARD SCREENSHOTS --
hl.unbind("", "PRINT")
hl.unbind("", "Print")
hl.unbind("", "code:107")

-- Print: Select region directly to clipboard
hl.bind("", "code:107", "exec", 'grim -g "$(slurp)" - | wl-copy')

-- Shift + Print: Capture active window directly to clipboard
hl.bind("SHIFT", "code:107", "exec", 'grim -g "$(hyprctl activewindow -j | jq -r \'\\(.at[0]),\\(.at[1]) \\(.size[0])x\\(.size[1])\'\)" - | wl-copy')
