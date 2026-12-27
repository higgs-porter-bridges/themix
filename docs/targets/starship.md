# Starship

Provides a named `themix` color palette for the Starship shell prompt without rewriting your prompt layout.

| | |
| --- | --- |
| **Target name** | `starship` |
| **Modes** | `nixos` (default), `wrapper`, `hjem`, `none` |
| **Auto-enabled** | When `programs.starship.enable = true` |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |

## What gets themed

Sets `palette = "themix"` and defines `[palettes.themix]` with your active colors (`bg0`, `background`, `surface`, `hover`, `border`, `selection`, `fg0`, `foreground`, `secondary`, `muted`, `accent`, `on_accent`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `orange`, and `pink`).

You can then use those color names anywhere in your Starship module styles (for example `style = "bg:accent fg:on_accent"`).

## How to enable

With `themix.autoEnable = true`, `starship` turns on automatically whenever `programs.starship.enable = true` is set in NixOS. To enable it manually:

```nix
themix.targets.starship.enable = true;
```

## Ways to use it

### NixOS (default)

Sets `programs.starship.settings.palette = "themix"` and `programs.starship.settings.palettes.themix` with low priority. NixOS exports `STARSHIP_CONFIG` straight to the generated store file whenever you don't have a personal `~/.config/starship.toml`. No files are written into your home directory.

### Wrapper

Available at `config.themix.wrapperModules.starship`, merging `settings.palette = "themix"` and `settings.palettes.themix` with low priority alongside your own Starship config. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/starship/themix.toml` without touching `~/.config/starship.toml`.

Starship doesn't support importing another file, so when keeping your own `starship.toml` you can either:

- Point `STARSHIP_CONFIG` at `~/.config/starship/themix.toml` if you only want the palette, or
- Use `programs.starship.settings` or the wrapper module to merge your prompt layout and the `themix` palette together.

With `autoInclude = true`, themix writes `~/.config/starship.toml` directly (at low priority, so your own `starship.toml` still wins).

### Pure output

Available at `config.themix.targets.starship.output` (`palette`, `settings`, `configFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
