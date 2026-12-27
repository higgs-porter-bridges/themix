# tmux

Themes tmux's status bar, window tabs, pane borders, messages, and copy-mode selection.

| | |
| --- | --- |
| **Target name** | `tmux` |
| **Modes** | `nixos` (default), `wrapper`, `hjem`, `none` |
| **Auto-enabled** | When `programs.tmux.enable = true` |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |

## What gets themed

- Status bar background, left accent badge, and right text
- Inactive and active window titles
- Active and inactive pane borders
- Command/status messages and selection/copy mode highlights

## How to enable

With `themix.autoEnable = true`, `tmux` turns on automatically whenever `programs.tmux.enable = true` is set in NixOS. To enable it manually:

```nix
themix.targets.tmux.enable = true;
```

## Ways to use it

### NixOS (default)

Prepends the theme lines to `programs.tmux.extraConfig` (writing `/etc/tmux.conf`), so anything you add later in `programs.tmux.extraConfig` can still override individual styles. No files are written into your home directory.

### Wrapper

Available at `config.themix.wrapperModules.tmux`, prepending the theme lines to `extraConfig` so later lines in your config can still override them. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/tmux/themix.conf` without touching your `tmux.conf`.

To load it from your own `tmux/tmux.conf`, add:

```tmux
source-file ~/.config/tmux/themix.conf
```

With `autoInclude = true`, themix prepends a `source-file` line pointing at the generated store file to `tmux/tmux.conf`.

### Pure output

Available at `config.themix.targets.tmux.output` (`confText`, `confFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
