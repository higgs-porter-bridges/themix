# fzf

Themes the `fzf` fuzzy finder globally through environment variables — without overwriting your own layout, height, or keybinding flags.

| | |
| --- | --- |
| **Target name** | `fzf` |
| **Modes** | `nixos` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |

## What gets themed

Background, foreground, active line (`bg+` / `fg+`), prompt, pointer, marker, spinner, info text, header, borders, and match highlights.

## How to enable

With `themix.autoEnable = true`, `fzf` is already on. To enable it manually:

```nix
themix.targets.fzf.enable = true;
```

## Ways to use it

### NixOS (default)

Exports `FZF_DEFAULT_OPTS_FILE` in `environment.variables` (with low priority).

### Hjem

Exports `FZF_DEFAULT_OPTS_FILE` in `environment.sessionVariables` (with low priority).

### Pure output

Available at `config.themix.targets.fzf.output` (`colors`, `colorSpec`, `opts`, and `optsFile`).

## Options

- `themix.targets.fzf.useOptsFile` (default: `true`) — export `FZF_DEFAULT_OPTS_FILE` instead of `FZF_DEFAULT_OPTS`. Keeping this `true` lets your own `FZF_DEFAULT_OPTS` (layout, height, keybindings) layer cleanly on top without clashing. Set it to `false` only if you want `--color=...` exported directly in `FZF_DEFAULT_OPTS`.

---

[← All targets](README.md) · [Docs home](../README.md)
