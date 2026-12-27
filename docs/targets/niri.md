# Niri

Themes the Niri Wayland compositor with matching borders, focus rings, layout background, overview backdrop, and cursor settings.

| | |
| --- | --- |
| **Target name** | `niri` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |
| **Also uses** | `themix.cursor` |

## What gets themed

- Cursor theme name and size (`xcursor-theme`, `xcursor-size`) when `themix.cursor` is set
- Layout background color
- Active, inactive, and urgent colors for both the focus ring and window border
- Overview backdrop color

## How to enable

With `themix.autoEnable = true`, `niri` is already on. To enable it manually:

```nix
themix.targets.niri.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.niri`, setting `settings.cursor`, `settings.layout`, and `settings.overview`. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/niri/themix.kdl` without touching your `niri/config.kdl`. (If neither colors nor cursor apply, nothing is written.)

To load it from your own `niri/config.kdl`, add:

```kdl
include "themix.kdl"
```

With `autoInclude = true`, themix prepends `include "themix.kdl"` to `niri/config.kdl`.

### Pure output

Available at `config.themix.targets.niri.output` (`cursor`, `settings`, `kdlText`, `kdlFile`, and `wrapperModule`).

## Options

- `themix.targets.niri.applyColors` (default: `true`) — apply palette colors to Niri's focus ring, border, layout background, and overview backdrop. Set to `false` if you only want cursor settings from themix.

## Good to know

When using `config.themix.wrapperModules.niri`, import it **before** your own overrides (which `mergeWrapperModules` already does) so your custom Niri settings take precedence cleanly.

---

[← All targets](README.md) · [Docs home](../README.md)
