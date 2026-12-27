# Ly

Themes the Ly terminal display manager.

- **Target:** `themix.targets.ly`
- **Modes:** `nixos` (default), `none`
- **Auto-enable:** when `services.displayManager.ly.enable = true`

## What it sets

Background, foreground, border, and error colors (`bg`, `fg`, `border_fg`, `error_bg`, `error_fg`).

## Modes

- **NixOS (`nixos`):** sets `services.displayManager.ly.settings` with `lib.mkDefault`.
- **Output:** `config.themix.targets.ly.output.settings`.

## Notes

Values use the Ly 1.5+ 32-bit format (`0x00RRGGBB`, with `0x01RRGGBB` bold for `error_fg`).
