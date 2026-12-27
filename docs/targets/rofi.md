# Rofi

Themes the Rofi launcher.

- **Target:** `themix.targets.rofi`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)

## What it sets

Palette variables (`bg`, `bg-alt`, `fg`, `fg-alt`, `accent`, `on-accent`, `selection`, `border-color`, `urgent`), window border, and selected/urgent element colors.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.rofi` sets `theme` to the generated `.rasi` file with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/rofi/themix.rasi`. Load manually in `rofi/config.rasi`:
  ```rasi
  @theme "themix"
  ```
  With `autoInclude = true`, prepends `@theme "themix"` to `rofi/config.rasi`.
- **Output:** `config.themix.targets.rofi.output.{rasiText,themeFile,wrapperModule}`.
