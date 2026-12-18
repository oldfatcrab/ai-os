# WIP: Starship prompt that mimics the old powerlevel10k prompt

Checkpoint so the work can resume in a fresh session. Not applied to the live
shell; the user must approve before switching.

## Done

- Rex agent skill for Claude: already installed and current (`rex skill status`).
- `brew install powerlevel10k starship` (p10k 1.21.0, starship 1.28.0). Trial only,
  **not** in the Brewfile.
- Old p10k config: `/Volumes/Macintosh HD/Users/oldfatcrab/.config/zsh/.p10k.zsh`
  (rendered from the old chezmoi `home/dot_config/zsh/dot_p10k.zsh.tmpl`).
  Style: classic, two lines, segments on `#313244` (Bicerin surface0) with
  powerline separators, `─` gap on line 1, prompt char `❯` on line 2, transient
  prompt, instant prompt.
  - Left: os_icon, dir (truncate_to_unique, anchors bold), vcs (custom
    `my_git_formatter` with 256-colors 76/178/39/196/248).
  - Right (line 1): status, command_execution_time (≥3 s, "1m 5s"), background_jobs,
    language/env segments (none active here), context (only root/SSH), time.
- Starship draft in [`wip-starship/`](wip-starship/):
  - `starship.toml`: the config (colors still literal hex, not yet a template).
  - `prompt.zsh`: zsh helpers starship can't do alone, exporting env vars that
    starship shows with `env_var` modules:
    status text (`✔`, `1 ✘`, `INT ✘`, `0|1 ✘`), duration in p10k format, path split
    into styled pieces (anchors / plain / shortened), p10k dir icons, git detached
    `#tag`/`@hash` and `wip`, transient prompt.

## How the comparison works

Two Rex panes side by side, isolated shells (no user dotfiles):

```sh
L=<any temp dir>; ln -sfn $L /tmp/pl            # short path, used in configs
mkdir -p $L/p10k $L/star; touch $L/p10k/.zshenv $L/star/.zshenv
cp "/Volumes/Macintosh HD/Users/oldfatcrab/.config/zsh/.p10k.zsh" $L/p10k/.p10k.zsh
cp docs/wip-starship/p10k.zshrc $L/p10k/.zshrc   # edit its path to $L/p10k/.p10k.zsh
cp docs/wip-starship/star.zshrc $L/star/.zshrc
cp docs/wip-starship/{prompt.zsh} $L/star/; cp docs/wip-starship/{starship.toml,cmp.py,scen.sh,both.sh} $L/
rex new promptlab --json -c $L --env ZDOTDIR=$L/p10k -- zsh -i      # pane A
rex split -s <session> -b <A> --split=right --json -c $L --env ZDOTDIR=$L/star -- zsh -i   # pane B
printf 'S=..\nA=..\nB=..\n' > /tmp/pl/ids.sh
```

- `scen.sh "cmd" ...`: clears both panes, runs each command in both, then
  `cmp.py` diffs them **cell by cell** (glyph, fg, bg, bold) from
  `rex capture --format html`. "DIFF CELLS: 1" = only the invisible trailing
  cell; a differing clock second is timing noise.
- Git fixtures: `/tmp/pl/repo` (ahead 2, modified, untracked) and `/tmp/pl/g/*`
  (clean, staged, stash, behind, diverged, detached at tag, detached hash,
  merge conflict, wip commit) built with plain `git init/clone/commit`.
- Screenshots: Rex terminal text only shows when Rex is in front, so use
  computer-use full-screen control (approved by the user) and zoom.

## Matching cell for cell (2026-12-18)

home `~`, `/`, `/usr` (lock icon), `/tmp/pl/long/...` (fits), git repo
dirty+ahead, clean, staged, stash, behind, diverged, detached tag, detached
hash, merge conflict, wip, `false`, `(exit 200)`, signal (`INT ✘`), pipes
(`0|1|0 ✔`, `0|1 ✘`, `1|1 ✘`), `sleep 4` (4s), `sleep 61` (1m 1s),
background job icon, transient prompt lines.

## Open

1. Long path that does not fit (`/tmp/pl/long/alpha/.../nu` in an 86-column
   pane): p10k shortens middle folders to unique prefixes; the starship port of
   that (`_star_dir` "need" calculation) still shortens too little, so the
   line wraps. Debug `need` (measure of line 1 via `starship prompt`).
2. Not ported yet: context `user@host` (root/SSH only), virtualenv and other
   language segments (tools not installed here), vi-mode prompt chars
   (`vimcmd_symbol` set, untested).
3. p10k shows no git info in `~/workspaces/ai-os` (its gitstatusd can't read
   SHA-256 repos); starship shows it. Intentional difference.
4. Then: side-by-side screenshots per situation, convert to chezmoi
   (`home/private_dot_config/starship.toml.tmpl` with Bicerin colors from
   `themes/bicerin.toml`, helper as `~/.config/zsh/...`), measure prompt speed,
   docs, commit, report. Do not switch the live shell without approval.
