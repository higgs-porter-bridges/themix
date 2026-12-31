# Strata

Themes the Strata file manager.

- **Target:** `themix.targets.strata`
- **Modes:** `hjem` (default), `none`
- **Auto-enable:** when `programs.strata.enable = true`

## What it sets

Generates a custom Strata TOML theme mapping semantic UI colors (`background`, `surface`, `text`, `accent`, `danger`, `muted`, `highlight`, `border`, `dim_text`) and code-preview syntax tokens (`syntax_keyword`, `syntax_string`, `syntax_constant`, `syntax_type`, `syntax_preprocessor`).

## Modes

- **Hjem (`hjem`):** always links `~/.config/strata/themes/themix.toml` (Strata watches symlink targets and reloads changes live). With `hjem.autoInclude = true`, activates the theme automatically based on `activation`:
  - `"settings"` *(default)*: prepends `mode = "theme"` and `theme = "themix"` to `xdg.config.files."strata/settings.toml".text` so it composes with declarative user settings.
  - `"override-default"`: links `~/.config/strata/themes/tokyo-night.toml` to the generated theme, overriding Strata's hardcoded default theme ID while keeping `settings.toml` writable for runtime UI/shortcut toggles.
- **Output:** `config.themix.targets.strata.output.{themeData,themeFile,settingsSnippet}`.

## Options

- `themix.targets.strata.activation` (default: `"settings"`): `"settings"` or `"override-default"`.
- `themix.targets.strata.hjem.autoInclude` (default: inherits `themix.hjem.autoInclude`): toggle automatic theme activation in Hjem.
