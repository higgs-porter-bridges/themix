# Niri

Themes the Niri Wayland compositor.

- **Target:** `themix.targets.niri`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)
- **Reads:** `themix.cursor`

## What it sets

- `cursor`: `xcursor-theme`, `xcursor-size` (when `themix.cursor` is set)
- `layout`: `background-color`, `focus-ring`, and `border` (active, inactive, urgent)
- `overview`: `backdrop-color`

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.niri` sets `settings.{cursor,layout,overview}` (omitted if empty).
- **Hjem (`hjem`):** writes `~/.config/niri/themix.kdl`. Include manually in `niri/config.kdl`:
  ```kdl
  include "themix.kdl"
  ```
  With `autoInclude = true`, prepends `include "themix.kdl"` to `niri/config.kdl`.
- **Output:** `config.themix.targets.niri.output.{cursor,settings,kdlText,kdlFile,wrapperModule}`.

## Options

- `themix.targets.niri.applyColors` (default: `true`) - emit `layout` and `overview` colors. Set to `false` to emit cursor settings only.

## Notes

Import `config.themix.wrapperModules.niri` before your own wrapper module overrides (`mergeWrapperModules` does this automatically) so your attributes take precedence.
