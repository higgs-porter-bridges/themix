# Console

Themes the Linux TTY 16-color palette.

- **Target:** `themix.targets.console`
- **Modes:** `nixos` (default), `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)

## What it sets

All 16 normal and bright ANSI colors for `console.colors`.

## Modes

- **NixOS (`nixos`):** sets `console.colors` with `lib.mkDefault`.
- **Output:** `config.themix.targets.console.output.colors` (16 hex strings without `#`).
