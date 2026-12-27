# Kitty

Themes the Kitty terminal emulator.

- **Target:** `themix.targets.kitty`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)
- **Reads:** `themix.fonts.monospace`, `themix.opacity.terminal`

## What it sets

Background, foreground, cursor, selection, active/inactive borders, active/inactive tabs, `color0`..`color15`, `font_family`/`font_size`, and `background_opacity`.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.kitty` sets `settings` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/kitty/themix.conf`. Include manually in `kitty/kitty.conf`:
  ```conf
  include themix.conf
  ```
  With `autoInclude = true`, prepends `include themix.conf` to `kitty/kitty.conf`.
- **Output:** `config.themix.targets.kitty.output.{settings,confText,configFile,wrapperModule}`.

## Options

Under `themix.targets.kitty`:

- `applyFonts` (default: `true`) - apply `themix.fonts.monospace`.
- `applyOpacity` (default: `true`) - apply `themix.opacity.terminal`.
