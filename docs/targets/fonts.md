# Fonts

Installs configured font packages and sets fontconfig defaults.

- **Target:** `themix.targets.fonts`
- **Modes:** `nixos` (default), `none`
- **Auto-enable:** when any role in `themix.fonts` has `name` or `package` set
- **Reads:** `themix.fonts.{monospace,sansSerif,serif,emoji}`

## What it sets

- `fonts.packages` from every role that specifies `package`
- `fonts.fontconfig.defaultFonts` from every role that specifies `name`

## Modes

- **NixOS (`nixos`):** appends to `fonts.packages` and sets `fonts.fontconfig.defaultFonts` with `lib.mkDefault`.
- **Output:** `config.themix.targets.fonts.output.{packages,defaultFonts}`.

## Notes

Setting only `size` on a font role does not trigger auto-enable.
