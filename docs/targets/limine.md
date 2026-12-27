# Limine

Themes the Limine bootloader menu and its graphical terminal to match the rest of your system from the moment you power on.

| | |
| --- | --- |
| **Target name** | `limine` |
| **Modes** | `nixos` (default), `none` |
| **Auto-enabled** | When `boot.loader.limine.enable = true` |

## What gets themed

- Boot menu backdrop color
- Branding and help text accent colors
- Graphical terminal background, foreground, bright foreground, and full 16-color palette

## How to enable

With `themix.autoEnable = true`, `limine` turns on automatically whenever Limine is enabled in NixOS. To enable it manually:

```nix
themix.targets.limine.enable = true;
```

## Ways to use it

### NixOS (default)

Fills in `boot.loader.limine.style` (`backdrop`, `interface`, and `graphicalTerminal`) using low priority so your own tweaks still override any individual value.

### Pure output

Available at `config.themix.targets.limine.output.style`.

---

[← All targets](README.md) · [Docs home](../README.md)
