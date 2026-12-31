# Targets Reference

Targets are disabled by default unless `themix.autoEnable = true`. Under `autoEnable`, targets tied to a NixOS service or `programs.*` module only activate when that option is enabled, and `cursor`/`fonts` only activate when configured.

Default mode order: `nixos` > `wrapper` > `hjem` (`both` for `cursor`, `gtk`, `qt`).

## System & Boot

| Target | Themes | Modes *(default first)* | Auto-enable condition |
| --- | --- | --- | --- |
| [console](console.md) | Linux TTY 16-color palette | `nixos`, `none` | always |
| [limine](limine.md) | Limine bootloader colors and terminal | `nixos`, `none` | `boot.loader.limine.enable` |
| [ly](ly.md) | Ly display manager | `nixos`, `none` | `services.displayManager.ly.enable` |

## Desktop & Toolkits

| Target | Themes | Modes *(default first)* | Auto-enable condition |
| --- | --- | --- | --- |
| [cursor](cursor.md) | Cursor package, env vars, `.icons/default/index.theme` | `both`, `nixos`, `hjem`, `none` | `themix.cursor` set |
| [fonts](fonts.md) | System font packages and fontconfig defaults | `nixos`, `none` | any `themix.fonts.*` set |
| [gtk](gtk.md) | GTK 3/4 CSS, `settings.ini`, dconf color-scheme | `both`, `hjem`, `nixos`, `none` | always |
| [qt](qt.md) | `qt5ct`/`qt6ct` palette, Fusion style, fonts | `both`, `nixos`, `hjem`, `none` | always |

## Compositor, Bars & Launchers

| Target | Themes | Modes *(default first)* | Auto-enable condition |
| --- | --- | --- | --- |
| [fuzzel](fuzzel.md) | Fuzzel colors and font | `wrapper`, `hjem`, `none` | always |
| [mako](mako.md) | Mako colors, high-urgency border, font | `wrapper`, `hjem`, `none` | always |
| [niri](niri.md) | Niri focus ring, borders, backdrop, cursor | `wrapper`, `hjem`, `none` | always |
| [rofi](rofi.md) | Rofi palette and selection styles | `wrapper`, `hjem`, `none` | always |
| [waybar](waybar.md) | Waybar `@define-color` variables | `wrapper`, `hjem`, `none` | always |

## Terminals & Multiplexer

| Target | Themes | Modes *(default first)* | Auto-enable condition |
| --- | --- | --- | --- |
| [alacritty](alacritty.md) | Alacritty palette, font, opacity | `wrapper`, `hjem`, `none` | always |
| [foot](foot.md) | Foot palette, font, opacity | `nixos`, `wrapper`, `hjem`, `none` | `programs.foot.enable` |
| [ghostty](ghostty.md) | Ghostty theme/config, font, opacity | `wrapper`, `hjem`, `none` | always |
| [kitty](kitty.md) | Kitty palette, tabs, borders, font, opacity | `wrapper`, `hjem`, `none` | always |
| [tmux](tmux.md) | tmux status bar, borders, messages, mode | `nixos`, `wrapper`, `hjem`, `none` | `programs.tmux.enable` |

## Shell, CLI & Editors

| Target | Themes | Modes *(default first)* | Auto-enable condition |
| --- | --- | --- | --- |
| [antigravity](antigravity.md) | Antigravity UI seeds and syntax theme plugin | `hjem`, `none` | opt-in |
| [bat](bat.md) | `bat` TextMate theme and cache | `nixos`, `wrapper`, `hjem`, `none` | `programs.bat.enable` |
| [btop](btop.md) | `btop` UI, boxes, meter/graph gradients | `wrapper`, `hjem`, `none` | always |
| [fzf](fzf.md) | `fzf` colors via `FZF_DEFAULT_OPTS_FILE` | `nixos`, `hjem`, `none` | always |
| [helix](helix.md) | Helix UI, syntax, diffs, diagnostics | `wrapper`, `hjem`, `none` | always |
| [lazygit](lazygit.md) | `lazygit` borders, highlights, status | `nixos`, `wrapper`, `hjem`, `none` | `programs.lazygit.enable` |
| [starship](starship.md) | Starship `themix` palette | `nixos`, `wrapper`, `hjem`, `none` | `programs.starship.enable` |
| [yazi](yazi.md) | Yazi theme / flavor | `nixos`, `wrapper`, `hjem`, `none` | `programs.yazi.enable` |

## Media & Apps

| Target | Themes | Modes *(default first)* | Auto-enable condition |
| --- | --- | --- | --- |
| [imv](imv.md) | `imv` background and overlay | `wrapper`, `hjem`, `none` | always |
| [mpv](mpv.md) | `mpv` OSD colors | `wrapper`, `hjem`, `none` | always |
| [spicetify](spicetify.md) | `spicetify-nix` custom color scheme | `nixos`, `none` | `programs.spicetify.enable` |
| [strata](strata.md) | Strata semantic UI and code-preview theme | `hjem`, `none` | `programs.strata.enable` |
| [zathura](zathura.md) | Zathura UI, highlights, recolor endpoints | `wrapper`, `hjem`, `none` | always |
