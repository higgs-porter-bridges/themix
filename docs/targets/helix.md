# Helix

Themes the Helix modal text editor — covering the UI chrome, syntax highlighting, diffs, and diagnostic underlines.

| | |
| --- | --- |
| **Target name** | `helix` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |

## What gets themed

- Editor background, text, cursor, matching brackets, selection, line numbers, and current line highlight
- Statusline (active, inactive, and Normal / Insert / Select mode badges with readable text)
- Popups, completion menu, window splits, and whitespace guides
- Syntax colors (comments in italic, keywords, functions, strings, constants, numbers, types, variables, members, operators, punctuation, tags, and attributes)
- Git diff markers and curly diagnostic underlines (error, warning, info, hint)

## How to enable

With `themix.autoEnable = true`, `helix` is already on. To enable it manually:

```nix
themix.targets.helix.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.helix`, registering `themes.themix` and setting `settings.theme = "themix"` with low priority. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/helix/themes/themix.toml` without touching your `helix/config.toml`.

To pick it in your own `helix/config.toml`, add:

```toml
theme = "themix"
```

With `autoInclude = true`, themix writes `helix/config.toml` with `theme = "themix"` (at low priority, so your own config still wins).

### Pure output

Available at `config.themix.targets.helix.output` (`theme`, `themeFile`, `configFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
