# Colors & Appearance

## Built-in schemes

Set `themix.scheme` to one of the schemes below. Each is read from a nixpkgs package rather than hardcoded.

| Scheme | Polarity | Source |
| --- | --- | --- |
| `carbonfox` | dark *(default)* | `pkgs.vimPlugins.nightfox-nvim.src` (`extra/carbonfox/base16.yaml`) |
| `tokyo-night` | dark | `pkgs.vimPlugins.tokyonight-nvim.src` (`extras/kitty/tokyonight_night.conf`) |
| `catppuccin-mocha` | dark | `pkgs.catppuccin` (`palette/palette.json`) |
| `catppuccin-latte` | light *(default for `polarity = "light"`)* | `pkgs.catppuccin` (`palette/palette.json`) |
| `gruvbox-dark` | dark | `pkgs.base24-schemes` (`share/themes/gruvbox-dark.yaml`) |
| `nord` | dark | `pkgs.base16-schemes` (`share/themes/nord.yaml`) |
| `rose-pine` | dark | `pkgs.base16-schemes` (`share/themes/rose-pine.yaml`) |

```nix
themix.scheme = "rose-pine";
```

## Base16 and Base24

From a YAML file (for example `pkgs.base16-schemes` or `pkgs.base24-schemes`):

```nix
themix = {
  enable = true;
  base16File = "${pkgs.base16-schemes}/share/themes/tokyo-night-moon.yaml";
};
```

Or inline (`base00`..`base0F`, optional `base10`..`base17`; leading `#` optional, case-insensitive keys):

```nix
themix.base16 = {
  base00 = "1e1e2e";
  # ...
  base0D = "89b4fa";
};
```

## Custom colors and overrides

You can supply a partial palette (even just `background`, `foreground`, and `accent`). Missing surfaces, borders, muted text, bright ANSI variants, and foreground-on-accent colors are derived automatically.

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

Overrides also layer on top of any scheme or YAML file:

```nix
themix = {
  scheme = "tokyo-night";
  colors.accent = "#ff007c";
};
```

Precedence (lowest to highest): `scheme` < `base16File` < `base16` < `colors` (and `bright`).
Polarity precedence: `themix.polarity` > YAML `variant` > scheme polarity > `"dark"`.

### Token names

- Backgrounds and UI: `bg0`, `background`, `surface`, `hover`, `border`, `selection`
- Text: `fg0`, `foreground`, `secondary`, `muted`
- Accents: `accent`, `cursor`
- ANSI / named: `black`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `white`, `orange`, `pink`
- Bright ANSI (`themix.bright`): `black`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `white`

## Fonts

All four roles accept optional `package`, `name`, and `size`:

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

- `fonts` installs all configured packages and sets fontconfig defaults.
- `alacritty`, `foot`, `ghostty`, `kitty` use `monospace` (disable per target with `applyFonts = false`).
- `fuzzel`, `gtk`, `imv`, `mako` use `sansSerif`.
- `qt` uses `sansSerif` (general) and `monospace` (fixed).

## Cursor

```nix
themix.cursor = {
  package = pkgs.bibata-cursors;
  name = "Bibata-Modern-Ice";
  size = 24;
};
```

Used by `cursor`, `gtk`, and `niri`.

## Terminal opacity

```nix
themix.opacity.terminal = 0.92; # 0.0 to 1.0
```

Used by `alacritty`, `foot`, `ghostty`, and `kitty` (disable per target with `applyOpacity = false`).
