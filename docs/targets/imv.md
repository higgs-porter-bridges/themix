# imv

Themes the `imv` image viewer background and overlay.

- **Target:** `themix.targets.imv`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)
- **Reads:** `themix.fonts.sansSerif`

## What it sets

`background`, `overlay_background_color`, `overlay_text_color`, and `overlay_font` (defaults size to `10` if `sansSerif.size` is unset).

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.imv` sets `env.imv_config` to the generated file with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/imv/themix` (usable via `imv -c ~/.config/imv/themix` or `imv_config`). With `autoInclude = true`, writes `~/.config/imv/config` via `lib.mkDefault`.
- **Output:** `config.themix.targets.imv.output.{options,configFile,wrapperModule}`.
