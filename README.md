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

Full guides, all 28 target pages, and the searchable NixOS options reference live at:

**[https://higgs-porter-bridges.github.io/themix/](https://higgs-porter-bridges.github.io/themix/)**
