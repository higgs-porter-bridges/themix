# Spicetify

Applies your active color palette to Spotify through `spicetify-nix`.

| | |
| --- | --- |
| **Target name** | `spicetify` |
| **Modes** | `nixos` (default), `none` |
| **Auto-enabled** | When `programs.spicetify.enable = true` |

## What gets themed

Sets Spotify's custom color scheme: main background, sidebar, player, cards, shadows, primary and secondary text, selected rows, active tabs, buttons (normal, active, disabled), notifications (normal and error), and miscellaneous borders.

## How to enable

With `themix.autoEnable = true`, `spicetify` turns on automatically whenever `programs.spicetify.enable = true` is set in your NixOS configuration. To enable it manually:

```nix
themix.targets.spicetify.enable = true;
```

## Ways to use it

### NixOS (default)

Sets `programs.spicetify.colorScheme = "custom"` and fills in `programs.spicetify.customColorScheme` with low priority, so any color you override yourself still wins.

### Pure output

Available at `config.themix.targets.spicetify.output.customColorScheme`.

## Good to know

This target only writes `programs.spicetify` options when the `spicetify-nix` NixOS module is imported — if you don't have it installed, it safely does nothing.

---

[← All targets](README.md) · [Docs home](../README.md)
