# bat

Themes `bat` (the syntax-highlighted `cat` replacement) with a custom TextMate theme matching your active palette.

| | |
| --- | --- |
| **Target name** | `bat` |
| **Modes** | `nixos` (default), `wrapper`, `hjem`, `none` |
| **Auto-enabled** | When `programs.bat.enable = true` |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |

## What gets themed

- Background, foreground, cursor, selection, current line highlight, and gutter line numbers
- Syntax colors for comments, strings, numbers/constants, keywords, functions, types, variables, properties, and tags
- Diff markers (added, changed, deleted)

## How to enable

With `themix.autoEnable = true`, `bat` turns on automatically whenever `programs.bat.enable = true` is set in NixOS. To enable it manually:

```nix
themix.targets.bat.enable = true;
```

## Ways to use it

### NixOS (default)

Sets `programs.bat.settings.theme = "themix"` (writing `/etc/bat/config`) and exports `BAT_CACHE_PATH` pointing to a prebuilt Nix store cache that includes both `themix` and `bat`'s built-in themes. No files are written into your home directory.

### Wrapper

Available at `config.themix.wrapperModules.bat`, setting both `BAT_THEME = "themix"` and `BAT_CACHE_PATH` (pointing at the prebuilt cache) with low priority. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes two files without touching your `bat/config`:

- `~/.config/bat/themes/themix.tmTheme` — the theme file
- `~/.config/bat/themix.conf` — a ready-made `--theme="themix"` snippet

To activate it, add this line to `~/.config/bat/config`:

```conf
--theme="themix"
```

With `autoInclude = true`, themix prepends `--theme="themix"` to `bat/config`.

### Pure output

Available at `config.themix.targets.bat.output` (`themeText`, `themeFile`, `configFile`, `cacheDir`, and `wrapperModule`).

## Good to know

- In `nixos` and `wrapper` modes, `BAT_CACHE_PATH` points into the read-only Nix store so `themix` works immediately with zero setup. If you add your own custom `.tmTheme` files later and want to run `bat cache --build`, switch `bat` to `mode = "hjem"` (or override `BAT_CACHE_PATH`).
- When using `hjem` mode, run `bat cache --build` after adding or updating `themix.tmTheme` if `bat` doesn't show it right away.

---

[← All targets](README.md) · [Docs home](../README.md)
