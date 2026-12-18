# WIP: Starship prompt that mimics the old powerlevel10k prompt

Status (2026-12-19, project folders added): **done, waiting for approval to switch the live shell.**
The files are in chezmoi and applied to `~/.config`, but `~/.zshrc` doesn't load
them, so the live prompt is unchanged.

## Files

- [`home/.chezmoitemplates/starship.toml`](../home/.chezmoitemplates/starship.toml):
  the config, rendered twice. `~/.config/starship.toml` is the full prompt.
  `~/.config/starship-narrow.toml` drops line 1's right side; the helper picks
  it when even the shortened line can't fit, as p10k hides its right side then.
- [`home/private_dot_config/zsh/starship-p10k.zsh.tmpl`](../home/private_dot_config/zsh/starship-p10k.zsh.tmpl)
  → `~/.config/zsh/starship-p10k.zsh`. This zsh helper works out what starship
  can't, sends it to starship as `STAR_*` env vars, then runs `starship init zsh`.
  - Status text: `✔`, `1 ✘`, `INT ✘`, `0|1|0 ✔`.
  - Duration in p10k format (`1m 1s`).
  - Path: p10k anchors, plus shortening to unique prefixes when the line won't fit.
  - Directory icons, and the lock icon when the folder isn't writable.
  - Git: detached `#tag` / `@hash`, and `wip`.
  - `user@host` over SSH or as root.
  - Python venv / conda name, nodeenv, `nix-shell`, and the `chezmoi cd` icon.
  - The transient prompt.
- To switch: replace the p10k lines in `home/dot_zshrc` with
  `source ~/.config/zsh/starship-p10k.zsh`, then add `starship` to the Brewfile.

## Old config

- Source: `/Volumes/Macintosh HD/Users/oldfatcrab/.config/zsh/.p10k.zsh`, rendered
  from the old chezmoi `home/dot_config/zsh/dot_p10k.zsh.tmpl`.
- Layout: classic style, two lines, segments on surface0, a `─` gap, `❯` on
  line 2, a transient prompt and an instant prompt.

## Colors (Bicerin)

The p10k config already used Bicerin hex colors:

| Colors | Used for |
| --- | --- |
| surface0 | Background |
| text | Apple icon |
| teal | Path, job icon |
| sky | Anchor folders |
| subtext0 | Shortened folders, duration |
| green, red | `✔`/`✘`, `❯` |
| blue | Time |
| yellow | `user@host` |

The git part used fixed 256-color numbers. I kept them as they are, so the look
matches exactly. Their nearest Bicerin colors:

| 256-color | Used for | Near Bicerin color |
| --- | --- | --- |
| 76 | Branch | green |
| 178 | Modified, wip | yellow |
| 39 | Untracked | sapphire/blue |
| 196 | Conflicts, merge | red |
| 246 | Separators | overlay1/2 |
| 248 | Separators | overlay1/2 |

Switching them to Bicerin would be a one-line change each.

## How it was compared

Two Rex panes side by side, each running an isolated zsh with `ZDOTDIR` set:

- p10k pane: [`wip-starship/p10k.zshrc`](wip-starship/p10k.zshrc) plus a copy of the old `.p10k.zsh`.
- starship pane: [`wip-starship/star.zshrc`](wip-starship/star.zshrc), which sources the
  applied helper.

Scripts:

- [`scen.sh`](wip-starship/scen.sh) runs the same command in both panes.
- [`cmp.py`](wip-starship/cmp.py) diffs every cell (glyph, fg, bg, bold) from
  `rex capture --format html`.
- In `scen.sh` output, "DIFF CELLS: 1" means only the invisible last cell
  differs. With a background job, the job's PID line differs too.

To recreate: symlink a temp dir to `/tmp/pl` and copy the files in. Then open the
panes with `rex new … --env ZDOTDIR=…`, write their ids to `/tmp/pl/ids.sh`, and
build git fixtures with plain `git init/clone/commit`.

## Result: cell-identical

- **Folders**: home, `/`, `/usr` (lock icon), a folder name with a space, and a
  long path that gets shortened.
- **Git repos**:
  - clean, staged, stash, ahead + dirty + untracked, behind, diverged
  - detached at a tag, detached at a commit, merge conflict, wip commit
- **Exit codes**: `false`, `(exit 200)`, a signal, and pipelines.
- **Right side**: duration (4s, 1m 1s), background jobs, `user@host` over SSH,
  and the transient prompt.

Screenshots (left p10k, right starship) are in [`wip-starship/shots/`](wip-starship/shots/):

1. home
2. git dirty + ahead
3. git clean
4. long path
5. failed command
6. slow command + job
7. merge + pipeline + transient

## Project folders (added 2026-12-19)

Mock projects in `/tmp/pl/proj`, one per type:

- node (package.json), python (pyproject.toml), go (go.mod), rust (Cargo.toml)
- java (pom.xml), ruby (Gemfile), php (composer.json)
- deno, bun, docker (Dockerfile), terraform (*.tf + .terraform)
- `.python-version`, `.node-version`, `.tool-versions`

p10k shows **no language segment** for any of them. The old config's right side
has only version-manager segments (asdf, pyenv, nvm, rbenv, …), not
node_version, go_version and the like, and those managers aren't installed.
The only effect is the folder anchor: the project root is drawn bold. Starship
shows the same, because it only draws the modules its format names. All 14
folders, and a subfolder of a node project, are cell-identical.

Segments that come from environment variables, all cell-identical:

| Segment | Shown when | Shows |
| --- | --- | --- |
| Python venv | A venv is active | Its name: the cfg `prompt`, else the folder, or the parent folder for a generic name like `.venv` |
| conda | `CONDA_PREFIX` is set | The env name |
| nodeenv | `NODE_VIRTUAL_ENV` is set | Its name |
| nix-shell | In a `pure` / `impure` nix shell | The shell type |
| chezmoi | `CHEZMOI` is set (inside `chezmoi cd`) | Icon only |

All of the above at once doesn't fit an 86-column pane. p10k then shortens the
path and hides line 1's right side; starship now does the same.

Can't compare without installing tools (I didn't install anything):

- **Needs the tool**: asdf, pyenv, goenv, nodenv, nvm, rbenv, rvm, fvm, luaenv,
  jenv, plenv, perlbrew, phpenv, scalaenv, haskell_stack, direnv, and terraform
  (p10k shows the workspace only when `terraform` is installed).
- **Shown only while typing a command**: kubecontext, aws, azure, gcloud.
  Starship can't show a segment while you type.
- **Shown when you're inside that program**: toolbox, nordvpn, ranger, yazi,
  nnn, lf, xplr, vim_shell, midnight_commander, todo, timewarrior, taskwarrior,
  per_directory_history.

Pictures 08, 11 and 12 in `shots/` show the node project, the narrow pane and
the project types. Each is drawn from `rex capture` HTML by headless Chrome
([`shot.sh`](wip-starship/shot.sh)), because the full-screen approval for a real
screenshot got no answer. Chrome draws some Nerd Font icons cropped, and
differently on each side, even where the cells are identical. So I left out
the venv/conda/nix pictures, which would show differences that aren't in Rex.

## Known differences

- **No instant prompt.** Starship has nothing like it, so the first prompt waits
  for zsh to start.
- **Extra time per prompt.** The helper adds ~8 ms inside a git repo and ~1 ms
  outside.
- **SHA-256 repos.** p10k shows no git info in SHA-256 repos such as ai-os,
  because gitstatusd can't read them. Starship does show it.
- **Language and tool segments not tested.** p10k's right-side segments for
  virtualenv, nvm, asdf, kubectl and so on weren't tried, because none of those
  tools are set up here. Starship's own modules would show them in their own
  style.
- **`IN_NIX_SHELL` with another value.** If it's set to anything but
  pure/impure, p10k shows the nix icon alone and starship shows nothing.
- **Custom `STARSHIP_CONFIG`.** The helper takes over this variable to switch to
  the narrow config, so a value you set yourself is ignored.
- **Path budget.** The path shortener caps the folder at 80 columns, like
  p10k's 40-column minimum for typing. A pane narrower than ~60 columns was not
  tried.
