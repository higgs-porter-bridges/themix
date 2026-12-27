# Kitty

Themes the Kitty terminal emulator with your palette, tabs, borders, monospace font, and optional background opacity.

| | |
| --- | --- |
| **Target name** | `kitty` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |
| **Also uses** | `themix.fonts.monospace`, `themix.opacity.terminal` |

## What gets themed

- Background, foreground, cursor, and selection colors (with readable selected text)
- Active and inactive window borders
- Active and inactive tab bar colors
- Full 16-color terminal palette (`color0`–`color15`)
- Monospace font family and size (when configured)
- Background opacity (when configured)

## How to enable

With `themix.autoEnable = true`, `kitty` is already on. To enable it manually:

```nix
themix.targets.kitty.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.kitty`, applying `settings` with low priority so your overrides win cleanly. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/kitty/themix.conf` without touching your `kitty.conf`.

To load it from your own `kitty/kitty.conf`, add:

```conf
include themix.conf
```

With `autoInclude = true`, themix prepends `include themix.conf` to `kitty/kitty.conf`.

### Pure output

Available at `config.themix.targets.kitty.output` (`settings`, `confText`, `configFile`, and `wrapperModule`).

## Options

All live under `themix.targets.kitty`:

- `applyFonts` (default: `true`) — apply `themix.fonts.monospace` when configured.
- `applyOpacity` (default: `true`) — apply `themix.opacity.terminal` when configured.

---

[← All targets](README.md) · [Docs home](../README.md)
