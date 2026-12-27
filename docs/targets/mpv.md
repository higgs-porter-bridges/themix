# mpv

Themes the `mpv` on-screen display (OSD).

- **Target:** `themix.targets.mpv`
- **Modes:** `wrapper` (default), `hjem`, `none`
- **Auto-enable:** always (when `themix.autoEnable = true`)

## What it sets

`osd-color`, `osd-back-color`, `osd-border-color`, and `osd-shadow-color`.

## Modes

- **Wrapper (`wrapper`):** `config.themix.wrapperModules.mpv` prepends the OSD lines to `mpv.conf`.
- **Hjem (`hjem`):** writes `~/.config/mpv/themix.conf`. Include manually in `mpv/mpv.conf`:
  ```ini
  include=~~/themix.conf
  ```
  With `autoInclude = true`, prepends `include=~~/themix.conf` to `mpv/mpv.conf`.
- **Output:** `config.themix.targets.mpv.output.{settings,confText,confFile,wrapperModule}`.
