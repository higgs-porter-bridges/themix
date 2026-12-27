# Rofi

Themes the Rofi application launcher and dmenu replacement.

| | |
| --- | --- |
| **Target name** | `rofi` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |

## What gets themed

- Background, alternate surface, text, muted text, accent, and border colors
- Window border
- Selected row and urgent selected row (with readable foreground text)

## How to enable

With `themix.autoEnable = true`, `rofi` is already on. To enable it manually:

```nix
themix.targets.rofi.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.rofi`, pointing `theme` at the generated `.rasi` file with low priority. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/rofi/themix.rasi` without touching your `rofi/config.rasi`.

To load it from your own `rofi/config.rasi`, add:

```rasi
@theme "themix"
```

With `autoInclude = true`, themix prepends `@theme "themix"` to `rofi/config.rasi`.

### Pure output

Available at `config.themix.targets.rofi.output` (`rasiText`, `themeFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
