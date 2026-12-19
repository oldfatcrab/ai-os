# Shell

zsh is set up for a person who reads by color. Agents and scripts get the plain commands.
Files: `home/dot_zshrc` and `home/private_dot_config/zsh/`.

## Aliases

| Type | Get | The real command runs instead when |
|---|---|---|
| `grep` `egrep` `fgrep` `rg` | batgrep | see the list below |
| `cat` | bat, no pager | any option, or no file |
| `less` | bat | any option |
| `man` | batman | any option |
| `diff` | batdiff with delta; no arguments shows git changes | anything but two files |
| `ls` | eza with icons and git status | options other than `-1 -a -A -d -F -h -l -r -R` (`ls -lt` means something else in eza) |
| `df` | duf | any option |
| `ps` | procs | any argument, so `ps aux` is real |
| `watch` | batwatch | never; macOS has no `watch` |
| `vi` `vim` | nvim | never |
| `cd` | zoxide: a real folder first, else the best match from history (`cdi` to pick) | never |

Also: `l la ll llm lt lx tree` (zsh-eza), git aliases from Oh My Zsh (`gst`, `gco`, ...),
`batfind`, `batlog FILE`, and `-h` / `--help` colored by bat.
Not aliased: `btop`, `yazi`, `dua i`, `tldr`.

## Pasted commands

An agent may ask me to paste a command such as `rg -l foo | xargs ...`. So every colorful
command also falls back to the real one, with the same arguments, when output goes to a pipe
or a file.

`grep` and `rg` use batgrep only when both ends are the terminal, every option is on this list,
the files exist, and the pattern means the same in grep and ripgrep:

- `rg`: `-i -n -w -F`, `-A/-B/-C N`, `--hidden`, `-g GLOB`
- `grep`, `egrep`, `fgrep`: `-i -n -w -F -E -r -R`, `-A/-B/-C N`
- grep patterns: plain text, `.`, `*`, `^` at the start, `$` at the end; with `-E` also `( ) | + ?`

Anything else runs the real command. If batgrep fails or finds nothing, the real command runs
too, so the exit status is right. batgrep's layout on screen differs (headers, line numbers).

To skip an alias yourself: `\grep foo` or `command grep foo`. For `cd`, use `builtin cd`.

Checked by `zsh -f tests/aliases.zsh`, also in CI.

## Agents

`~/.zshrc` stops at its first lines unless the shell is interactive, on a terminal, and neither
`AI_AGENT` nor `CLAUDECODE` is set. Claude Code sets both in the shells it runs commands in.

**Every agent runtime adapter must set `AI_AGENT`** (any value) in the environment of the shells
it starts. Nothing else depends on which agent it is. An agent that opens an interactive
terminal without it gets the colorful setup.

## Look

Everything is colored from `themes/bicerin.toml` ([palette.md](palette.md)): bat, btop, vivid
(`LS_COLORS`), carapace, fzf, syntax highlighting. delta uses bat's Dracula theme, as before.
fastfetch runs once per Rex or SSH terminal that is at least 110 columns wide.

## Order in .zshrc

compinit, carapace, fzf-tab, fzf, autosuggestions, prompt, aliases, syntax highlighting, vi mode.
fzf-tab must come after compinit and before the plugins that wrap keys. vi mode resets the key
bindings, so `zvm_after_init` in `vi-mode.zsh` puts Tab, Ctrl-R and the prompt hook back.
