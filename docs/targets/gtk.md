# GTK

Themes GTK 3, GTK 4, and libadwaita colors, polarity, font, and cursor.

- **Target:** `themix.targets.gtk`
- **Modes:** `both` (default), `hjem`, `nixos`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)
- **Reads:** `themix.fonts.sansSerif`, `themix.cursor`, `themix.polarity`

## What it sets

- dconf `org/gnome/desktop/interface.color-scheme` (`prefer-dark` or `prefer-light`, plus `gtk-theme` if `themeName` is set)
- GTK 3/4 `@define-color` overrides (window, view, headerbar, card, dialog, popover, sidebar, borders, selection, accent, destructive, warning, success)
- GTK 3/4 `settings.ini` (dark preference, optional theme name, cursor, sans-serif font)

## Modes

- **NixOS (`nixos`, `both`):** enables `programs.dconf` and adds a user dconf profile setting `org/gnome/desktop/interface`.
- **Hjem (`hjem`, `both`):** writes `gtk-{3,4}.0/themix.css` (when `applyCss = true`) and `gtk-{3,4}.0/settings.ini` (when `hjem.manageSettings = true`, via `lib.mkDefault`).
  To load the CSS manually in `gtk-{3,4}.0/gtk.css`:
  ```css
  @import url("themix.css");
  ```
  With `autoInclude = true`, that `@import` line is prepended to `gtk-{3,4}.0/gtk.css`.
- **Output:** `config.themix.targets.gtk.output.{settings,dconfSettings,css,settingsFile,cssFile}`.

## Options

Under `themix.targets.gtk`:

- `applyCss` (default: `true`) - write `gtk-{3,4}.0/themix.css`.
- `themeName` (default: `null`) - optional `gtk-theme-name` and dconf `gtk-theme` (e.g. `"adw-gtk3-dark"`).
- `dconf` (default: `true`) - set `org/gnome/desktop/interface` via `programs.dconf`.
- `hjem.manageSettings` (default: `true`) - write `gtk-{3,4}.0/settings.ini`.
- `hjem.autoInclude` (default: `themix.hjem.autoInclude`) - prepend `@import` into `gtk-{3,4}.0/gtk.css`.
