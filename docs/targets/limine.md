# Limine

Themes the Limine bootloader menu and graphical terminal.

- **Target:** `themix.targets.limine`
- **Modes:** `nixos` (default), `none`
- **Auto-enable:** when `boot.loader.limine.enable = true`

## What it sets

- Menu backdrop color
- Branding and help text accent colors
- Graphical terminal background, foreground, bright foreground, and 16-color palette

## Modes

- **NixOS (`nixos`):** sets `boot.loader.limine.style.{backdrop,interface,graphicalTerminal}` with `lib.mkDefault`.
- **Output:** `config.themix.targets.limine.output.style`.
