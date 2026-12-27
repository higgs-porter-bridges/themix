# Waybar

Exports `@define-color` CSS variables for Waybar without touching layout or widget rules.

- **Target:** `themix.targets.waybar`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)

## What it sets

`@define-color` variables for `bg0`, `background`, `surface`, `hover`, `border`, `selection`, `fg0`, `foreground`, `secondary`, `muted`, `accent`, `on_accent`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `orange`, and `pink`.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.waybar` prepends `@import "<store path>";` to `style.css`.
- **Hjem (`hjem`):** writes `~/.config/waybar/themix.css`. Import manually in `waybar/style.css`:
  ```css
  @import "themix.css";
  ```
  With `autoInclude = true`, prepends `@import "themix.css";` to `waybar/style.css`.
- **Output:** `config.themix.targets.waybar.output.{css,cssFile,wrapperModule}`.
