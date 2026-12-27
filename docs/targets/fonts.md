# Fonts

Installs your chosen font packages and sets them as system defaults through fontconfig.

| | |
| --- | --- |
| **Target name** | `fonts` |
| **Modes** | `nixos` (default), `none` |
| **Auto-enabled** | When any role in `themix.fonts` has a `name` or `package` set |
| **Also uses** | `themix.fonts` (`monospace`, `sansSerif`, `serif`, `emoji`) |

## What gets themed

- Installs every configured font package into `fonts.packages`
- Sets system default families in `fonts.fontconfig.defaultFonts` for whichever roles you name (`monospace`, `sansSerif`, `serif`, `emoji`)

## How to enable

Define one or more font roles (see [Colors & Appearance](../colors-and-themes.md#fonts)):

```nix
themix.fonts.monospace = {
  package = pkgs.nerd-fonts.hasklug;
  name = "Hasklug Nerd Font";
  size = 11;
};
```

With `themix.autoEnable = true`, `fonts` activates automatically once at least one font role has a `name` or `package`. Otherwise, add `themix.targets.fonts.enable = true;`.

## Ways to use it

### NixOS (default)

Adds packages to `fonts.packages` and sets `fonts.fontconfig.defaultFonts` with low priority so your own defaults still win.

### Pure output

Available at `config.themix.targets.fonts.output` (`packages` and `defaultFonts`).

## Good to know

If a font role only sets `size` (no `package` or `name`), it won't trigger auto-enabling this target.

---

[← All targets](README.md) · [Docs home](../README.md)
