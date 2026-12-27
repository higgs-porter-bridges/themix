# Delivery Modes

themix tries to keep your home directory as clean as possible. Whenever a theme can be applied declaratively through NixOS itself or baked directly into a wrapped app, it does that first — and keeps [Hjem](https://github.com/feel-co/hjem) as a clean fallback.

## Default Priority

1. **Native NixOS (`nixos`)** — Used automatically whenever NixOS has a module or system option for the target. That covers system pieces (`console`, `limine`, `ly`, `fonts`, `fzf`, `spicetify`) as well as apps with native `programs.*` modules (`bat`, `foot`, `lazygit`, `starship`, `tmux`, `yazi`). No files written into your home directory.
2. **Wrapped apps (`wrapper`)** — The default for app targets without a native NixOS settings module (`alacritty`, `btop`, `fuzzel`, `ghostty`, `helix`, `imv`, `kitty`, `mako`, `mpv`, `niri`, `rofi`, `waybar`, `zathura`). Themes are exposed under `config.themix.wrapperModules.<name>` so you can wrap each package directly without touching `~`.
3. **Hjem (`hjem`)** — Used as a fallback when you explicitly switch an app to `mode = "hjem"` (or set `defaultAppMode = "hjem"`), and automatically paired with NixOS (`mode = "both"`) for `cursor`, `gtk`, and `qt` where NixOS alone doesn't cover toolkit or fallback icon files.

You can always override any single target with `themix.targets.<name>.mode = "...";`, or use `mode = "none"` to only generate pure outputs.

## All Available Modes

| Mode | What it does |
| --- | --- |
| `nixos` | Applies NixOS system or `programs.*` options. |
| `wrapper` | Skips writing dotfiles to `~/.config` and lets you consume the theme through `config.themix.wrapperModules`. |
| `hjem` | Writes theme files into your home directory via Hjem. |
| `both` | Applies both NixOS and Hjem parts (used by `cursor`, `gtk`, and `qt`). |
| `none` | Generates the theme outputs without applying anything to your system or home directory. |

## Wrapped Apps (`lassulus/wrappers`)

`themix.defaultAppMode` defaults to `"wrapper"`. It controls app targets that don't have a native NixOS `programs.*` module — targets with native NixOS modules stay on `"nixos"` unless you explicitly switch them.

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

### Mixing modes freely

`config.themix.wrapperModules.<name>` is populated for **every enabled wrapper-capable target**, regardless of its `mode`. You can use native NixOS options for `foot` and `yazi`, wrap `ghostty` and `niri`, and fall back to Hjem for `btop` or `imv` all in the same config.

## Hjem Fallback & Safe Sidecar Files

When a target runs in `hjem` mode, `themix.hjem.autoInclude` defaults to `false`.

That means app targets **only write their own standalone theme file** — such as `ghostty/themix.conf`, `btop/themes/themix.theme`, or `waybar/themix.css` — and **never touch your main config files** (`ghostty/config`, `btop/btop.conf`, `style.css`, etc.). You won't get sudden conflicts with existing files or hand-managed dotfiles.

Each target's page under [Targets Reference](targets/README.md) shows the exact file it creates and the one line to add if you include it yourself.

### Opting into automatic includes

If you write your app configs as inline text in Hjem and want themix to add the include line for you:

```nix
themix = {
  hjem.autoInclude = true;

  # You can still opt out per target
  targets.btop.hjem.autoInclude = false; # btop saves changes back to btop.conf
};
```

> **Note on GTK and Qt:** `gtk` writes `settings.ini` and `qt` writes `qt5ct.conf` / `qt6ct.conf` by default (with low priority so your own definitions still win). You can turn those off with `themix.targets.gtk.hjem.manageSettings = false;` and `themix.targets.qt.hjem.manageConfig = false;`.

## Using Pure Outputs Directly

Every target always exposes its generated files and settings under:

```nix
config.themix.targets.<name>.output
```

And if you want to generate a theme completely outside NixOS or Hjem (for example in a standalone flake or custom script), use `mkTheme`:

```nix
let
  theme = inputs.themix.lib.mkTheme {
    inherit pkgs;
    scheme = "carbonfox";
  };
in
theme.targets.ghostty.output.themeFile
```

---

[← Colors & Appearance](colors-and-themes.md) · [Custom Targets →](custom-targets.md)
