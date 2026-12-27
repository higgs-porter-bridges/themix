# tmux

Themes tmux status bar, window titles, pane borders, messages, and copy mode.

- **Target:** `themix.targets.tmux`
- **Modes:** `nixos` (default), `wrapper`, `hjem`, `none`
- **Auto-enable:** when `programs.tmux.enable = true`

## What it sets

`status-style`, `status-left-style`, `status-right-style`, `window-status-style`, `window-status-current-style`, `pane-border-style`, `pane-active-border-style`, `message-style`, `message-command-style`, and `mode-style`.

## Modes

- **NixOS (`nixos`):** prepends the theme lines to `programs.tmux.extraConfig` (`/etc/tmux.conf`) via `lib.mkBefore`.
- **Wrapper (`wrapper`):** `config.themix.wrapperModules.tmux` prepends the theme lines to `extraConfig`.
- **Hjem (`hjem`):** writes `~/.config/tmux/themix.conf`. Source manually in `tmux/tmux.conf`:
  ```tmux
  source-file ~/.config/tmux/themix.conf
  ```
  With `autoInclude = true`, prepends `source-file "<store path>"` to `tmux/tmux.conf`.
- **Output:** `config.themix.targets.tmux.output.{confText,confFile,wrapperModule}`.
