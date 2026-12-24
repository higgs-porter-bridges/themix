# themix

Minimal, clash-free NixOS theming without Home Manager. Drives native NixOS modules, [Hjem](https://github.com/feel-co/hjem), and wrapper modules ([lassulus/wrappers](https://github.com/lassulus/wrappers) / [nix-wrapper-modules](https://github.com/BirdeeHub/nix-wrapper-modules)) from one normalized palette.

## Architecture

1. **Core** (`lib/palette.nix`, `lib/schemes.nix`, `modules/core.nix`) — resolves a built-in scheme, Base16/Base24 palette, or minimal custom colors (automatically deriving contrast-balanced semantic & bright tokens via sRGB interpolation), plus `polarity`, `fonts`, `cursor`, and `opacity` into `themix.resolved`.
2. **Targets** (`targets/*.nix`) — each target is one pure file producing plain outputs (`settings`, store files, `wrapperModule`, `nixos`, `hjem`).
3. **Shell** (`modules/nixos.nix`, `modules/hjem.nix`) — routes enabled targets to NixOS options, `hjem.extraModules` (only when `options ? hjem`), and `config.themix.wrapperModules`.

## Quick Start

Add `themix` to your flake inputs:

```nix
{
  inputs.themix = {
    url = "github:higgs-porter-bridges/themix";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

### Out-of-the-Box (with `autoEnable`)

```nix
{ inputs, pkgs, ... }:
{
  imports = [ inputs.themix.nixosModules.default ];

  themix = {
    enable = true;
    autoEnable = true; # Enables safe targets + active NixOS services
    scheme = "tokyo-night"; # carbonfox | tokyo-night | catppuccin-mocha | catppuccin-latte | gruvbox-dark | nord | rose-pine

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

> All targets default to `enable = false` unless `themix.autoEnable = true`. Under `autoEnable = true`, service-gated targets (`limine`, `ly`, `spicetify`, `stashd`) only activate when their NixOS service is enabled, `cursor`/`fonts` only activate when configured, and niche targets (`antigravity`) stay opt-in. Disable any individual target with `themix.targets.<name>.enable = false`.

### Custom Palette or Base16

You can override individual tokens on top of any `scheme`, supply a `base16` attrset, or pass just a few `colors` (`themix` derives `surface`, `hover`, `border`, `selection`, `muted`, `secondary`, and `bright.*` automatically according to `polarity`):

```nix
themix = {
  enable = true;
  polarity = "dark";
  colors = {
    background = "#10141c";
    foreground = "#e6edf3";
    accent = "#78a9ff";
  };
};
```

## Avoiding Clashes with Existing Configs & Wrapped Apps

### 1. Hjem Safety (`themix.hjem.autoInclude`)

By default, `themix.hjem.autoInclude = false`. In `hjem` mode, app targets write **only dedicated sidecar theme files** (e.g. `ghostty/themix.conf`, `ghostty/themes/themix`, `gtk-3.0/themix.css`, `btop/themes/themix.theme`, `mpv/themix.conf`, `zathura/themix`, `niri/themix.kdl`, `lazygit/themix.yml`, `imv/themix`) and **never touch your main config files** (`ghostty/config`, `mpv/mpv.conf`, `gtk.css`, etc.). This guarantees zero conflicts with `.source`/`.generator` Hjem definitions or unmanaged dotfiles.

If you manage your configs via Hjem `.text` and want `themix` to wire include lines automatically, flip the global switch (and opt out per target if needed):

```nix
themix = {
  hjem.autoInclude = true;
  targets.btop.hjem.autoInclude = false; # btop rewrites btop.conf on exit
};
```

### 2. Wrapped Apps (`themix.defaultAppMode` & `config.themix.wrapperModules`)

If you wrap apps instead of putting app configs in `~/.config`, set `defaultAppMode = "wrapper"` so Hjem skips app dotfiles while keeping system & toolkit targets (`console`, `cursor`, `fonts`, `fzf`, `gtk`, `qt`) active:

```nix
{ config, inputs, pkgs, ... }:
let
  # Combine themix's wrapper modules with your own per-app overrides (mkDefault lets yours win)
  myWrappers = inputs.themix.lib.mergeWrapperModules config.themix.wrapperModules {
    ghostty.settings.window-padding-x = 16;
    yazi.theme.mgr.hovered.bold = false;
  };
in
{
  themix = {
    enable = true;
    autoEnable = true;
    defaultAppMode = "wrapper"; # "hjem" | "wrapper" | "none"
  };

  # Use directly with lassulus/wrappers (`.apply`) or nix-wrapper-modules (`.wrap`):
  environment.systemPackages = [
    (inputs.wrappers.wrapperModules.ghostty.apply {
      inherit pkgs;
      imports = [ myWrappers.ghostty ];
    }).wrapper
  ];
}
```

`config.themix.wrapperModules.<name>` is exposed for **every enabled wrapper-capable target regardless of `mode`**, so you can freely mix Hjem-managed and wrapped apps.

### 3. Non-Clashing Environment Targets

- `fzf` defaults to exporting `FZF_DEFAULT_OPTS_FILE` (`useOptsFile = true`), so your own `FZF_DEFAULT_OPTS` layer on top without clashing.
- `gtk` sets `org/gnome/desktop/interface.color-scheme` via NixOS `programs.dconf` so GTK 4 / libadwaita respects polarity without Home Manager.

## Targets

- **System & toolkits:** `console`, `cursor`, `fonts`, `fzf`, `gtk`, `limine`, `ly`, `qt`, `spicetify`, `stashd`
- **Apps (support `hjem`, `wrapper`, `none`):** `btop`, `ghostty`, `imv`, `lazygit`, `mpv`, `niri`, `yazi`, `zathura`
- **Opt-in IDE:** `antigravity`

Pure outputs for every target are always available at `config.themix.targets.<name>.output.*` or via `themix.lib.mkTheme { inherit pkgs; scheme = "carbonfox"; }`.
