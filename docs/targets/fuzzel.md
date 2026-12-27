# Fuzzel

Themes the Fuzzel Wayland launcher.

- **Target:** `themix.targets.fuzzel`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)
- **Reads:** `themix.fonts.sansSerif`

## What it sets

Opaque colors for background, text, input, prompt, placeholder, matches, selection, counter, and border, plus `main.font` when `fonts.sansSerif` is configured.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.fuzzel` sets `settings` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/fuzzel/themix.ini`. Include manually in `fuzzel/fuzzel.ini`:
  ```ini
  include=~/.config/fuzzel/themix.ini
  ```
  With `autoInclude = true`, prepends `include=<store path>` to `fuzzel/fuzzel.ini`.
- **Output:** `config.themix.targets.fuzzel.output.{settings,configFile,wrapperModule}`.
