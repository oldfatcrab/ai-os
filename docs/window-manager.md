# Window manager (OmniWM)

OmniWM tiles windows and also draws the bar, the focus border and the command palette, and keeps clipboard history. macOS only.

## Files

| File in `home/private_dot_config/` | What |
| --- | --- |
| `omniwm/private_settings.luau.tmpl` | Layout, gaps, border, shortcuts, workspaces |
| `omniwm/init.luau` | Shortcuts that run a program (the Rex quick terminal) |
| `omniwm/shell/private_shell.luau.tmpl` | Bar: widgets and height |
| `omniwm/shell/themes/bicerin.luau.tmpl` | Bar and palette colors, from `themes/bicerin.toml` |
| `ghostty/config.tmpl` | Look and keys of OmniWM's built-in Ghostty terminal |

OmniWM reloads these on save. Its Settings window writes to the same files, so copy anything worth keeping back into the repo; `chezmoi diff` shows it.

## Shortcuts

**CAC** = Ctrl+Opt+Cmd (one key on the keyboard). **Hyper** = CAC+Shift.

| Keys | Does |
| --- | --- |
| CAC+1…9 / Hyper+1…9 | Switch to workspace / move window there |
| CAC+H J K L / Hyper+H J K L | Focus left, down, up, right / move window |
| CAC+Tab / Hyper+Tab | Previous window / previous workspace |
| Hyper+Space | Switch workspace between Niri and Dwindle |
| CAC+F / Hyper+F | Fullscreen / column full width |
| CAC+T | Float or tile the window |
| CAC+G | Tabbed column |
| CAC+S / Hyper+S | Show or hide the scratchpad / send window to it (again: take it out) |
| CAC+- = / Hyper+- = | Column width / window height |
| Hyper+B | Balance sizes |
| CAC+O | Overview |
| CAC+V | Clipboard history |
| Cmd+Space | Command palette: apps and files in one list |
| CAC+` | Rex quick terminal |
| Opt+` | Ghostty quick terminal |

No app-launch shortcuts. Every other OmniWM default is unassigned, except Opt+Cmd+Z / Opt+Shift+Cmd+Z (undo / redo a layout change).

## Choices

- **Cmd+Space**: `run_onchange_after_macos-defaults.sh.tmpl` puts Spotlight on Opt+Space. `commandPalette` in the settings turns on unified search and picks what it searches (`searchedModes`).
- **CAC+8**: the same script turns off macOS "invert colors", which uses that key. CAC+comma, CAC+period, Hyper+comma and Hyper+period stay free because macOS uses them for contrast and diagnostics.
- **Rex quick terminal**: Rex has its own, so OmniWM only runs `rex do client.quick_terminal.toggle`. No scratchpad slot or window rule to lose on restart. Needs Rex open with Remote Control on.
- **Weather city** is personal: put `{ city = "…", units = "celsius" }` in `ai-os-private/omniwm/weather.luau`. Without it the widget stays hidden.
- **Window border** copies my JankyBorders setup: rounded, behind the window, Lavender. `width = 6` is what its 12 showed, since half of it was hidden by the window. OmniWM only draws a border on the focused window, so the old Surface1 border on the others is gone. I chose that over running JankyBorders as well (2026-12-20).
- **Colors** all come from `themes/bicerin.toml`; no hex values in the OmniWM files.
- **Input source** in the middle of the bar is OmniWM's own widget with my old look (`look.inputSourceBar` in `shell/lib/look.luau`). Click it to switch. It cannot show whether Squirrel is in Chinese or English mode: Squirrel 1.1.2 does not tell other apps.
- **Trackpad**: `gestures.scrollEnabled = false`, because three fingers are macOS three-finger drag and OmniWM scrolled its columns at the same time. This also turns off its modifier + mouse wheel scrolling. Its other gestures are off by default.
- **GPU** sits between CPU and memory in OmniWM's own stats widget, which only shows those two by itself (`look.statsBar` in `shell/lib/look.luau`).
- **Icon color**: every icon in the bar has the app icons' color, `secondaryForeground` (`barSymbolProps`, `wifiBar` and `bluetoothBar` in `shell/lib/look.luau`, and `shell/widgets/apple-menu`). Only OmniWM's own logo keeps its orange.
- **Wi-Fi name** shows only after I allow OmniWM in System Settings > Privacy & Security > Location Services. macOS hides it otherwise.
- **Display and VPN** are my own small widgets (`shell/widgets/{display,vpn}`), because OmniWM has none; they copy the stats widget's sizes and colors. Display is the name of the screen the bar is on. VPN shows any connected VPN that macOS lists in its Network settings, or "off"; its `provider.py` runs `scutil` every 30 seconds and needs my approval, like the AI quota one.
- **AI quota** in the middle of the bar is `shell/widgets/ai-quota`: one pill per tool, 5-hour row above 7-day row, each with a bar (what is left), a tick (time left; right means the window just started), and "69%, 3h 45min" until the reset ("not started" before the first message of a 5-hour window, which has no reset time yet). `provider.py` asks the `codexbar` command every 5 minutes, after a failure again in 30 seconds, then 1, 2 and 4 minutes, and keeps the last good numbers in `~/.cache/ai-quota.json`, shown gray until a new reading works; to use another tool, change only that file. My approval of `provider.py` is saved in `settings.luau` under `shellPermissions`, tied to its hash, so OmniWM asks again after any change to it; then copy the new hash into the template.
- **macOS menu bar**: hidden until the pointer touches the top edge. The bar uses `windowLevel = "floating"`, so the menu bar slides over it and takes the clicks. Both have a background. This bar is 10 points taller (40, for bigger text), so its bottom edge stays visible.
- **App icons** in the bar are one-color glyphs from `sketchybar-app-font` (`shell/lib/look.luau`, `shell/lib/app-icons.luau`). An app the font does not know gets a generic icon. OmniWM ignores system fonts, so chezmoi copies the Homebrew font into `shell/fonts`; run `chezmoi apply` after a font update.
- **IPC is on** so `omniwmctl` works. It is a local socket, not a network port.
- **To replace OmniWM**: remove the cask and `omniwm/`. Nothing else in the repo depends on it.
