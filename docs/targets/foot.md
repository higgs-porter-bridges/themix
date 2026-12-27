# Foot

Themes the Foot Wayland terminal emulator.

- **Target:** `themix.targets.foot`
- **Modes:** `nixos` (default), `wrapper`, `hjem`, `none`
- **Auto-enable:** when `programs.foot.enable = true`
- **Reads:** `themix.fonts.monospace`, `themix.opacity.terminal`

## What it sets

Background, foreground, selection, 16-color palette (`regular0`..`7`, `bright0`..`7`), `main.font`, and `colors.alpha`.

## Modes

- **NixOS (`nixos`):** sets `programs.foot.settings` with `lib.mkDefault` (writes `/etc/xdg/foot/foot.ini`).
- **Wrapper (`wrapper`):** `config.themix.wrapperModules.foot` sets `settings` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/foot/themix.ini`. Include manually in `foot/foot.ini`:
  ```ini
  include=~/.config/foot/themix.ini
  ```
  With `autoInclude = true`, prepends `include=<store path>` to `foot/foot.ini`.
- **Output:** `config.themix.targets.foot.output.{colors,settings,configFile,wrapperModule}`.

## Options

Under `themix.targets.foot`:

- `applyFonts` (default: `true`) - apply `themix.fonts.monospace`.
- `applyOpacity` (default: `true`) - apply `themix.opacity.terminal`.
