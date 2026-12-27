# Waybar

Provides a ready-to-use CSS color palette for your Waybar status bar without forcing a layout or overriding your styling.

| | |
| --- | --- |
| **Target name** | `waybar` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |

## What gets themed

Exports your active palette as `@define-color` variables — including backgrounds, surfaces, borders, text tones, accent (and readable `on_accent`), selection, and named hues (`red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `orange`, `pink`).

Your own Waybar CSS stays in charge of layout, spacing, and borders; just reference variables like `@background`, `@foreground`, `@surface`, or `@accent`.

## How to enable

With `themix.autoEnable = true`, `waybar` is already on. To enable it manually:

```nix
themix.targets.waybar.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.waybar`, prepending an `@import` for the generated stylesheet to `style.css`. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/waybar/themix.css` without touching your `waybar/style.css`.

To load the variables in your own `waybar/style.css`, add this at the top:

```css
@import "themix.css";
```

With `autoInclude = true`, themix prepends `@import "themix.css";` to `waybar/style.css`.

### Pure output

Available at `config.themix.targets.waybar.output` (`css`, `cssFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
