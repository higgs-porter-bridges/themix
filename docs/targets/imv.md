# imv

Themes the `imv` Wayland/X11 image viewer's canvas background and overlay bar.

| | |
| --- | --- |
| **Target name** | `imv` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |
| **Also uses** | `themix.fonts.sansSerif` |

## What gets themed

- Image window background color
- Overlay bar background and text color
- Overlay font family and size (from `themix.fonts.sansSerif`, defaulting to size `10` if only the name is set)

## How to enable

With `themix.autoEnable = true`, `imv` is already on. To enable it manually:

```nix
themix.targets.imv.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.imv`, setting `imv_config` to the generated file with low priority. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/imv/themix` without touching your `imv/config`.

You can pass it when launching `imv` (`imv -c ~/.config/imv/themix`) or set `imv_config=~/.config/imv/themix` in your environment.

With `autoInclude = true`, themix writes `~/.config/imv/config` directly (at low priority, so your own `imv/config` still wins).

### Pure output

Available at `config.themix.targets.imv.output` (`options`, `configFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
