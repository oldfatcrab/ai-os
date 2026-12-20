--!strict
-- Managed by chezmoi. Shortcuts that run a program; the rest are in settings.luau.

-- Rex's own quick terminal. To use another terminal, change this one command.
omniwm.keymap.set(
    "Control+Option+Command+Grave",
    omniwm.act.launch({ "/opt/homebrew/bin/rex", "do", "client.quick_terminal.toggle" }),
    { label = "Rex quick terminal" }
)
