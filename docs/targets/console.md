# Console

Themes the Linux virtual console (the plain text TTY you see before or outside a graphical session).

| | |
| --- | --- |
| **Target name** | `console` |
| **Modes** | `nixos` (default), `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |

## What gets themed

All 16 terminal colors of the Linux TTY (`console.colors`), matched to your active palette's normal and bright ANSI colors.

## How to enable

If you use `themix.autoEnable = true`, `console` is already turned on. Otherwise:

```nix
themix.targets.console.enable = true;
```

## Ways to use it

### NixOS (default)

Sets `console.colors` with low priority (`lib.mkDefault`), so setting `console.colors` yourself still wins.

### Pure output

Available at `config.themix.targets.console.output.colors` — the 16 hex strings (without `#`) ready for `console.colors`.

---

[← All targets](README.md) · [Docs home](../README.md)
