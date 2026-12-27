# Delivery Modes

Targets default to the least intrusive delivery mechanism available:

1. **NixOS (`nixos`)** - for system targets (`console`, `limine`, `ly`, `fonts`, `fzf`, `spicetify`) and apps with native `programs.*` modules (`bat`, `foot`, `lazygit`, `starship`, `tmux`, `yazi`). Writes nothing to `~`.
2. **Wrappers (`wrapper`)** - default for remaining apps (`alacritty`, `btop`, `fuzzel`, `ghostty`, `helix`, `imv`, `kitty`, `mako`, `mpv`, `niri`, `rofi`, `waybar`, `zathura`). Exposes modules under `config.themix.wrapperModules.<name>` without writing files to `~`.
3. **Hjem (`hjem`)** - fallback for user dotfiles when opted into (`mode = "hjem"` or `defaultAppMode = "hjem"`), and paired with NixOS (`mode = "both"`) for `cursor`, `gtk`, and `qt`.

Override any target with `themix.targets.<name>.mode = "...";`.

| Mode | Effect |
| --- | --- |
| `nixos` | Sets NixOS system or `programs.*` options. |
| `wrapper` | Skips `~/.config` writes; consume via `config.themix.wrapperModules.<name>`. |
| `hjem` | Writes theme files via Hjem. |
| `both` | Applies both NixOS and Hjem outputs (`cursor`, `gtk`, `qt`). |
| `none` | Generates `output.*` only; touches neither NixOS nor Hjem. |

## Wrappers

`themix.defaultAppMode` defaults to `"wrapper"` and applies to app targets without a native NixOS module. Native NixOS targets stay on `"nixos"` unless overridden per target.

`config.themix.wrapperModules.<name>` is populated for every enabled wrapper-capable target regardless of its `mode`, so NixOS, wrapper, and Hjem targets can be mixed freely.

```nix
{ config, inputs, pkgs, ... }:
let
  myWrappers = inputs.themix.lib.mergeWrapperModules config.themix.wrapperModules {
    ghostty.settings.window-padding-x = 16;
    yazi.theme.mgr.hovered.bold = false;
  };
in
{
  themix = {
    enable = true;
    autoEnable = true;
  };

  environment.systemPackages = [
    (inputs.wrappers.wrapperModules.ghostty.apply {
      inherit pkgs;
      imports = [ myWrappers.ghostty ];
    }).wrapper
  ];
}
```

## Hjem and `autoInclude`

`themix.hjem.autoInclude` defaults to `false`. App targets in `hjem` mode only write separate sidecar files (such as `ghostty/themix.conf` or `waybar/themix.css`) and do not modify main config files (`ghostty/config`, `waybar/style.css`, etc.).

If your main configs are Hjem `.text` files and you want include lines prepended automatically:

```nix
themix = {
  hjem.autoInclude = true;
  targets.btop.hjem.autoInclude = false; # btop rewrites btop.conf on exit
};
```

`gtk` writes `gtk-{3,4}.0/settings.ini` and `qt` writes `qt{5,6}ct.conf` by default (with `lib.mkDefault`). Disable those with `themix.targets.gtk.hjem.manageSettings = false;` and `themix.targets.qt.hjem.manageConfig = false;`.

## Pure outputs

Every target exposes its generated files and attribute sets at `config.themix.targets.<name>.output`.

To evaluate a theme outside NixOS or Hjem:

```nix
let
  theme = inputs.themix.lib.mkTheme {
    inherit pkgs;
    scheme = "carbonfox";
  };
in
theme.targets.ghostty.output.themeFile
```
