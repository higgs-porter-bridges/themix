# themix

Minimal, clash-free NixOS theming without Home Manager. Drives native NixOS modules, [Hjem](https://github.com/feel-co/hjem), and [lassulus/wrappers](https://github.com/lassulus/wrappers) from one normalized palette.

## Architecture

1. **Core** (`lib/palette.nix`, `lib/schemes.nix`, `modules/core.nix`) — resolves a built-in scheme, Base16/Base24 attrset or YAML file (`base16File` / `pkgs.base16-schemes`), or minimal custom colors (deriving contrast-balanced semantic, bright, and WCAG foreground `on.*` tokens via sRGB math), plus `polarity`, `fonts`, `cursor`, and `opacity` into `themix.resolved`.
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

> All targets default to `enable = false` unless `themix.autoEnable = true`. Under `autoEnable = true`, service-gated targets (`limine`, `ly`, `spicetify`) only activate when their NixOS service is enabled, and `cursor`/`fonts` only activate when configured. Disable any individual target with `themix.targets.<name>.enable = false`.

### Base16/Base24 YAML or Custom Palette

Load any YAML scheme directly from `pkgs.base16-schemes` (or tinted-theming), override individual tokens on top of any `scheme`, supply a `base16` attrset, or pass just 3 `colors`:

```nix
themix = {
  enable = true;
  base16File = "${pkgs.base16-schemes}/share/themes/tokyo-night-dark.yaml";
  colors.accent = "#ff007c"; # optional override
};
```

## Avoiding Clashes with Existing Configs & Wrapped Apps

### 1. Hjem Safety (`themix.hjem.autoInclude`)

By default, `themix.hjem.autoInclude = false`. In `hjem` mode, app targets write **only dedicated sidecar theme files** (e.g. `ghostty/themix.conf`, `ghostty/themes/themix`, `gtk-3.0/themix.css`, `btop/themes/themix.theme`, `yazi/flavors/themix.yazi/flavor.toml`, `waybar/themix.css`, `fuzzel/themix.ini`, `mpv/themix.conf`, `zathura/themix`, `niri/themix.kdl`, `lazygit/themix.yml`, `imv/themix`) and **never touch your main config files** (`ghostty/config`, `mpv/mpv.conf`, `yazi/theme.toml`, `gtk.css`, etc.). This guarantees zero conflicts with `.source`/`.generator` Hjem definitions or unmanaged dotfiles.

If you manage your configs via Hjem `.text` and want `themix` to wire include lines automatically, flip the global switch (and opt out per target if needed):

```nix
themix = {
  hjem.autoInclude = true;
  targets.btop.hjem.autoInclude = false; # btop rewrites btop.conf on exit
};
```

### 2. Wrapped Apps (`themix.defaultAppMode` & `config.themix.wrapperModules`)

`config.themix.wrapperModules.<name>` targets `lassulus/wrappers` schemas. If you wrap apps instead of putting app configs in `~/.config`, set `defaultAppMode = "wrapper"` so Hjem skips app dotfiles while keeping system & toolkit targets (`console`, `cursor`, `fonts`, `fzf`, `gtk`, `qt`) active:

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

  environment.systemPackages = [
    (inputs.wrappers.wrapperModules.ghostty.apply {
      inherit pkgs;
      imports = [ myWrappers.ghostty ];
    }).wrapper
  ];
}
```

`config.themix.wrapperModules.<name>` is exposed for **every enabled wrapper-capable target regardless of `mode`**, so you can freely mix Hjem-managed and wrapped apps.

### 3. Custom Targets & Templates

Register your own niche or personal targets as first-class `themix.targets.<name>` modules via `themix.lib.mkTargetModule` (automatically wiring NixOS, Hjem, and `wrapperModules` with zero infinite recursion):

```nix
{ inputs, ... }:
{
  imports = [
    (inputs.themix.lib.mkTargetModule "my-app" {
      modes = [ "hjem" "none" ];
      defaultMode = "hjem";
      generate = { lib, pkgs, theme, cfg, ... }: {
        output.confFile = inputs.themix.lib.renderTemplateFile pkgs "my-app.conf" theme ./my-app.conf.in;
        nixos = { };
        hjem = lib.mkIf (cfg.mode == "hjem") {
          xdg.config.files."my-app/themix.conf".source =
            inputs.themix.lib.renderTemplateFile pkgs "my-app.conf" theme ./my-app.conf.in;
        };
      };
    })
  ];

  themix.targets.my-app.enable = true;
}
```

For quick ad-hoc files, use `themix.lib.renderTemplate theme text` (supports `{{colors.<k>}}`, `{{raw.<k>}}`, `{{bright.<k>}}`, `{{rgb.<k>}}`, `{{on.<k>}}`, `{{<k>}}`, `{{name}}`, `{{polarity}}`).

### 4. Non-Clashing Environment Targets

- `fzf` defaults to exporting `FZF_DEFAULT_OPTS_FILE` (`useOptsFile = true`), so your own `FZF_DEFAULT_OPTS` layer on top without clashing.
- `gtk` sets `org/gnome/desktop/interface.color-scheme` via NixOS `programs.dconf` so GTK 4 / libadwaita respects polarity without Home Manager.

## Targets

- **System & toolkits:** `console`, `cursor`, `fonts`, `fzf`, `gtk`, `limine`, `ly`, `qt`, `spicetify`
- **Apps (support `hjem`, `wrapper`, `none`):** `alacritty`, `bat`, `btop`, `foot`, `fuzzel`, `ghostty`, `helix`, `imv`, `kitty`, `lazygit`, `mako`, `mpv`, `niri`, `rofi`, `starship`, `tmux`, `waybar`, `yazi`, `zathura`

Pure outputs for every target are always available at `config.themix.targets.<name>.output.*` or via `themix.lib.mkTheme { inherit pkgs; scheme = "carbonfox"; }`.
