# Cursor

Installs and sets your default mouse cursor theme and size across NixOS, environment variables, and X/Wayland fallback icon config.

| | |
| --- | --- |
| **Target name** | `cursor` |
| **Modes** | `both` (default), `nixos`, `hjem`, `none` |
| **Auto-enabled** | When `themix.cursor` has a `name`, `package`, or `size` set |
| **Also uses** | `themix.cursor` |

## What gets themed

- Installs your cursor theme package on the system (when `package` is set)
- Exports `XCURSOR_THEME`, `HYPRCURSOR_THEME`, `XCURSOR_SIZE`, and `HYPRCURSOR_SIZE`
- Writes a default fallback `~/.icons/default/index.theme` so apps that don't check environment variables still pick up the right cursor

## How to enable

Configure your cursor first (see [Colors & Appearance](../colors-and-themes.md#cursor)):

```nix
themix.cursor = {
  package = pkgs.bibata-cursors;
  name = "Bibata-Modern-Ice";
  size = 24;
};
```

With `themix.autoEnable = true`, the target turns on automatically as soon as `themix.cursor` is set. Otherwise, add `themix.targets.cursor.enable = true;`.

## Ways to use it

### Both (default)

Runs the NixOS and Hjem parts together.

### NixOS (`mode = "nixos"` or `"both"`)

Adds the cursor package to `environment.systemPackages` and sets the cursor environment variables with low priority.

### Hjem (`mode = "hjem"` or `"both"`)

Writes `~/.icons/default/index.theme` (inheriting your cursor name) with low priority, so an existing definition of yours still wins.

### Pure output

Available at `config.themix.targets.cursor.output` (`package`, `name`, `size`, `variables`, and `indexThemeFile`).

## Good to know

- Even if you don't set `themix.cursor` in NixOS, setting it inside a user's Hjem config will still auto-enable the cursor target for that user (when `autoEnable = true`).
- [GTK](gtk.md) and [Niri](niri.md) also pick up `themix.cursor` automatically.

---

[← All targets](README.md) · [Docs home](../README.md)
