# themix

NixOS theming without Home Manager. Drives native NixOS `programs.*` options, [lassulus/wrappers](https://github.com/lassulus/wrappers), and [Hjem](https://github.com/feel-co/hjem) from one palette, plus fonts, cursor, and terminal opacity.

## Quick start

Add the flake input:

```nix
{
  inputs.themix = {
    url = "github:higgs-porter-bridges/themix";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

Import the NixOS module:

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

https://higgs-porter-bridges.github.io/themix/
