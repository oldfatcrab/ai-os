# ai-os

My Mac setup as code, so a person or an agent can rebuild it from scratch.
macOS only for now; Linux (VPS) gets its own branch in the templates later.

**Start here** to continue the work: [HANDOFF.md](HANDOFF.md).

## Layout

| Path | What |
| --- | --- |
| `Brewfile` | Everything installed with Homebrew (`brew bundle`). |
| `home/` | chezmoi source for files in `~` (picked by `.chezmoiroot`). |
| `themes/bicerin.toml` | My color palette, the one source for every color ([docs/palette.md](docs/palette.md)). |
| `docs/manual-steps.md` | Log of every install and setting, and what is still manual. |
| `.github/workflows/ci.yml` | Secret scan + a chezmoi dry run on each push. |

## Bootstrap a new Mac

```bash
# 1. Homebrew: https://brew.sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
# 2. Get this repo (https: no SSH key on a new Mac yet)
git clone https://github.com/oldfatcrab/ai-os.git ~/workspaces/ai-os
# 3. Install apps and tools
brew bundle --file ~/workspaces/ai-os/Brewfile
# 4. Put dotfiles in place (chezmoi keeps using this clone as its source)
chezmoi init --source ~/workspaces/ai-os --apply
```

If step 4 stops on a checksum error for `wanxiang-lts-zh-hans.gram`, its author has replaced the file: run
`chezmoi apply --exclude externals` to finish everything else, then update the checksum in `home/.chezmoiexternal.toml`.

Then do the manual steps in [docs/manual-steps.md](docs/manual-steps.md).

## Day to day

- Installed something with brew: add it to `Brewfile` by hand (personal apps: the one in `ai-os-private`), commit. Leave `codex` and `chatgpt` out of it: they are installed only for now.
- Changed a dotfile: edit it under `home/`, run `chezmoi diff`, then `chezmoi apply`, commit.
- Added a background job: its LaunchAgent starts a program or an executable script (with a `#!` line) named after what it does, such as `hindsight-api`, directly. Never `sh`, `bash`, `python` or `node` with a script as argument: macOS lists the job under the name of the first program.

## What's in it

- zsh with [zinit](https://github.com/zdharma-continuum/zinit), colorful replacements for everyday commands, and plain commands for agents: `home/dot_zshrc`, `home/private_dot_config/zsh` ([docs/shell.md](docs/shell.md))
- Prompt: [starship](https://starship.rs) styled like my old powerlevel10k prompt, Bicerin colors: `home/.chezmoitemplates/starship.toml`, `home/private_dot_config/zsh` ([docs/starship.md](docs/starship.md))
- Window manager: [OmniWM](https://omniwm.app) for tiling, bar, border, palette and clipboard history: `home/private_dot_config/omniwm` ([docs/window-manager.md](docs/window-manager.md))
- Chinese input: [Squirrel](https://rime.im) with rime-frost (白霜) full pinyin and the 万象 grammar model, Sogou-like keys, Bicerin colors: `home/private_Library/Rime` ([docs/input-method.md](docs/input-method.md))
- Neovim with the stock [LazyVim starter](https://www.lazyvim.org/installation), no extras, Bicerin colors: `home/private_dot_config/nvim`
- Rex terminal: key bindings, Bicerin theme, settings script: `home/private_dot_config/rex`
- For agents: oMLX (local models) and Hindsight (memory) start at login ([docs/agent-services.md](docs/agent-services.md))
- Agent sandbox for Pi: `~/workspaces`, not the rest of the home folder; Claude Code runs without one ([docs/agent-sandbox.md](docs/agent-sandbox.md))
- lazygit, gh, chezmoi, node

Private things live in the separate private repo `ai-os-private`, never here.
