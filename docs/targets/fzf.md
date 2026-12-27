# fzf

Themes `fzf` colors via environment variables.

- **Target:** `themix.targets.fzf`
- **Modes:** `nixos` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)

## What it sets

`--color=...` for `bg`, `bg+`, `fg`, `fg+`, `hl`, `hl+`, `prompt`, `pointer`, `marker`, `spinner`, `info`, `header`, and `border`.

## Modes

- **NixOS (`nixos`):** sets `environment.variables.FZF_DEFAULT_OPTS_FILE` (or `FZF_DEFAULT_OPTS` if `useOptsFile = false`) with `lib.mkDefault`.
- **Hjem (`hjem`):** sets the same variable in `environment.sessionVariables` with `lib.mkDefault`.
- **Output:** `config.themix.targets.fzf.output.{colors,colorSpec,opts,optsFile}`.

## Options

- `themix.targets.fzf.useOptsFile` (default: `true`) - export `FZF_DEFAULT_OPTS_FILE` instead of `FZF_DEFAULT_OPTS`, so user-defined `FZF_DEFAULT_OPTS` (layout, height, keybindings) still apply on top.
