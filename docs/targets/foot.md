# Foot

Themes the Foot Wayland terminal emulator with your palette, monospace font, and optional background opacity.

| | |
| --- | --- |
| **Target name** | `foot` |
| **Modes** | `nixos` (default), `wrapper`, `hjem`, `none` |
| **Auto-enabled** | When `programs.foot.enable = true` |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |
| **Also uses** | `themix.fonts.monospace`, `themix.opacity.terminal` |

## What gets themed

- Background, foreground, and selection colors
- Normal and bright 16-color terminal palette (`regular0`–`7`, `bright0`–`7`)
- Monospace font family and size (when configured)
- Background opacity (`alpha`, when configured)

## How to enable

With `themix.autoEnable = true`, `foot` turns on automatically whenever `programs.foot.enable = true` is set in NixOS. To enable it manually:

```nix
themix.targets.foot.enable = true;
```

## Ways to use it

### NixOS (default)

Sets `programs.foot.settings` with low priority (writing `/etc/xdg/foot/foot.ini`), so any option you set directly in `programs.foot.settings` still wins. No files are written into your home directory.

### Wrapper

Available at `config.themix.wrapperModules.foot`, applying `settings` with low priority so your overrides win cleanly. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/foot/themix.ini` without touching your `foot.ini`.

To load it from your own `foot/foot.ini`, add:

```ini
include=~/.config/foot/themix.ini
```

With `autoInclude = true`, themix prepends an `include=` line pointing at the generated store file to `foot/foot.ini`.

### Pure output

Available at `config.themix.targets.foot.output` (`colors`, `settings`, `configFile`, and `wrapperModule`).

## Options

All live under `themix.targets.foot`:

- `applyFonts` (default: `true`) — apply `themix.fonts.monospace` when configured.
- `applyOpacity` (default: `true`) — apply `themix.opacity.terminal` when configured.

---

[← All targets](README.md) · [Docs home](../README.md)
