-- Rex key bindings, carried over from the old Ghostty config.
-- Appearance (font, theme, padding, cursor) is set by apply-settings.sh, not here.

-- Clipboard on the Insert key (PC style).
rex.bind("shift+insert", "pane.paste")
rex.bind("ctrl+insert", "pane.copy")

-- Shift+Enter / Alt+Shift+Enter send the CSI-u sequences TUIs (e.g. Claude Code) read as "new line".
rex.bind("shift+enter", "com.superlogical.terminal.write", { data = "\27[13;2u" })
rex.bind("alt+shift+enter", "com.superlogical.terminal.write", { data = "\27[13;4u" })

-- Hyper+arrows resize the focused split (Rex moves by percent, default 5).
rex.bind("cmd+ctrl+shift+alt+down", "pane.resize", { direction = "down" })
rex.bind("cmd+ctrl+shift+alt+up", "pane.resize", { direction = "up" })
rex.bind("cmd+ctrl+shift+alt+left", "pane.resize", { direction = "left" })
rex.bind("cmd+ctrl+shift+alt+right", "pane.resize", { direction = "right" })
