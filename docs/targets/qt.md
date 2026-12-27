# Qt

Themes Qt 5 and Qt 6 applications using `qt5ct` and `qt6ct` with a matching palette, the Fusion style, and your chosen fonts.

| | |
| --- | --- |
| **Target name** | `qt` |
| **Modes** | `both` (default), `nixos`, `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Also uses** | `themix.fonts.sansSerif` (general UI), `themix.fonts.monospace` (fixed-width) |

## What gets themed

- Active, inactive, and disabled color roles for Qt widgets (windows, text, buttons, borders, selections, links, tooltips, and placeholders)
- Sets the widget style to `Fusion` with your custom palette enabled
- Applies your sans-serif font as the general UI font and your monospace font as the fixed-width font (when configured)

## How to enable

With `themix.autoEnable = true`, `qt` is already on. To enable it manually:

```nix
themix.targets.qt.enable = true;
```

## Ways to use it

### Both (default)

Runs the NixOS and Hjem parts together.

### NixOS (`mode = "nixos"` or `"both"`)

Sets `qt.enable = true` and `qt.platformTheme = "qt5ct"` with low priority so your own Qt settings still win.

### Hjem (`mode = "hjem"` or `"both"`)

Always writes the color scheme files:

- `~/.config/qt5ct/colors/themix.conf`
- `~/.config/qt6ct/colors/themix.conf`

By default, it also writes:

- `~/.config/qt5ct/qt5ct.conf`
- `~/.config/qt6ct/qt6ct.conf`

Both config files are written with low priority so your own definitions still win. If you'd rather maintain `qt5ct.conf` / `qt6ct.conf` yourself and just pick the `themix` color scheme inside them, turn off `manageConfig` (below).

### Pure output

Available at `config.themix.targets.qt.output` (`colorScheme`, `colorSchemeFile`, `qtctSettings`, `qt5ctFile`, and `qt6ctFile`).

## Options

- `themix.targets.qt.hjem.manageConfig` (default: `true`) — write `qt5ct/qt5ct.conf` and `qt6ct/qt6ct.conf` in Hjem mode.

---

[← All targets](README.md) · [Docs home](../README.md)
