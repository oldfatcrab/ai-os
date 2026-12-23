# Install and settings log

Every install or setting change on the Mac, newest last. "Manual" = a person has to do it; the rest the repo reproduces.

| Date | What | Command | Why | Manual |
| --- | --- | --- | --- | --- |
| 2026-12-18 | Reset ai-os to an empty history (old history kept in a local git bundle) | `git push --force origin <orphan>:main` | Start clean | no (one-off) |
| 2026-12-18 | node 26 | `brew install node` | Ponytail plugin hooks run on node | no (Brewfile) |
| 2026-12-18 | Ponytail 5.4.0 plugin for Claude Code (user scope) | `claude plugin marketplace add DietrichGebert/ponytail` then `claude plugin install ponytail@ponytail --scope user` | "Lazy senior dev" skill for Claude Code | **yes** |
| 2026-12-18 | Brewfile from what brew had installed | `brew bundle dump --taps --brews --casks --file Brewfile` | One-command reinstall | no |
| 2026-12-18 | neovim 0.13, lazygit 0.68, gh 2.108, zinit 3.17 | `brew install neovim lazygit gh zinit` | Editor, git UI, GitHub CLI, zsh plugin manager | no (Brewfile) |
| 2026-12-18 | chezmoi source = this repo | `chezmoi init --source ~/workspaces/ai-os` (writes `~/.config/chezmoi/chezmoi.toml` from `home/.chezmoi.toml.tmpl`) | Edit dotfiles in the repo directly | no (bootstrap step) |
| 2026-12-18 | zsh loads zinit | `home/dot_zshrc`, `chezmoi apply` | zinit was installed but not loaded | no |
| 2026-12-18 | `~/.zprofile` (Homebrew shellenv) now managed | `home/dot_zprofile.tmpl` | Same content as before; macOS branch only | no |
| 2026-12-18 | LazyVim starter, no extras (permission given for this non-brew install) | starter files copied to `home/private_dot_config/nvim`, `chezmoi apply`; first `nvim` run installs LazyVim's core plugins | Neovim distro | no |
| 2026-12-18 | ripgrep 16.0, fd 10.5, fzf 0.76, tree-sitter-cli 0.27, Meslo LG Nerd Font 3.5.1 | `brew install ripgrep fd fzf tree-sitter-cli` and `brew install --cask font-meslo-lg-nerd-font` | What LazyVim needs | no (Brewfile) |
| 2026-12-18 | `~/.ssh/config` now managed (1Password SSH agent; GitHub over port 443); `~/.ssh` set to 700 | `home/private_dot_ssh/config.tmpl`, `chezmoi apply` | Same content as before; macOS branch only | no |
| 2026-12-18 | Deleted the extra SSH key `gh auth login` made (`~/.ssh/id_ed25519`); GitHub login uses the "Github Auth Mac Mini" key in 1Password | `rm ~/.ssh/id_ed25519 ~/.ssh/id_ed25519.pub`; remove the "GitHub CLI" key at github.com/settings/keys | One key, kept in 1Password. Next time answer "no" when `gh auth login` offers to make an SSH key | **yes** (GitHub side) |
| 2026-12-18 | Tailscale app 1.106.7 | `brew install --cask tailscale-app` (its .pkg installer asks for your Mac password) | Mesh VPN between my machines | **yes** (password, VPN approval, sign-in) |
| 2026-12-18 | Tailscale 1.106.7 installed, signed in, running | (by hand, see Still manual) | Mesh VPN | **yes** |
| 2026-12-18 | Rex config from the old Ghostty one: key bindings in `~/.config/rex/init.lua`, Bicerin colors in `~/.config/rex/themes/bicerin`, app settings (font, size, padding, cursor, theme) in `~/.config/rex/apply-settings.sh` | `home/private_dot_config/rex/`, `chezmoi apply`, `rex config reload`, then `~/.config/rex/apply-settings.sh` | Same terminal look and keys as before | partly (see Still manual) |
| 2026-12-18 | Bicerin palette ported from the old dotfiles as the one color source; Rex theme now rendered from it | `themes/bicerin.toml`, `home/private_dot_config/rex/themes/bicerin.tmpl`, `chezmoi apply` | Every app uses the same colors ([palette.md](palette.md)) | no |
| 2026-12-18 | Rex agent skill for Claude Code (was already installed and current) | `rex skill setup`, check with `rex skill status` | Claude can drive Rex panes and read their output | no |
| 2026-12-18 | powerlevel10k 1.21.0 and starship 1.28.0, **trial, not in Brewfile** | `brew install powerlevel10k starship` | Rebuild the old p10k prompt in starship and compare ([starship.md](starship.md)) | no |
| 2026-12-18 | Starship config that mimics the old p10k prompt, **not loaded by the live shell** | `home/private_dot_config/starship.toml.tmpl`, `home/private_dot_config/zsh/starship-p10k.zsh.tmpl`, `chezmoi apply` | Waiting for approval to switch | no |
| 2026-12-19 | Prompt switched to starship (p10k look); powerlevel10k uninstalled and its `~/.cache/p10k-*` files removed | `brew "starship"` in Brewfile, `home/dot_zshrc` sources `~/.config/zsh/starship-p10k.zsh`, `chezmoi apply`, `brew uninstall powerlevel10k` | One prompt, configured from the Bicerin palette ([starship.md](starship.md)) | no |
| 2026-12-19 | eza 0.23.5, bat 0.27.0, bat-extras 2024.08.24 (fd and fzf were already installed); no aliases or config yet | `brew install eza bat bat-extras` | Modern `ls` and `cat`, plus batgrep, batman and friends | no (Brewfile) |
| 2026-12-19 | Shell tools: zoxide 0.11, git-delta 0.25, vivid 0.11, btop 1.4, yazi 26.9, dua-cli 3.2, carapace 1.8, fastfetch 2.73, duf 0.9, procs 0.14, tealdeer 1.9, zsh-autosuggestions, zsh-syntax-highlighting, zsh-vi-mode | `brew install zoxide git-delta vivid btop yazi dua-cli carapace fastfetch duf procs tealdeer zsh-autosuggestions zsh-syntax-highlighting zsh-vi-mode` | Faster or easier to read than the stock tools ([shell.md](shell.md)) | no (Brewfile) |
| 2026-12-19 | Old zsh setup restored: aliases, plugins, completion, Bicerin colors; agents keep plain commands | `home/dot_zshrc`, `home/private_dot_config/`, `chezmoi apply`; first new shell clones zsh-eza, Oh My Zsh and fzf-tab with zinit | Colors for me, unchanged commands for agents ([shell.md](shell.md)) | no |
| 2026-12-19 | `cd` plain again and `z` jumps; old history settings; ripgrep and delta in Bicerin; `-h` colored only when it means help | `home/dot_zshrc`, `home/private_dot_config/{zsh,git,ripgrep}`, `chezmoi apply` | Pasted commands behave as written ([shell.md](shell.md)) | no |
| 2026-12-19 | Git name and email moved to `ai-os-private`; this repo's history rewritten to GitHub's noreply address | files in `ai-os-private/git/`, `[user]` removed from `~/.gitconfig` | No real email in a public repo | partly (see Still manual) |
| 2026-12-19 | Small settings from the old dotfiles: `~/.local/bin` in PATH, no beep, number-aware file sorting, `GPG_TTY`; git whitespace rule and global ignore | `home/dot_zprofile.tmpl`, `home/dot_zshrc`, `home/private_dot_config/git/`, `chezmoi apply` | Same habits as before | no |
| 2026-12-19 | macOS: Ctrl+Left/Right no longer switch Spaces; Dock and menu bar hide by themselves | `home/run_onchange_after_macos-defaults.sh.tmpl`, run by `chezmoi apply` | Ctrl+arrows move by word in the terminal; more screen space | no |
| 2026-12-19 | Neovim uses Bicerin | `home/private_dot_config/nvim/lua/plugins/bicerin.lua.tmpl`, `chezmoi apply` | Same colors everywhere ([palette.md](palette.md)) | no |
| 2026-12-20 | OmniWM 0.9.5 configured: Ctrl+Opt+Cmd shortcuts, Niri layout, Bicerin bar and border, clipboard history; Ghostty config for its built-in terminal | `home/private_dot_config/{omniwm,ghostty}/`, `chezmoi apply` | One app for tiling, bar, border and palette ([window-manager.md](window-manager.md)) | partly (see Still manual) |
| 2026-12-20 | macOS: Spotlight on Opt+Space, "invert colors" shortcut off | `home/run_onchange_after_macos-defaults.sh.tmpl`, run by `chezmoi apply` | Frees Cmd+Space and Ctrl+Opt+Cmd+8 for OmniWM | no |
| 2026-12-20 | CodexBar 0.87.0: Claude and Codex quota, shown in the middle of the OmniWM bar; Keychain and browser cookies off | `brew install --cask codexbar`; `home/private_dot_config/codexbar/`, `home/run_onchange_after_codexbar.sh.tmpl` | See AI quota and reset times | **yes** (see Still manual) |
| 2026-12-20 | Codex CLI and ChatGPT app, temporary, so deliberately not in the Brewfile | `brew install --cask codex chatgpt` | Use them until they are retired; then `brew uninstall --cask codex chatgpt` | no |
| 2026-12-21 | uv, restic, yq, lazydocker, mise, git-lfs, yt-dlp, terraform; Obsidian, Orca, Docker Desktop | `brew bundle --file Brewfile` | Tools and apps from the old Mac | **yes** (Docker asks for your password) |
| 2026-12-21 | Hindsight 1.3.3, oMLX 0.8.7: software only, nothing runs at login | Brewfile; `home/run_onchange_after_hindsight.sh.tmpl` | Parts of the agent setup ([agent-services.md](agent-services.md)) | no |
| 2026-12-23 | Hindsight 1.4.1 starts at login | `hindsight/setup.sh` | Agent memory ([agent-services.md](agent-services.md)) | yes: run it once oMLX.app is set up |
| 2026-12-21 | GPU, display and VPN in the bar; AI quota survives a restart | `home/private_dot_config/omniwm/shell/widgets/`, `chezmoi apply` | As in my old SketchyBar ([window-manager.md](window-manager.md)) | **yes** (allow both `provider.py`) |
| 2026-12-21 | gitleaks 8.30.1 | `brew install gitleaks` | Stops commits with secrets in `ai-os-private` | no (Brewfile) |
| 2026-12-22 | oMLX.app 0.8.8 instead of the Homebrew `omlx` (uninstalled); opens at login | `home/run_onchange_after_omlx-app.sh.tmpl`: signed dmg from the GitHub release, checked by sha256 (no cask exists) | Menu bar and native kernels ([agent-services.md](agent-services.md)) | **yes** (download the models and choose the settings) |
| 2026-12-23 | Claude Code from the `claude-code@latest` cask; default model Sonnet at high effort | In `~/.claude/settings.json`: `"model": "sonnet"` `"modelSettings": {"claude-sonnet-5-6": {"effortLevel": "high"}}` and `"env": {"ANTHROPIC_DEFAULT_SONNET_MODEL": "claude-sonnet-5-6", "ANTHROPIC_DEFAULT_OPUS_MODEL": "claude-opus-5-6"}` | One model for the main conversation, no switching; the file also holds hooks written by other tools, so the repo does not manage it | **yes** (add the three settings; in Orca chats `sonnet` and `opus` meant 5.5 without the last one) |
| 2026-12-24 | TypeWhisper 1.9.0 and the speech model `mlx-community/Qwen3-ASR-1.7B-8bit` (2.5 GB) in oMLX | `brew install --cask typewhisper`; `uvx --from huggingface_hub hf download` (stalled behind the proxy, finished with `curl -C -`, sha256 checked) | Local voice dictation ([agent-services.md](agent-services.md#dictation-set-up-2026-12-24)) | **yes** (see Still manual) |

## Still manual

- **Rex appearance**: Rex keeps font/theme/padding in its app settings. Turn on Rex Settings > General > Remote Control, then run `~/.config/rex/apply-settings.sh`. If the font step fails, macOS has not registered the font yet: check Font Book or log out and in, then run the script again.
- **OmniWM**: open it and, in System Settings > Privacy & Security, allow Input Monitoring. Then, in **System & App Protection Override** (Accessibility before macOS 27), remove OmniWM if it is there, add it with **+**, and choose **Override System Protections**, not "Choose Apps". With only some apps chosen, every other window is refused and nothing tiles. Quit and reopen OmniWM. Then click **Start OmniWM**. Do not apply a layout preset in its Welcome window: it overwrites these settings. For the weather, add your city in `ai-os-private` ([window-manager.md](window-manager.md)).
- **CodexBar**: click **Open** at the first-launch warning, and allow `provider.py` when OmniWM asks to trust it. It reads quota through the command-line tools, so sign in to each: `claude auth login`, and `codex login` if you use Codex. `~/.config/codexbar/config.json` is created once and then belongs to the app, because it can hold keys.
- **Squirrel (Rime)**: `brew install --cask squirrel-app` asks for your Mac password. Then System Settings > Keyboard > Text Input > Input Sources > Edit > **+** > Chinese, Simplified > Squirrel. Then log out and back in, or macOS may not start it.
- **Tailscale**: `brew install --cask tailscale-app` asks for your Mac password. Then open Tailscale, allow the VPN configuration (and the system extension in System Settings > General > Login Items & Extensions if asked), and sign in.
- **1Password**: sign in, then turn on Settings > Developer > "Use the SSH agent". The SSH keys live in 1Password, not in `~/.ssh`.
- **Approve 1Password with Apple Watch** (SSH key prompts too) instead of typing the password. Wording may differ by version:
  1. System Settings > Touch ID & Password ("Login Password" on a Mac without Touch ID): turn on Apple Watch for unlocking applications and the Mac.
  2. 1Password > Settings > Security: turn on "Unlock using Apple Watch".
- **Ponytail plugin**: run the two `claude plugin` commands above. Its optional settings (ledger, webhook) are left unset.
- **GitHub CLI login**: `gh auth login`.
- **Terminal font**: set your terminal's font to "MesloLGS Nerd Font" so LazyVim icons show.
- **Git name and email**: clone `ai-os-private` to `~/workspaces/ai-os-private`, and remove any `[user]` section from `~/.gitconfig`.
- **tldr pages**: run `tldr --update` once after installing, and again when pages feel old.
- **Docker Desktop**: `brew install --cask docker-desktop` asks for your Mac password. Open it once and accept its terms.
- **oMLX**: download the two models and choose the settings in [agent-services.md](agent-services.md#local-models-tested-2026-12-22-mac-mini-m4-32-gb). If macOS asks, let the terminal control System Events: that adds the login item.
- **TypeWhisper**: open it, allow Microphone and Accessibility. Then:
  1. Integrations > Marketplace: install **OpenAI Compatible** (a plugin the app downloads itself).
  2. In its settings: base URL `http://127.0.0.1:8000/v1`, API key from oMLX's settings, model `Qwen3-ASR-1.7B-8bit`, transport Batch, upload format WAV. Make it the transcription engine.
  3. Hotkeys > Push-to-Talk: record the key. Not right Command or right Option (Claude Quick Write).
  4. Choose the input device `AU05`, and add the words it gets wrong to the Dictionary.
  - Vibe Key (Ulanzi AU05): K1 is meant to send Fn on macOS, which needs Ulanzi Studio running (not in Homebrew, not installed). In a quiet room turn Studio's noise reduction off, hold the unit close to the mouth, and lengthen its sleep timer (it disconnects after 5 minutes idle).
