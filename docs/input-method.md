# Chinese input: Squirrel (Rime) with rime-frost (白霜拼音)

Full pinyin, set up to work like Sogou. macOS only.

| File | What it does |
|---|---|
| `home/.chezmoiexternal.toml` | Downloads [rime-frost](https://github.com/gaboolic/rime-frost) at a fixed version and checks its checksum |
| `home/private_Library/Rime/default.custom.yaml` | Keys, page size, rime-frost full pinyin only |
| `home/private_Library/Rime/rime_frost.custom.yaml` | Grammar model |
| `home/private_Library/Rime/squirrel.custom.yaml.tmpl` | Horizontal window in Bicerin colors |
| `home/run_onchange_after_rime.sh.tmpl` | Tells Squirrel to rebuild after any of these change |

- **Keys**: Shift switches Chinese and English (letters already typed go in as they are). `-` `=` and `,` `.` turn pages. `[` `]` pick the first or last character of a word. F4 opens the menu. `` ` `` types a plain backtick; after some pinyin it looks characters up by their parts.
- **Update rime-frost**: put the new version and the checksum from its GitHub release in `.chezmoiexternal.toml`, then `chezmoi apply`.
- **Another scheme**: change the download and `schema_list`.
- **Personal data** (`*.userdb`, `sync/`, `build/`, `user.yaml`, `installation.yaml`) stays in `~/Library/Rime` and never goes in this repo.
- **Grammar model**: [RIME-LMDG](https://github.com/amzxyz/RIME-LMDG) (384 MB, downloaded by `.chezmoiexternal.toml`, not in git), switched on in `rime_frost.custom.yaml`. Its author replaces the file in place, so a checksum error in `chezmoi apply` means a newer one is out: copy the new sha256. In my test of 30 everyday sentences (2026-12-20) rime-frost got 27 right, with this model and with its own small one; rime-ice, which I used for an hour before, got 28 without a model and 26 with it. To turn it off, delete `rime_frost.custom.yaml` from the repo and from `~/Library/Rime`.
- **Nothing happens when typing**: macOS did not start Squirrel. Run `open "/Library/Input Methods/Squirrel.app"`, or log out and back in (needed once after installing).
