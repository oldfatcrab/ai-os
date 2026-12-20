# Chinese input: Squirrel (Rime) with rime-ice

Full pinyin, set up to work like Sogou. macOS only.

| File | What it does |
|---|---|
| `home/.chezmoiexternal.toml` | Downloads [rime-ice](https://github.com/iDvel/rime-ice) at a fixed version and checks its checksum |
| `home/private_Library/Rime/default.custom.yaml` | Keys, page size, rime-ice full pinyin only |
| `home/private_Library/Rime/squirrel.custom.yaml.tmpl` | Horizontal window in Bicerin colors |
| `home/run_onchange_after_rime.sh.tmpl` | Tells Squirrel to rebuild after any of these change |

- **Keys**: Shift switches Chinese and English (letters already typed go in as they are). `-` `=` and `,` `.` turn pages. `[` `]` pick the first or last character of a word. F4 opens the menu.
- **Update rime-ice**: put the new version and the checksum from its GitHub release in `.chezmoiexternal.toml`, then `chezmoi apply`.
- **Another scheme**: change the download and `schema_list`.
- **Personal data** (`*.userdb`, `sync/`, `build/`, `user.yaml`, `installation.yaml`) stays in `~/Library/Rime` and never goes in this repo. So do not add words to `custom_phrase.txt` there: it belongs to rime-ice.
- **Moving an old Luna Pinyin dictionary** (done 2026-12-20): `rime_dict_manager -b luna_pinyin`, turn the words into simplified characters, rename it to `rime_ice` in the header, then `rime_dict_manager -r`. Quit Squirrel first.
