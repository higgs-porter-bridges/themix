# bat

Generates a TextMate syntax theme (`themix.tmTheme`) and prebuilt theme cache for `bat`.

- **Target:** `themix.targets.bat`
- **Modes:** `nixos` (default), `wrapper`, `hjem`, `none`
- **Auto-enable:** when `programs.bat.enable = true`

## What it sets

Background, foreground, caret, selection, line highlight, gutter, syntax scopes (comments, strings, constants, keywords, functions, types, variables, properties, tags), and diff scopes.

## Modes

- **NixOS (`nixos`):** sets `programs.bat.settings.theme = "themix"` (`/etc/bat/config`) and exports `BAT_CACHE_PATH` pointing to a prebuilt store cache (containing `themix` and `bat`'s built-in themes), both with `lib.mkDefault`.
- **Wrapper (`wrapper`):** `config.themix.wrapperModules.bat` sets `env.BAT_THEME = "themix"` and `env.BAT_CACHE_PATH` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/bat/themes/themix.tmTheme` and `~/.config/bat/themix.conf`. Add `--theme="themix"` to `~/.config/bat/config` (or enable `autoInclude = true` to prepend it).
- **Output:** `config.themix.targets.bat.output.{themeText,themeFile,configFile,cacheDir,wrapperModule}`.

## Notes

- In `nixos` and `wrapper` modes, `BAT_CACHE_PATH` points into the read-only Nix store. If you add other custom `.tmTheme` files and need `bat cache --build`, use `mode = "hjem"` or override `BAT_CACHE_PATH`.
- In `hjem` mode, run `bat cache --build` after installing or updating `themix.tmTheme`.
