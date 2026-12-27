# Mako

Themes the Mako Wayland notification daemon.

- **Target:** `themix.targets.mako`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)
- **Reads:** `themix.fonts.sansSerif`

## What it sets

Background, text, border, progress bar color, font (when `fonts.sansSerif` is configured), and a red border under `[urgency=high]` in the config file.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.mako` sets `settings` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/mako/themix`. With `autoInclude = true`, also writes `~/.config/mako/config` with `lib.mkDefault`.
- **Output:** `config.themix.targets.mako.output.{settings,configText,configFile,wrapperModule}`.

## Notes

The `[urgency=high]` red border rule is included in `mako/themix` (`output.configFile`), not in `wrapperModule.settings`.
