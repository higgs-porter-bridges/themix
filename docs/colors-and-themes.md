# Colors & Appearance

themix lets you describe your look once and share it across every target. Every built-in scheme comes directly from an official NixOS package rather than hardcoded color tables — and you can also load any Base16/Base24 YAML file or supply just a few colors of your own.

## Built-in Color Schemes

Set `themix.scheme` to any of the seven built-in presets:

| Scheme | Polarity | Official nixpkgs source |
| --- | --- | --- |
| `carbonfox` | Dark *(default if nothing is set)* | `pkgs.vimPlugins.nightfox-nvim.src` (`extra/carbonfox/base16.yaml`) |
| `tokyo-night` | Dark | `pkgs.vimPlugins.tokyonight-nvim.src` (`extras/kitty/tokyonight_night.conf`) |
| `catppuccin-mocha` | Dark | `pkgs.catppuccin` (`palette/palette.json`) |
| `catppuccin-latte` | Light *(default if `polarity = "light"`)* | `pkgs.catppuccin` (`palette/palette.json`) |
| `gruvbox-dark` | Dark | `pkgs.base24-schemes` (`share/themes/gruvbox-dark.yaml`) |
| `nord` | Dark | `pkgs.base16-schemes` (`share/themes/nord.yaml`) |
| `rose-pine` | Dark | `pkgs.base16-schemes` (`share/themes/rose-pine.yaml`) |

```nix
themix.scheme = "rose-pine";
```

## Using a Base16 or Base24 Scheme

### From a YAML file

Point `themix.base16File` at any Base16 or Base24 YAML file — for example from `pkgs.base16-schemes` or `pkgs.base24-schemes`:

```nix
themix = {
  enable = true;
  base16File = "${pkgs.base16-schemes}/share/themes/tokyo-night-moon.yaml";
};
```

themix reads the scheme's colors, name, and light/dark variant straight from the file.

### Inline colors

You can also pass a `themix.base16` attrset using `base00`–`base0F` (and optionally `base10`–`base17` for Base24). Leading `#` symbols are optional, and uppercase or lowercase keys both work:

```nix
themix.base16 = {
  base00 = "1e1e2e";
  # ...
  base0D = "89b4fa";
};
```

## Custom Colors & Overrides

You don't need to define 30 colors to build a theme. Give themix as little as a background, foreground, and accent — it fills in surfaces, borders, muted text, selections, bright variants, and readable text-on-accent colors automatically:

```nix
themix = {
  enable = true;
  polarity = "dark";
  name = "midnight";
  colors = {
    background = "#10141c";
    foreground = "#e6edf3";
    accent = "#7aa2f7";
  };
};
```

You can also layer small tweaks on top of any scheme or YAML file:

```nix
themix = {
  scheme = "tokyo-night";
  colors.accent = "#ff007c";
};
```

### How layering works

When multiple sources are set, later ones override earlier ones:

1. Built-in `scheme`
2. `base16File`
3. `base16`
4. `colors` (and `bright` for bright terminal colors)

For light/dark mode (`polarity`), themix checks `themix.polarity`, then the YAML file's `variant`, then the chosen scheme's polarity, and falls back to `"dark"`.

## Fonts

You can configure up to four font roles. Each takes `package`, `name`, and `size` (all optional):

```nix
themix.fonts = {
  monospace = {
    package = pkgs.nerd-fonts.hasklug;
    name = "Hasklug Nerd Font";
    size = 11;
  };
  sansSerif = {
    package = pkgs.noto-fonts;
    name = "Noto Sans";
    size = 10;
  };
  serif = {
    package = pkgs.noto-fonts;
    name = "Noto Serif";
    size = 11;
  };
  emoji = {
    package = pkgs.noto-fonts-color-emoji;
    name = "Noto Color Emoji";
  };
};
```

- The [fonts](targets/fonts.md) target installs all configured font packages and sets them as system defaults.
- Terminal targets (`alacritty`, `foot`, `ghostty`, `kitty`) use `monospace` (and each lets you opt out with `applyFonts = false`).
- Desktop UI targets (`fuzzel`, `gtk`, `imv`, `mako`) use `sansSerif`.
- `qt` uses `sansSerif` for general text and `monospace` for fixed-width text.

## Cursor

Set your cursor theme once:

```nix
themix.cursor = {
  package = pkgs.bibata-cursors;
  name = "Bibata-Modern-Ice";
  size = 24;
};
```

This feeds the [cursor](targets/cursor.md) target (system package, environment variables, and fallback icon theme), plus [gtk](targets/gtk.md) and [niri](targets/niri.md).

## Terminal Opacity

Set a shared background opacity (between `0.0` and `1.0`) for terminals that support it:

```nix
themix.opacity.terminal = 0.92;
```

Used by [alacritty](targets/alacritty.md), [foot](targets/foot.md), [ghostty](targets/ghostty.md), and [kitty](targets/kitty.md). Each terminal target can opt out with `applyOpacity = false`.

## Common Color Names

If you want to customize specific colors in `themix.colors`, here are the most common ones:

- **Backgrounds & UI:** `bg0` (deepest), `background`, `surface`, `hover`, `border`, `selection`
- **Text:** `fg0` (brightest), `foreground`, `secondary`, `muted`
- **Highlights:** `accent`, `cursor`
- **Named hues:** `black`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `white`, `orange`, `pink`

Bright terminal variants live under `themix.bright` (`black`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `white`) and are generated automatically if you leave them out.

---

[← Getting Started](getting-started.md) · [Delivery Modes →](delivery-modes.md)
