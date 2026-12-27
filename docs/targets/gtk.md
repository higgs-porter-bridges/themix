# GTK

Themes GTK 3, GTK 4, and libadwaita apps with your palette, dark/light preference, sans-serif font, and cursor.

| | |
| --- | --- |
| **Target name** | `gtk` |
| **Modes** | `both` (default), `hjem`, `nixos`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes (for `gtk.css`) |
| **Also uses** | `themix.fonts.sansSerif`, `themix.cursor`, polarity |

## What gets themed

- System dark/light preference via dconf so GTK 4 / libadwaita apps respect polarity out of the box
- GTK 3 and GTK 4 color overrides (windows, views, headerbars, cards, dialogs, popovers, sidebars, borders, selections, and accent/error/warning/success colors)
- `settings.ini` for GTK 3 and GTK 4 (dark-theme preference, optional theme name, cursor, and UI font)

## How to enable

With `themix.autoEnable = true`, `gtk` is already on. To enable it manually:

```nix
themix.targets.gtk.enable = true;
```

## Ways to use it

### Both (default)

Runs the NixOS and Hjem parts together.

### NixOS (`mode = "nixos"` or `"both"`)

Enables `programs.dconf` (if not already set) and sets `org/gnome/desktop/interface.color-scheme` to `"prefer-dark"` or `"prefer-light"` (plus `gtk-theme` if you set `themeName`).

### Hjem (`mode = "hjem"` or `"both"`)

By default, writes:

- `~/.config/gtk-3.0/themix.css` and `~/.config/gtk-4.0/themix.css` (palette CSS)
- `~/.config/gtk-3.0/settings.ini` and `~/.config/gtk-4.0/settings.ini` (with low priority so your own definition still wins)

It leaves `gtk.css` alone unless you turn on `autoInclude`. To use the palette in your own `gtk-3.0/gtk.css` or `gtk-4.0/gtk.css`, add:

```css
@import url("themix.css");
```

With `autoInclude = true`, themix prepends that `@import` line to both `gtk-3.0/gtk.css` and `gtk-4.0/gtk.css` automatically.

### Pure output

Available at `config.themix.targets.gtk.output` (`settings`, `dconfSettings`, `css`, `settingsFile`, and `cssFile`).

## Options

All live under `themix.targets.gtk`:

- `applyCss` (default: `true`) — generate the `themix.css` color override files.
- `themeName` (default: `null`) — optionally set `gtk-theme-name` (and dconf `gtk-theme`), e.g. `"adw-gtk3-dark"` or `"Adwaita"`.
- `dconf` (default: `true`) — configure `programs.dconf` on NixOS for dark/light polarity.
- `hjem.manageSettings` (default: `true`) — write `gtk-3.0/settings.ini` and `gtk-4.0/settings.ini`. Turn this off if you manage them outside Nix.
- `hjem.autoInclude` (default: follows `themix.hjem.autoInclude`) — prepend `@import url("themix.css");` into `gtk.css`.

---

[← All targets](README.md) · [Docs home](../README.md)
