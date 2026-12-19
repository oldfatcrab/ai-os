# Bicerin palette

Bicerin is my own color palette: Catppuccin **Frappé accents, made a bit darker
and more saturated**, on the stock Catppuccin **Mocha** neutrals (text,
overlays, surfaces, base). It is not an official Catppuccin flavor.

## Single source of truth

[`themes/bicerin.toml`](../themes/bicerin.toml) holds every hex value once,
in `[colors]`. The other tables (`[ui]`, `[terminal]`, `[syntax]`, `[editor]`)
only name a color from `[colors]` for a role.

Configs never copy hex values. A chezmoi template loads the palette and picks
roles:

```gotemplate
{{- $p := include "../themes/bicerin.toml" | fromToml -}}
background = {{ index $p.colors $p.terminal.background }}
```

Current consumers:

| Rendered file | Template |
| --- | --- |
| `~/.config/rex/themes/bicerin` (Ghostty theme format, imported into Rex) | `home/private_dot_config/rex/themes/bicerin.tmpl` |
| `~/.config/nvim/lua/plugins/bicerin.lua` (recolors Catppuccin Mocha) | `home/private_dot_config/nvim/lua/plugins/bicerin.lua.tmpl` |
| bat, btop, carapace, delta, ripgrep, vivid, zsh | the other `.tmpl` files in `home/private_dot_config/` |

To add an app: write its config as a `.tmpl` that reads the palette like the
one above, run `chezmoi diff`, then `chezmoi apply`.

Bicerin is dark only, so Rex is set to always dark. A light variant, based on
Catppuccin Latte (Catppuccin's only light flavor), is planned, not done yet.

## How the colors were derived

Why: Catppuccin's dark accents are light pastels, so on a dark background
syntax colors can read as near-white variants of each other. The goal is
telling accents apart, not just contrast against the background.

1. **Neutrals**: stock Catppuccin Mocha, unchanged
   (text → subtext → overlay → surface → base → mantle → crust).
2. **Accents**: start from Catppuccin Frappé and transform each in OKLCH
   (perceptual lightness L, chroma C, hue h; HSL is not perceptually uniform):

   ```text
   L' = L_mean + 1.35 * (L - L_mean) - 0.05   # spread lightness, slightly darker
   C' = 1.50 * C                              # more saturated
   h' = h                                     # keep the hue
   ```

3. **Terminal bright colors (ANSI 9–14)**, used for bold text: a separate,
   deeper ramp (`crimson`, `moss`, `ochre`, `cornflower`, `orchid`,
   `verdigris`) derived from ANSI 1–6:

   ```text
   L' = 0.88 * L,  C' = C + 0.035,  h' = h + 2°
   ```

   So bold differs from normal by color, not only weight (needs "bold uses
   bright colors" on in the terminal).

Out-of-gamut results were mapped or clipped to sRGB. The formulas explain the
values; they are not a generator. The hex values in the TOML are the truth.

## Rules for changes

- Prefer telling colors apart over matching upstream exactly.
- Change lightness and chroma before hue.
- Never apply the accent transform to the neutrals.
- Don't fix contrast by just making things brighter; no neon.
- Judge a change across the whole palette (syntax and UI), not one hex value.

## Credits

The Frappé and Mocha colors, their hues and relationships, and the role names
come from [Catppuccin](https://github.com/catppuccin/catppuccin) (MIT) and its
[style guide](https://github.com/catppuccin/catppuccin/blob/main/docs/style-guide.md).
Bicerin only adds the lightness/chroma transform and the pairing with Mocha.
Ported from my previous dotfiles repo, where it was decided on 2026-09-06
(accents) and 2026-09-10 (bright ramp).
