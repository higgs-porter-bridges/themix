# Getting Started

## Flake input

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    themix = {
      url = "github:higgs-porter-bridges/themix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

## NixOS setup

```nix
{ inputs, ... }:
{
  imports = [ inputs.themix.nixosModules.default ];

  themix = {
    enable = true;
    autoEnable = true;
    scheme = "tokyo-night";
  };
}
```

## Enabling targets

All targets default to `enable = false`.

### `autoEnable = true`

Enables general targets automatically, with guards so unused services are not turned on:

- `limine`, `ly`, `spicetify`, `bat`, `foot`, `lazygit`, `starship`, `tmux`, `yazi` only activate when their NixOS service or `programs.<name>.enable` is true.
- `fonts` only activates when at least one font role has a `name` or `package`.
- `cursor` only activates when `cursor.name`, `cursor.package`, or `cursor.size` is set.

Disable any individual target with:

```nix
themix.targets.mpv.enable = false;
```

### Manual (`autoEnable = false`)

```nix
themix = {
  enable = true;
  scheme = "nord";

  targets = {
    ghostty.enable = true;
    niri.enable = true;
    waybar.enable = true;
    gtk.enable = true;
  };
};
```

## Hjem

If Hjem is imported in your NixOS config, `themix` registers its Hjem module in `hjem.extraModules` automatically and passes down your NixOS `themix` settings. Users can override any option inside their Hjem config.

- To disable automatic registration, set `themix.hjem.autoImport = false;` in NixOS.
- For standalone Hjem (without the NixOS module), import `inputs.themix.hjemModules.default` and set `themix.enable = true;`. Set `themix.defaultAppMode = "hjem";` if you want app targets to write dotfiles by default.
