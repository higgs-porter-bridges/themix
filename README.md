# themix

Minimal NixOS theming without Home Manager. Supports native NixOS modules, [Hjem](https://github.com/feel-co/hjem), and [wrappers](https://github.com/lassulus/wrappers) from one normalized palette.

## Architecture

1. **Core** (`lib/palette.nix`, `modules/core.nix`) — normalizes a semantic + ANSI16 palette (`colors`, `bright`), `polarity`, `fonts`, `cursor`, and `opacity` into `themix.resolved`.
2. **Targets** (`targets/*.nix`) — each app is one pure file producing plain outputs (`settings`, files, `wrapperModule`, `nixos`, `hjem`).
3. **Shell** (`modules/nixos.nix`, `modules/hjem.nix`) — routes enabled targets to NixOS options, `hjem.extraModules` (only when `options ? hjem`), and `config.themix.wrapperModules`.

## Usage

```nix
{
  inputs.themix = {
    url = "github:higgs-porter-bridges/themix";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

```nix
{ config, inputs, pkgs, ... }:
{
  imports = [ inputs.themix.nixosModules.default ];

  themix = {
    enable = true;
    name = "carbonfox";
    polarity = "dark";
    colors = {
      background = "#0b0b0b";
      foreground = "#f2f4f8";
      # black, red, green, yellow, blue, magenta, cyan, white + optional semantic keys
    };
    fonts.monospace = {
      package = pkgs.nerd-fonts.hasklug;
      name = "Hasklug Nerd Font";
    };
    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 24;
    };

    targets = {
      gtk.enable = true;
      qt.enable = true;
      ghostty = {
        enable = true;
        mode = "wrapper"; # "hjem" | "wrapper" | "none"
      };
    };
  };

  # Optional: forward all wrapper-mode targets into your wrapper attrset
  local.wrappers = config.themix.wrapperModules;
}
```

## Modes & Hjem Safety

- `nixos` — sets native NixOS options with `lib.mkDefault`.
- `hjem` — writes dedicated theme/include files (e.g. `ghostty/themix.conf`, `gtk-3.0/themix.css`, `btop/themes/themix.theme`). Targets that support includes prepend an include line via `lib.mkBefore` when `hjem.autoInclude = true`; set `hjem.autoInclude = false` if you manage the main config file via `.source`.
- `wrapper` — exports a `lassulus/wrappers`-compatible module in `config.themix.wrapperModules.<name>` using `lib.mkDefault` so your own settings override cleanly.
- `none` — disables side effects while keeping `config.themix.targets.<name>.output.*` available.

## Targets

- **System & toolkits:** `console`, `cursor`, `fonts`, `gtk`, `limine`, `ly`, `qt`
- **Apps & tools:** `antigravity`, `btop`, `fzf`, `ghostty`, `imv`, `lazygit`, `mpv`, `niri`, `spicetify`, `stashd`, `yazi`, `zathura`
