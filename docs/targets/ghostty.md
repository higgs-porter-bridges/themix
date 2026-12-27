# Ghostty

Themes the Ghostty terminal emulator with your palette, monospace font, and optional background opacity.

| | |
| --- | --- |
| **Target name** | `ghostty` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |
| **Also uses** | `themix.fonts.monospace`, `themix.opacity.terminal` |

## What gets themed

- Background, foreground, cursor, and selection colors
- Full 16-color terminal palette (`palette = 0` through `15`)
- Monospace font family and size (when configured)
- Background opacity (when configured)

## How to enable

With `themix.autoEnable = true`, `ghostty` is already on. To enable it manually:

```nix
themix.targets.ghostty.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.ghostty`, applying `settings` with low priority so your own tweaks win cleanly. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes **two** standalone files without touching your `ghostty/config`:

- `~/.config/ghostty/themes/themix` — colors only (for picking `theme = themix`)
- `~/.config/ghostty/themix.conf` — colors, font, and opacity together

To load the full theme in your own `ghostty/config`, add:

```ini
config-file = ?themix.conf
```

Or if you only want the colors (and handle fonts/opacity yourself):

```ini
theme = themix
```

With `autoInclude = true`, themix prepends `config-file = ?themix.conf` to `ghostty/config`.

### Pure output

Available at `config.themix.targets.ghostty.output` (`colorSettings`, `settings`, `themeFile`, `configFile`, and `wrapperModule`).

## Options

All live under `themix.targets.ghostty`:

- `applyFonts` (default: `true`) — apply `themix.fonts.monospace` to `themix.conf` and the wrapper module.
- `applyOpacity` (default: `true`) — apply `themix.opacity.terminal` to `themix.conf` and the wrapper module.

---

[← All targets](README.md) · [Docs home](../README.md)
