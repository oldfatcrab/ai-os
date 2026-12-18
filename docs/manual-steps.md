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

## Still manual

- **Ponytail plugin**: run the two `claude plugin` commands above. Its optional settings (ledger, webhook) are left unset.
- **GitHub CLI login**: `gh auth login` (not done yet).
- **LazyVim extras it asks for, not installed yet**: a Nerd Font, `ripgrep`, `fd`, `fzf`, `tree-sitter-cli` (LazyVim's Mason could not install it). All are in Homebrew.
- **Not in Homebrew, installed some other way**: Hindsight, oMLX. Not reproduced by this repo yet.
