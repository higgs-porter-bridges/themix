# Alacritty

Themes the Alacritty terminal emulator.

- **Target:** `themix.targets.alacritty`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)
- **Reads:** `themix.fonts.monospace`, `themix.opacity.terminal`

## What it sets

Primary background/foreground, cursor, selection, normal and bright 16-color palette, monospace font family/size, and `window.opacity`.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.alacritty` sets `settings` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/alacritty/themix.toml`. Import manually in `alacritty/alacritty.toml`:
  ```toml
  [general]
  import = ["~/.config/alacritty/themix.toml"]
  ```
  With `autoInclude = true`, writes `alacritty/alacritty.toml` importing the generated file (via `lib.mkDefault`).
- **Output:** `config.themix.targets.alacritty.output.{settings,configFile,includeFile,wrapperModule}`.

## Options

Under `themix.targets.alacritty`:

- `applyFonts` (default: `true`) - apply `themix.fonts.monospace`.
- `applyOpacity` (default: `true`) - apply `themix.opacity.terminal`.
