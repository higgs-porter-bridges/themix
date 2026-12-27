# Fuzzel

Themes the Fuzzel Wayland application launcher.

| | |
| --- | --- |
| **Target name** | `fuzzel` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |
| **Also uses** | `themix.fonts.sansSerif` |

## What gets themed

- Background, text, input, prompt, and placeholder colors
- Match highlights, selection row, selected text, and counter
- Border color
- Font family and size (from `themix.fonts.sansSerif`, when configured)

All Fuzzel colors are written as fully opaque.

## How to enable

With `themix.autoEnable = true`, `fuzzel` is already on. To enable it manually:

```nix
themix.targets.fuzzel.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.fuzzel`, setting `settings.colors` (and `settings.main.font` when configured) with low priority so your own settings win cleanly. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/fuzzel/themix.ini` without touching your `fuzzel.ini`.

To load it from your own `fuzzel/fuzzel.ini`, add:

```ini
include=~/.config/fuzzel/themix.ini
```

With `autoInclude = true`, themix prepends an `include=` line pointing straight at the generated store file to `fuzzel/fuzzel.ini`.

### Pure output

Available at `config.themix.targets.fuzzel.output` (`settings`, `configFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
