# Alacritty

Themes the Alacritty terminal emulator with your palette, monospace font, and optional background opacity.

| | |
| --- | --- |
| **Target name** | `alacritty` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |
| **Also uses** | `themix.fonts.monospace`, `themix.opacity.terminal` |

## What gets themed

- Background, foreground, cursor, and selection colors (with readable selected text)
- Normal and bright 16-color terminal palette
- Monospace font family and size (when configured)
- Window background opacity (when configured)

## How to enable

With `themix.autoEnable = true`, `alacritty` is already on. To enable it manually:

```nix
themix.targets.alacritty.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.alacritty`, applying `settings` with low priority so your overrides win cleanly. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/alacritty/themix.toml` without touching your `alacritty.toml`.

To load it from your own `alacritty/alacritty.toml`, add:

```toml
[general]
import = ["~/.config/alacritty/themix.toml"]
```

With `autoInclude = true`, themix writes `alacritty/alacritty.toml` (with low priority, so your own config still wins) importing the generated theme file.

### Pure output

Available at `config.themix.targets.alacritty.output` (`settings`, `configFile`, `includeFile`, and `wrapperModule`).

## Options

All live under `themix.targets.alacritty`:

- `applyFonts` (default: `true`) — apply `themix.fonts.monospace` when configured.
- `applyOpacity` (default: `true`) — apply `themix.opacity.terminal` when configured.

---

[← All targets](README.md) · [Docs home](../README.md)
