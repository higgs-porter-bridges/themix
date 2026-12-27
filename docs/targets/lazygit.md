# lazygit

Themes `lazygit` UI borders, highlights, and status colors.

- **Target:** `themix.targets.lazygit`
- **Modes:** `nixos` (default), `wrapper`, `hjem`, `none`
- **Auto-enable:** when `programs.lazygit.enable = true`

## What it sets

`gui.theme`: active, inactive, and search borders, options text, selected line background, cherry-picked commit colors, unstaged changes, and default foreground.

## Modes

- **NixOS (`nixos`):** sets `programs.lazygit.settings.gui.theme` with `lib.mkDefault` (writes `/etc/xdg/lazygit/config.yml`).
- **Wrapper (`wrapper`):** `config.themix.wrapperModules.lazygit` sets `settings.gui.theme` with `lib.mkDefault`.
- **Hjem (`hjem`):** writes `~/.config/lazygit/themix.yml`. Layer with an existing config via `LG_CONFIG_FILE`:
  ```sh
  LG_CONFIG_FILE="$HOME/.config/lazygit/themix.yml,$HOME/.config/lazygit/config.yml"
  ```
  With `autoInclude = true`, writes `lazygit/config.yml` directly (via `lib.mkDefault`).
- **Output:** `config.themix.targets.lazygit.output.{theme,settings,configFile,wrapperModule}`.
