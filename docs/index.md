# themix

`themix` applies a single color palette, font set, cursor theme, and terminal opacity across NixOS system options, wrapped packages ([lassulus/wrappers](https://github.com/lassulus/wrappers)), and [Hjem](https://github.com/feel-co/hjem).

Built-in color schemes are loaded from nixpkgs packages (`base16-schemes`, `base24-schemes`, `catppuccin`, `nightfox-nvim`, `tokyonight-nvim`). Delivery prefers native NixOS options first, wrapped packages second, and Hjem files last.

## Pages

- [Getting Started](getting-started.md) - installation, enabling targets, Hjem integration
- [Colors & Appearance](colors-and-themes.md) - schemes, Base16/Base24, custom colors, fonts, cursor, opacity
- [Delivery Modes](delivery-modes.md) - NixOS, wrappers, Hjem sidecar files, pure outputs
- [Custom Targets](custom-targets.md) - templates and `mkTargetModule`
- [Targets Reference](targets/index.md) - all 28 built-in targets

Source: [github.com/higgs-porter-bridges/themix](https://github.com/higgs-porter-bridges/themix)
