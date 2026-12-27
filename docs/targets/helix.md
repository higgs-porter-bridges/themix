# Helix

Themes the Helix editor.

- **Target:** `themix.targets.helix`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)

## What it sets

UI elements (background, text, cursor, selection, line numbers, statusline modes, popups, menus, window splits), syntax highlighting, diff markers, and diagnostic underlines.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.helix` defines `themes.themix` and sets `settings.theme = "themix"` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/helix/themes/themix.toml`. Select manually in `helix/config.toml`:
  ```toml
  theme = "themix"
  ```
  With `autoInclude = true`, writes `helix/config.toml` setting `theme = "themix"` (via `lib.mkDefault`).
- **Output:** `config.themix.targets.helix.output.{theme,themeFile,configFile,wrapperModule}`.
