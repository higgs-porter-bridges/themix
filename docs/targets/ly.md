# Ly

Themes the Ly terminal display manager (login screen).

| | |
| --- | --- |
| **Target name** | `ly` |
| **Modes** | `nixos` (default), `none` |
| **Auto-enabled** | When `services.displayManager.ly.enable = true` |

## What gets themed

- Background and foreground text
- Box border color
- Login error message background and bold red text

## How to enable

With `themix.autoEnable = true`, `ly` turns on automatically whenever Ly is enabled in NixOS. To enable it manually:

```nix
themix.targets.ly.enable = true;
```

## Ways to use it

### NixOS (default)

Configures `services.displayManager.ly.settings` (`bg`, `fg`, `border_fg`, `error_bg`, and `error_fg`) with low priority so any setting you specify directly wins.

### Pure output

Available at `config.themix.targets.ly.output.settings`.

## Good to know

Colors are formatted for **Ly 1.5+** (`0x00RRGGBB` for normal text and `0x01RRGGBB` for bold error text).

---

[← All targets](README.md) · [Docs home](../README.md)
