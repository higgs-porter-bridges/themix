# btop

Themes the `btop` system monitor — including boxes, borders, titles, and every graph and meter gradient.

| | |
| --- | --- |
| **Target name** | `btop` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode; recommended to keep `false`)* |

## What gets themed

- Main background (or transparent, if you prefer), text, titles, highlights, and selected rows
- Box outlines and divider lines (CPU, memory, network, processes)
- Color gradients for temperatures, CPU, free/cached/available/used memory, downloads/uploads, and processes

## How to enable

With `themix.autoEnable = true`, `btop` is already on. To enable it manually:

```nix
themix.targets.btop.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.btop`, prepending `color_theme = "<store path>"` to `btop.conf`. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/btop/themes/themix.theme` without touching your `btop.conf`.

Just open `btop`, go to **Options**, and select `themix` as your color theme.

With `autoInclude = true`, themix prepends `color_theme = "themix"` to `btop/btop.conf`.

### Pure output

Available at `config.themix.targets.btop.output` (`entries`, `themeText`, `themeFile`, and `wrapperModule`).

## Options

- `themix.targets.btop.transparent` (default: `false`) — leave `main_bg` blank so `btop` inherits your terminal's background and transparency.

## Good to know

`btop` rewrites `btop.conf` when it exits. If `themix.hjem.autoInclude = true` globally, consider keeping `btop` opted out so you don't run into read-only config errors:

```nix
themix.targets.btop.hjem.autoInclude = false;
```

---

[← All targets](README.md) · [Docs home](../README.md)
