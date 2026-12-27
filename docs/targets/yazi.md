# Yazi

Themes the Yazi terminal file manager with a complete, matching color palette across tabs, modes, status bars, and popups.

| | |
| --- | --- |
| **Target name** | `yazi` |
| **Modes** | `nixos` (default), `wrapper`, `hjem`, `none` |
| **Auto-enabled** | When `programs.yazi.enable = true` |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |

## What gets themed

- File list: current directory path, hovered item, borders, search highlights, and copy/cut/mark/select markers and counters
- Tabs and mode indicators (Normal, Select, Unset) with readable contrast
- Status bar permissions and progress indicator
- Input boxes, pickers, confirmation dialogs, key-hint overlay (`which`), notifications, and help menu

## How to enable

With `themix.autoEnable = true`, `yazi` turns on automatically whenever `programs.yazi.enable = true` is set in NixOS. To enable it manually:

```nix
themix.targets.yazi.enable = true;
```

## Ways to use it

### NixOS (default)

Sets `programs.yazi.settings.theme` with low priority (which NixOS builds directly into your `yazi` package), so any individual color or style you override in `programs.yazi.settings.theme` still wins. No files are written into your home directory.

### Wrapper

Available at `config.themix.wrapperModules.yazi`, applying `theme` keys with low priority so you can tweak any single property (like turning off bold on hovered rows) without losing the rest. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes the standalone flavor to `~/.config/yazi/flavors/themix.yazi/flavor.toml` without touching your `yazi/theme.toml`.

To activate it in your own `yazi/theme.toml`, add:

```toml
[flavor]
dark = "themix"
light = "themix"
```

With `autoInclude = true`, themix writes that `yazi/theme.toml` for you (at low priority, so your own `theme.toml` still wins).

### Pure output

Available at `config.themix.targets.yazi.output` (`settings`, `flavorFile`, `themeFile`, `flavorSelectorFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
