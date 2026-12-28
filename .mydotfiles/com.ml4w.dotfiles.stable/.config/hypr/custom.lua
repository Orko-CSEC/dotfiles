hl.bind("PRINT", hl.dsp.exec_cmd("~/.local/bin/clip-region.sh"), { description = "Region screenshot to clipboard" })
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd("~/.local/bin/clip-window.sh"), { description = "Active window screenshot to clipboard" })
