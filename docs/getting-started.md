# Getting Started

Setting up themix takes just a few lines. You decide how hands-off or hands-on you want to be: turn everything safe on at once with `autoEnable`, or opt into each app individually.

## 1. Add themix to your flake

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

## 2. Import the module and enable it

Inside your NixOS configuration:

```nix
{ inputs, pkgs, ... }:
{
  imports = [ inputs.themix.nixosModules.default ];

  themix = {
    enable = true;
    autoEnable = true;
    scheme = "tokyo-night";
  };
}
```

themix automatically uses native NixOS `programs.*` options wherever they exist, defaults remaining apps to `wrapper` mode (so no files are written into your home directory), and keeps Hjem ready as a fallback.

## Two ways to pick targets

### Option A: Automatic (`autoEnable = true`)

This is the easiest starting point. themix enables:

- General app and desktop targets.
- Optional system and native-program targets (`limine`, `ly`, `spicetify`, `bat`, `foot`, `lazygit`, `starship`, `tmux`, `yazi`) **only if** you already have that service or `programs.<name>.enable = true` turned on in NixOS.
- `fonts` and `cursor` **only if** you've actually configured fonts or a cursor.

Don't want themix touching a specific app? Turn just that one off:

```nix
themix.targets.mpv.enable = false;
```

### Option B: Manual (default)

When `autoEnable` is left at its default (`false`), nothing turns on until you ask for it:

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

## Using Hjem as a fallback

If you already use [Hjem](https://github.com/feel-co/hjem) in your NixOS configuration, you don't need to import anything extra. themix automatically registers its Hjem module and passes along your NixOS theme settings.

- Any user can still override settings (like picking a different accent color or switching an app to `mode = "hjem"`) inside their Hjem config.
- To turn off automatic Hjem integration, set `themix.hjem.autoImport = false;` in NixOS.
- If you use Hjem **without** the NixOS module, import `inputs.themix.hjemModules.default` directly in Hjem and set `themix.enable = true;` (and `defaultAppMode = "hjem";` if you want app dotfiles written by default).

> **Tip:** Whenever Hjem is used, app targets only write separate theme files by default (so they never collide with your existing dotfiles). See [Delivery Modes](delivery-modes.md) for details.

## What to read next

- Pick your palette, fonts, cursor, and opacity in [Colors & Appearance](colors-and-themes.md).
- See how NixOS, wrappers, and Hjem fit together in [Delivery Modes](delivery-modes.md).
- Check the page for your favorite app in the [Targets Reference](targets/README.md).

---

[Docs home](README.md) · [Colors & Appearance →](colors-and-themes.md)
