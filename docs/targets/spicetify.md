# Spicetify

Applies the active palette to Spotify via `spicetify-nix`.

- **Target:** `themix.targets.spicetify`
- **Modes:** `nixos` (default), `none`
- **Auto-enable:** when `programs.spicetify.enable = true`

## What it sets

`programs.spicetify.colorScheme = "custom"` and `programs.spicetify.customColorScheme` (text, subtext, main, sidebar, player, card, shadow, selected-row, buttons, active tab, notifications, misc).

## Modes

- **NixOS (`nixos`):** sets `programs.spicetify.{colorScheme,customColorScheme}` with `lib.mkDefault` when the `spicetify-nix` NixOS module is imported.
- **Output:** `config.themix.targets.spicetify.output.customColorScheme`.

## Notes

Does nothing if `programs.spicetify` is not defined in your NixOS configuration.
