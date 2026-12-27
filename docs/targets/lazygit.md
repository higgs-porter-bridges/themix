# lazygit

Themes the `lazygit` terminal Git UI with matching borders, highlights, and status colors.

| | |
| --- | --- |
| **Target name** | `lazygit` |
| **Modes** | `nixos` (default), `wrapper`, `hjem`, `none` |
| **Auto-enabled** | When `programs.lazygit.enable = true` |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |

## What gets themed

- Active, inactive, and search-mode panel borders
- Option hints and default foreground text
- Selected row background
- Cherry-picked commits and unstaged change indicators

## How to enable

With `themix.autoEnable = true`, `lazygit` turns on automatically whenever `programs.lazygit.enable = true` is set in NixOS. To enable it manually:

```nix
themix.targets.lazygit.enable = true;
```

## Ways to use it

### NixOS (default)

Sets `programs.lazygit.settings.gui.theme` with low priority (writing `/etc/xdg/lazygit/config.yml`), so your own `programs.lazygit.settings` stay intact and win on conflict. No files are written into your home directory.

### Wrapper

Available at `config.themix.wrapperModules.lazygit`, applying `settings.gui.theme` with low priority so your own lazygit settings sit cleanly alongside it. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/lazygit/themix.yml` without touching your `lazygit/config.yml`.

Because `lazygit` doesn't have an `include` directive inside `config.yml`, the cleanest way to layer both files is via `LG_CONFIG_FILE`:

```sh
LG_CONFIG_FILE="$HOME/.config/lazygit/themix.yml,$HOME/.config/lazygit/config.yml"
```

With `autoInclude = true`, themix writes `lazygit/config.yml` directly (at low priority, so a `config.yml` you manage yourself still wins).

### Pure output

Available at `config.themix.targets.lazygit.output` (`theme`, `settings`, `configFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
