# Cursor

Installs the configured cursor theme and sets cursor environment variables and fallback icon config.

- **Target:** `themix.targets.cursor`
- **Modes:** `both` (default), `nixos`, `hjem`, `none`
- **Auto-enable:** when `themix.cursor` has `name`, `package`, or `size` set
- **Reads:** `themix.cursor`

## What it sets

- Cursor theme package in `environment.systemPackages`
- `XCURSOR_THEME`, `HYPRCURSOR_THEME`, `XCURSOR_SIZE`, `HYPRCURSOR_SIZE`
- `~/.icons/default/index.theme` inheriting the cursor name

## Modes

- **NixOS (`nixos`, `both`):** adds `cursor.package` to `environment.systemPackages` and sets the cursor variables in `environment.variables` with `lib.mkDefault`.
- **Hjem (`hjem`, `both`):** writes `~/.icons/default/index.theme` with `lib.mkDefault`.
- **Output:** `config.themix.targets.cursor.output.{package,name,size,variables,indexThemeFile}`.

## Notes

Configuring `themix.cursor` in a user's Hjem module also triggers `autoEnable` for that user even if NixOS does not set `themix.cursor`. `gtk` and `niri` also read `themix.cursor`.
