# Zathura

Themes Zathura's UI, highlights, notifications, and document recolor endpoints.

- **Target:** `themix.targets.zathura`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)

## What it sets

Default background/foreground, completion menu, index view, input bar, status bar, notifications (normal, warning, error), search highlights, and `recolor-lightcolor` / `recolor-darkcolor`.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.zathura` sets `settings` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/zathura/themix`. Include manually in `zathura/zathurarc`:
  ```conf
  include themix
  ```
  With `autoInclude = true`, prepends `include themix` to `zathura/zathurarc`.
- **Output:** `config.themix.targets.zathura.output.{settings,themeText,themeFile,wrapperModule}`.
