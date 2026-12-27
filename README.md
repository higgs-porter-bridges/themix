# themix

One palette, zero config clashes, no Home Manager required.

**themix** themes your NixOS system, wrapped apps ([lassulus/wrappers](https://github.com/lassulus/wrappers)), and [Hjem](https://github.com/feel-co/hjem) dotfiles from a single palette pulled straight from official NixOS packages — along with your fonts, cursor, and terminal opacity. It prefers native NixOS `programs.*` options first, wrapped apps second, and falls back to Hjem only when an app needs files in your home directory.

## Quick Start

Add `themix` to your `flake.nix` inputs:

```nix
{
  inputs.themix = {
    url = "github:higgs-porter-bridges/themix";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

Then import the NixOS module and pick a look:

```nix
{ inputs, pkgs, ... }:
{
  imports = [ inputs.themix.nixosModules.default ];

  themix = {
    enable = true;
    autoEnable = true;
    scheme = "tokyo-night";

    fonts.monospace = {
      package = pkgs.nerd-fonts.hasklug;
      name = "Hasklug Nerd Font";
      size = 11;
    };

    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 24;
    };
  };
}
```

## Documentation

Read the full searchable docs site at **[higgs-porter-bridges.github.io/themix](https://higgs-porter-bridges.github.io/themix/)** or browse the Markdown directly in [docs/](docs/index.md):

- **[Getting Started](docs/getting-started.md)** — installation, enabling targets, and optional Hjem fallback
- **[Colors & Appearance](docs/colors-and-themes.md)** — built-in schemes (from official NixOS packages), Base16/YAML themes, custom colors, fonts, cursor, and opacity
- **[Delivery Modes](docs/delivery-modes.md)** — NixOS first, wrappers second, Hjem as fallback, plus pure outputs
- **[Custom Targets](docs/custom-targets.md)** — theming apps themix doesn't cover yet
- **[Targets Reference](docs/targets/index.md)** — a dedicated guide for each of the 28 built-in targets

## Supported Targets

| Area | Targets |
| --- | --- |
| System & Boot | [console](docs/targets/console.md), [limine](docs/targets/limine.md), [ly](docs/targets/ly.md) |
| Desktop & Toolkits | [cursor](docs/targets/cursor.md), [fonts](docs/targets/fonts.md), [gtk](docs/targets/gtk.md), [qt](docs/targets/qt.md) |
| Compositor, Bars & Launchers | [fuzzel](docs/targets/fuzzel.md), [mako](docs/targets/mako.md), [niri](docs/targets/niri.md), [rofi](docs/targets/rofi.md), [waybar](docs/targets/waybar.md) |
| Terminals & Multiplexer | [alacritty](docs/targets/alacritty.md), [foot](docs/targets/foot.md), [ghostty](docs/targets/ghostty.md), [kitty](docs/targets/kitty.md), [tmux](docs/targets/tmux.md) |
| Shell, CLI & Editors | [bat](docs/targets/bat.md), [btop](docs/targets/btop.md), [fzf](docs/targets/fzf.md), [helix](docs/targets/helix.md), [lazygit](docs/targets/lazygit.md), [starship](docs/targets/starship.md), [yazi](docs/targets/yazi.md) |
| Media & Apps | [imv](docs/targets/imv.md), [mpv](docs/targets/mpv.md), [spicetify](docs/targets/spicetify.md), [zathura](docs/targets/zathura.md) |
