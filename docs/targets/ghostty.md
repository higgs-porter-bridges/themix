# Ghostty

Themes the Ghostty terminal emulator.

- **Target:** `themix.targets.ghostty`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)
- **Reads:** `themix.fonts.monospace`, `themix.opacity.terminal`

## What it sets

Background, foreground, cursor, selection, 16-color `palette`, `font-family`/`font-size`, and `background-opacity`.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.ghostty` sets `settings` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/ghostty/themes/themix` (colors only) and `~/.config/ghostty/themix.conf` (colors, font, and opacity). Include manually in `ghostty/config`:
  ```ini
  config-file = ?themix.conf
  ```
  Or for colors only:
  ```ini
  theme = themix
  ```
  With `autoInclude = true`, prepends `config-file = ?themix.conf` to `ghostty/config`.
- **Output:** `config.themix.targets.ghostty.output.{colorSettings,settings,themeFile,configFile,wrapperModule}`.

## Options

Under `themix.targets.ghostty`:

- `applyFonts` (default: `true`) - apply `themix.fonts.monospace` to `themix.conf` and `wrapperModule`.
- `applyOpacity` (default: `true`) - apply `themix.opacity.terminal` to `themix.conf` and `wrapperModule`.
