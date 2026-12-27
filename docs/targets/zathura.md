# Zathura

Themes the Zathura document viewer — including its status bar, input bar, completion menu, notifications, highlights, and recolor (dark/light reading) mode.

| | |
| --- | --- |
| **Target name** | `zathura` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |

## What gets themed

- Main background and foreground
- Completion menu, group headers, and highlighted matches
- Index view (normal and active rows)
- Input bar and status bar
- Notifications (normal, warning, and error)
- Search highlight and active highlight colors
- Document recolor light/dark endpoints (`recolor-lightcolor` and `recolor-darkcolor`)

## How to enable

With `themix.autoEnable = true`, `zathura` is already on. To enable it manually:

```nix
themix.targets.zathura.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.zathura`, applying `settings` with low priority so your own tweaks win cleanly. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/zathura/themix` without touching your `zathura/zathurarc`.

To load it from your own `zathura/zathurarc`, add:

```conf
include themix
```

With `autoInclude = true`, themix prepends `include themix` to `zathura/zathurarc`.

### Pure output

Available at `config.themix.targets.zathura.output` (`settings`, `themeText`, `themeFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
