# Starship

Defines a named `themix` palette for Starship without modifying prompt modules or layout.

- **Target:** `themix.targets.starship`
- **Modes:** `nixos` (default), `wrapper`, `hjem`, `none`
- **Auto-enable:** when `programs.starship.enable = true`

## What it sets

`palette = "themix"` and `[palettes.themix]` containing `bg0`, `background`, `surface`, `hover`, `border`, `selection`, `fg0`, `foreground`, `secondary`, `muted`, `accent`, `on_accent`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `orange`, and `pink`.

## Modes

- **NixOS (`nixos`):** sets `programs.starship.settings.{palette,palettes.themix}` with `lib.mkDefault`. NixOS points `STARSHIP_CONFIG` at the generated file unless `~/.config/starship.toml` exists.
- **Wrapper (`wrapper`):** `config.themix.wrapperModules.starship` sets `settings.{palette,palettes.themix}` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/starship/themix.toml`. With `autoInclude = true`, writes `~/.config/starship.toml` directly (via `lib.mkDefault`).
- **Output:** `config.themix.targets.starship.output.{palette,settings,configFile,wrapperModule}`.

## Notes

Starship does not support file includes. If you want to combine your own prompt layout with the `themix` palette, use `programs.starship.settings` or the wrapper module.
