# Qt

Themes Qt 5 and Qt 6 apps via `qt5ct` and `qt6ct`.

- **Target:** `themix.targets.qt`
- **Modes:** `both` (default), `nixos`, `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)
- **Reads:** `themix.fonts.sansSerif` (general), `themix.fonts.monospace` (fixed)

## What it sets

- `qt.enable = true` and `qt.platformTheme = "qt5ct"` on NixOS
- Active, inactive, and disabled `QPalette` color roles for `qt5ct`/`qt6ct`
- `Fusion` style with custom palette and configured fonts

## Modes

- **NixOS (`nixos`, `both`):** sets `qt.enable` and `qt.platformTheme = "qt5ct"` with `lib.mkDefault`.
- **Hjem (`hjem`, `both`):** writes `qt{5,6}ct/colors/themix.conf`, and writes `qt{5,6}ct/qt{5,6}ct.conf` with `lib.mkDefault` when `hjem.manageConfig = true`.
- **Output:** `config.themix.targets.qt.output.{colorScheme,colorSchemeFile,qtctSettings,qt5ctFile,qt6ctFile}`.

## Options

- `themix.targets.qt.hjem.manageConfig` (default: `true`) - write `qt5ct.conf` and `qt6ct.conf` in Hjem mode. Disable if you manage those files yourself and only want the color scheme files.
