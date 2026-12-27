# btop

Themes the `btop` system monitor.

- **Target:** `themix.targets.btop`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)

## What it sets

Background (or empty for transparency), text, titles, highlights, selection, box borders, dividers, and gradients for temperature, CPU, memory, network, and processes.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.btop` prepends `color_theme = "<store path>"` to `btop.conf`.
- **Hjem (`hjem`):** writes `~/.config/btop/themes/themix.theme`. Pick `themix` inside btop's options menu, or enable `autoInclude = true` to prepend `color_theme = "themix"` to `btop/btop.conf`.
- **Output:** `config.themix.targets.btop.output.{entries,themeText,themeFile,wrapperModule}`.

## Options

- `themix.targets.btop.transparent` (default: `false`) - leave `main_bg` empty so `btop` inherits terminal transparency.

## Notes

`btop` writes back to `btop.conf` on exit. If you set `themix.hjem.autoInclude = true` globally, keep `themix.targets.btop.hjem.autoInclude = false;` to avoid read-only file errors.
