# mpv

Themes the `mpv` media player's on-screen display (OSD).

| | |
| --- | --- |
| **Target name** | `mpv` |
| **Modes** | `wrapper` (default), `hjem`, `none` |
| **Auto-enabled** | Yes (when `themix.autoEnable = true`) |
| **Supports `autoInclude`** | Yes *(when using `hjem` mode)* |

## What gets themed

OSD text, background, border, and shadow colors (`osd-color`, `osd-back-color`, `osd-border-color`, `osd-shadow-color`).

## How to enable

With `themix.autoEnable = true`, `mpv` is already on. To enable it manually:

```nix
themix.targets.mpv.enable = true;
```

## Ways to use it

### Wrapper (default)

Available at `config.themix.wrapperModules.mpv`, prepending the OSD lines to `mpv.conf` so later lines in your config can still override them. See [Delivery Modes](../delivery-modes.md#wrapped-apps-lassuluswrappers).

### Hjem (fallback)

Writes `~/.config/mpv/themix.conf` without touching your `mpv/mpv.conf`.

To load it from your own `mpv/mpv.conf`, add:

```ini
include=~~/themix.conf
```

With `autoInclude = true`, themix prepends `include=~~/themix.conf` to `mpv/mpv.conf`.

### Pure output

Available at `config.themix.targets.mpv.output` (`settings`, `confText`, `confFile`, and `wrapperModule`).

---

[← All targets](README.md) · [Docs home](../README.md)
