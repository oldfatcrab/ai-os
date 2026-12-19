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

Also: `l la ll llm lt lx tree` (zsh-eza), git aliases from Oh My Zsh (`gst`, `gco`, ...),
`batfind`, `batlog FILE`, and `z foo` to jump to a folder used before (`zi` to pick). `cd` is the plain one,
so a pasted `cd x && rm ...` can't land in a similar folder.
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

When the real `rg` prints to the terminal, the alias gives it `~/.config/ripgrep/config`: Bicerin
colors, nothing that changes results. The setting is not exported, so agents started from my
terminal don't inherit it.

To skip an alias yourself: `\grep foo` or `command grep foo`.

## Help in color

`--help` is colored by bat anywhere. `-h` is colored only when the whole line is `<command> -h`,
because it often means something else: in `psql -h localhost` it is the server to connect to.
Commands where even a bare `-h` isn't help (`psql`, `ssh`, `ls`, `du`, ...) are listed in
`_h_is_not_help` in `aliases.zsh`; add to it there.

Checked by `zsh -f tests/aliases.zsh`, also in CI.

## Agents

`~/.zshrc` stops at its first lines unless the shell is interactive, on a terminal, and neither
`AI_AGENT` nor `CLAUDECODE` is set. Claude Code sets both in the shells it runs commands in.

**Every agent runtime adapter must set `AI_AGENT`** (any value) in the environment of the shells
it starts. Nothing else depends on which agent it is. An agent that opens an interactive
terminal without it gets the colorful setup.

## Look

Everything is colored from `themes/bicerin.toml` ([palette.md](palette.md)): bat, btop, vivid
(`LS_COLORS`), carapace, fzf, ripgrep, delta, syntax highlighting.
fastfetch runs once per Rex or SSH terminal that is at least 110 columns wide.

## History

1,024,000 lines in `~/.zsh_history`, shared live between windows, repeats skipped. A line that
starts with a space is not saved.

## Git name and email

They live in the private repo, in `~/workspaces/ai-os-private/git/config`, which
`~/.config/git/config` includes. There, this public repo gets GitHub's noreply address and every
other repo the real one. Without the private repo, git refuses to commit rather than guess.
`~/.gitconfig` is read last, so keep name and email out of it.

## Order in .zshrc

compinit, carapace, fzf-tab, fzf, autosuggestions, prompt, aliases, syntax highlighting, vi mode.
fzf-tab must come after compinit and before the plugins that wrap keys. vi mode resets the key
bindings, so `zvm_after_init` in `vi-mode.zsh` puts Tab, Ctrl-R and the prompt hook back.
