# Mako

Themes the Mako Wayland notification daemon.

| | |
| --- | --- |
| **Target name** | `mako` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |
| **Also uses** | `themix.fonts.sansSerif` |

## What gets themed

- Notification background, text, border, and progress bar colors
- Red border for high-urgency notifications (in the generated config file)
- Font family and size (from `themix.fonts.sansSerif`, when configured)

## How to enable

With `themix.autoEnable = true`, `mako` is already on. To enable it manually:

```nix
themix.targets.mako.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.mako`, applying `settings` (colors and font) with low priority. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/mako/themix` without touching your `mako/config`.

With `autoInclude = true`, themix also writes `~/.config/mako/config` using the same file (at low priority, so a `mako/config` you manage yourself still wins).

### Pure output

Available at `config.themix.targets.mako.output` (`settings`, `configText`, `configFile`, and `wrapperModule`).

## Good to know

The standalone config file (`mako/themix` and `output.configFile`) includes the `[urgency=high]` red border rule. The wrapper module applies the base `settings` colors and font — add your own high-urgency rule in the wrapper if you want it there too.

---

[← All targets](README.md) · [Docs home](../README.md)
