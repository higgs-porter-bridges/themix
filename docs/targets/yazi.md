# Yazi

Themes the Yazi terminal file manager.

- **Target:** `themix.targets.yazi`
- **Modes:** `nixos` (default), `wrapper`, `hjem`, `none`
- **Auto-enable:** when `programs.yazi.enable = true`

## What it sets

Manager list (`mgr`), tabs, mode badges (`normal`, `select`, `unset`), status bar permissions and progress, input boxes, picker, confirmation dialogs, `which` key hints, notifications, and help menu.

## Modes

- **NixOS (`nixos`):** sets `programs.yazi.settings.theme` with `lib.mkDefault` (built directly into the NixOS `yazi` package).
- **Wrapper (`wrapper`):** `config.themix.wrapperModules.yazi` sets `theme` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/yazi/flavors/themix.yazi/flavor.toml`. Enable manually in `yazi/theme.toml`:
  ```toml
  [flavor]
  dark = "themix"
  light = "themix"
  ```
  With `autoInclude = true`, writes `yazi/theme.toml` selecting the `themix` flavor (via `lib.mkDefault`).
- **Output:** `config.themix.targets.yazi.output.{settings,flavorFile,themeFile,flavorSelectorFile,wrapperModule}`.
