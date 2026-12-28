-- Print: Select region directly to clipboard
hl.bind("PRINT", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'), { description = "Region screenshot to clipboard" })

-- Shift + Print: Capture active window directly to clipboard
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd('grim -g "$(hyprctl activewindow -j | jq -r \'\\(.at[0]),\\(.at[1]) \\(.size[0])x\\(.size[1])\'\)" - | wl-copy'), { description = "Active window screenshot to clipboard" })
