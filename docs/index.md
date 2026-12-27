# themix Documentation

Welcome! **themix** is a lightweight theming framework for NixOS. You pick a color palette once — plus optional fonts, cursor, and terminal opacity — and themix turns it into ready-to-use themes for your bootloader, login screen, desktop toolkits, compositor, terminal, and everyday apps.

## The Big Picture

Everything in themix flows through three simple ideas:

1. **One source of truth** — Built-in schemes come straight from official NixOS packages (`base16-schemes`, `base24-schemes`, `catppuccin`, `nightfox-nvim`, and `tokyonight-nvim`) instead of hardcoded color tables. You can also load any Base16/Base24 YAML file or give themix a handful of your own colors, and it fills in the rest automatically — including readable text colors for buttons, selections, and highlights.
2. **Keep your home directory clean** — themix delivers each theme in a clear priority order:
   1. **Native NixOS options (`nixos`)** first, whenever NixOS has a module for it (`console`, `limine`, `ly`, `fonts`, `fzf`, `spicetify`, `bat`, `foot`, `lazygit`, `starship`, `tmux`, `yazi`).
   2. **Wrapped apps (`wrapper`)** second, exposing ready-to-use modules under `config.themix.wrapperModules` for apps without a native NixOS settings module (powered by [lassulus/wrappers](https://github.com/lassulus/wrappers)).
   3. **Hjem (`hjem`)** last, as a clean fallback whenever you want declarative theme files in `~/.config` (or for toolkit/cursor files like GTK, Qt, and fallback icons that NixOS can't set on its own).
3. **Stay out of your way** — When Hjem *is* used, app targets only drop their own separate theme file (like `ghostty/themix.conf` or `yazi/flavors/themix.yazi/flavor.toml`) and never overwrite your personal config files unless you opt in with `autoInclude`.

## Guides

- **[Getting Started](getting-started.md)** — Add themix to your flake, turn it on, and decide between turning targets on automatically or one by one.
- **[Colors & Appearance](colors-and-themes.md)** — See the built-in schemes and their NixOS package sources, use Base16/Base24 files, tweak colors, and configure fonts, cursor, and opacity.
- **[Delivery Modes](delivery-modes.md)** — Understand the NixOS → wrapper → Hjem priority, sidecar files, `autoInclude`, and pure outputs.
- **[Custom Targets](custom-targets.md)** — Add your own app or template to themix so it shares the same palette as everything else.

## Targets

Browse every supported app and system component in the **[Targets Reference](targets/index.md)**, where each target has its own page explaining what gets themed, how to enable it, and how to plug it into your setup.

---

[Back to GitHub repository](https://github.com/higgs-porter-bridges/themix)
