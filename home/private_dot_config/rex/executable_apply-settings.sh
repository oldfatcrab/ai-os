#!/bin/sh
# Rex keeps its appearance in the app's own settings, not in init.lua.
# Run this once with Rex open to set them to match the old Ghostty look.
set -e
s() { rex do "client.setting.$1" "value=$2"; }
rex do client.theme.import path="$HOME/.config/rex/themes/bicerin"
# Always dark (Bicerin) until a light variant exists.
s interface.appearance.scheme dark
s terminal.typography.size 16
s terminal.advanced_fonts.synthesize true
s terminal.colors.bold_bright always
s interface.pane_padding.horizontal 14
s interface.pane_padding.vertical 14
s terminal.cursor.style block
s terminal.cursor.blink normal
s notifications.macos.terminal_notifications true
# Last: fails if macOS has not registered the font yet (log out and in after installing it).
s terminal.typography.font "MesloLGS Nerd Font"
