# Targets Reference

Each target in themix has its own page describing what gets themed, how to enable it, how each delivery mode behaves, and any helpful tips.

> All targets are **off by default** unless you set `themix.autoEnable = true`. Under `autoEnable`, targets gated on a NixOS service or `programs.*` option (`limine`, `ly`, `spicetify`, `bat`, `foot`, `lazygit`, `starship`, `tmux`, `yazi`) only turn on when you already have that service or program enabled, and `cursor`/`fonts` only turn on once configured.
>
> **Default delivery priority:** native NixOS (`nixos`) first → wrapped apps (`wrapper`) second → Hjem (`hjem`) as a fallback. `cursor`, `gtk`, and `qt` default to `both` so NixOS handles system settings while Hjem fills in toolkit and fallback icon files.

## System & Boot

| Target | What it themes | Modes *(default first)* | Auto-enabled |
| --- | --- | --- | --- |
| [console](console.md) | Linux TTY virtual console palette | `nixos`, `none` | Yes |
| [limine](limine.md) | Limine bootloader colors and terminal | `nixos`, `none` | When Limine is enabled |
| [ly](ly.md) | Ly terminal display manager | `nixos`, `none` | When Ly is enabled |

## Desktop & Toolkits

| Target | What it themes | Modes *(default first)* | Auto-enabled |
| --- | --- | --- | --- |
| [cursor](cursor.md) | System cursor package, env vars, fallback icon theme | `both`, `nixos`, `hjem`, `none` | When cursor is configured |
| [fonts](fonts.md) | System font packages and default font families | `nixos`, `none` | When any font is configured |
| [gtk](gtk.md) | GTK 3, GTK 4, and libadwaita colors and polarity | `both`, `hjem`, `nixos`, `none` | Yes |
| [qt](qt.md) | qt5ct and qt6ct color schemes, Fusion style, and fonts | `both`, `nixos`, `hjem`, `none` | Yes |

## Compositor, Bars & Launchers

| Target | What it themes | Modes *(default first)* | Auto-enabled |
| --- | --- | --- | --- |
| [fuzzel](fuzzel.md) | Fuzzel launcher colors and font | `wrapper`, `hjem`, `none` | Yes |
| [mako](mako.md) | Mako notification colors, urgency border, and font | `wrapper`, `hjem`, `none` | Yes |
| [niri](niri.md) | Niri borders, focus ring, backdrop, and cursor | `wrapper`, `hjem`, `none` | Yes |
| [rofi](rofi.md) | Rofi launcher palette and selection highlights | `wrapper`, `hjem`, `none` | Yes |
| [waybar](waybar.md) | Waybar CSS color variables | `wrapper`, `hjem`, `none` | Yes |

## Terminals & Multiplexer

| Target | What it themes | Modes *(default first)* | Auto-enabled |
| --- | --- | --- | --- |
| [alacritty](alacritty.md) | Alacritty palette, font, and opacity | `wrapper`, `hjem`, `none` | Yes |
| [foot](foot.md) | Foot palette, font, and opacity | `nixos`, `wrapper`, `hjem`, `none` | When `programs.foot.enable = true` |
| [ghostty](ghostty.md) | Ghostty theme/config, font, and opacity | `wrapper`, `hjem`, `none` | Yes |
| [kitty](kitty.md) | Kitty palette, tabs, borders, font, and opacity | `wrapper`, `hjem`, `none` | Yes |
| [tmux](tmux.md) | tmux status bar, pane borders, messages, and selection | `nixos`, `wrapper`, `hjem`, `none` | When `programs.tmux.enable = true` |

## Shell, CLI & Editors

| Target | What it themes | Modes *(default first)* | Auto-enabled |
| --- | --- | --- | --- |
| [bat](bat.md) | `bat` syntax highlighting theme | `nixos`, `wrapper`, `hjem`, `none` | When `programs.bat.enable = true` |
| [btop](btop.md) | `btop` UI, boxes, and meter/graph gradients | `wrapper`, `hjem`, `none` | Yes |
| [fzf](fzf.md) | `fzf` colors via `FZF_DEFAULT_OPTS_FILE` | `nixos`, `hjem`, `none` | Yes |
| [helix](helix.md) | Helix editor UI, syntax, diffs, and diagnostics | `wrapper`, `hjem`, `none` | Yes |
| [lazygit](lazygit.md) | `lazygit` borders, highlights, and status colors | `nixos`, `wrapper`, `hjem`, `none` | When `programs.lazygit.enable = true` |
| [starship](starship.md) | Starship named palette (`themix`) | `nixos`, `wrapper`, `hjem`, `none` | When `programs.starship.enable = true` |
| [yazi](yazi.md) | Yazi file manager flavor (tabs, modes, status, popups) | `nixos`, `wrapper`, `hjem`, `none` | When `programs.yazi.enable = true` |

## Media & Apps

| Target | What it themes | Modes *(default first)* | Auto-enabled |
| --- | --- | --- | --- |
| [imv](imv.md) | `imv` image viewer background and overlay | `wrapper`, `hjem`, `none` | Yes |
| [mpv](mpv.md) | `mpv` on-screen display (OSD) colors | `wrapper`, `hjem`, `none` | Yes |
| [spicetify](spicetify.md) | Spotify (via `spicetify-nix`) custom color scheme | `nixos`, `none` | When Spicetify is enabled |
| [zathura](zathura.md) | Zathura UI, completion, highlights, and recolor mode | `wrapper`, `hjem`, `none` | Yes |

---

[← Docs home](../README.md)
