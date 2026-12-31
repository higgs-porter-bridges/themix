# Strata

Themes the Strata file manager.

- **Target:** `themix.targets.strata`
- **Modes:** `hjem` (default), `none`
- **Auto-enable:** when `programs.strata.enable = true`

## What it sets

Generates a custom Strata TOML theme mapping semantic UI colors (`background`, `surface`, `text`, `accent`, `danger`, `muted`, `highlight`, `border`, `dim_text`) and code-preview syntax tokens (`syntax_keyword`, `syntax_string`, `syntax_constant`, `syntax_type`, `syntax_preprocessor`).

## Modes

- **Hjem (`hjem`):** links `~/.config/strata/themes/themix.toml`. Select `<name> (themix)` under **Settings -> Appearance -> Your themes** (or set `theme = "themix"` in `~/.config/strata/settings.toml`). Strata watches the symlink target and reloads changes live.
- **Output:** `config.themix.targets.strata.output.{themeData,themeFile}`.
