{
  modes = [
    "hjem"
    "wrapper"
    "none"
  ];
  defaultMode = "hjem";
  isApp = true;

  options =
    {
      lib,
      defaults ? { },
    }:
    let
      defaultHjem = defaults.hjem or { };
    in
    {
      transparent = lib.mkOption {
        type = lib.types.bool;
        default = defaults.transparent or false;
        description = "Leave `main_bg` empty so btop inherits terminal transparency.";
      };

      hjem = {
        autoInclude = lib.mkOption {
          type = lib.types.nullOr lib.types.bool;
          default = defaultHjem.autoInclude or null;
          description = ''
            Override `themix.hjem.autoInclude` for btop. When true, prepends
            `color_theme = "themix"` to `xdg.config.files."btop/btop.conf".text`.
            Note: btop writes back to `btop.conf` on exit, so leaving this false
            (and picking the `themix` theme in btop or using `wrapper` mode) avoids read-only errors.
          '';
        };
      };
    };

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      hjemAutoInclude ? false,
      ...
    }:
    let
      c = theme.colors;
      b = theme.bright;
      transparent = cfg.transparent or false;
      cfgAutoInclude = (cfg.hjem or { }).autoInclude or null;
      autoInclude = if cfgAutoInclude != null then cfgAutoInclude else hjemAutoInclude;

      entries = {
        main_bg = if transparent then "" else c.background;
        main_fg = c.foreground;
        title = c.fg0;
        hi_fg = c.accent;
        selected_bg = c.selection;
        selected_fg = c.fg0;
        inactive_fg = c.muted;
        graph_text = c.secondary;
        meter_bg = c.surface;
        proc_misc = c.cyan;
        cpu_box = c.border;
        mem_box = c.border;
        net_box = c.border;
        proc_box = c.border;
        div_line = c.border;
        temp_start = c.green;
        temp_mid = c.yellow;
        temp_end = c.red;
        cpu_start = c.cyan;
        cpu_mid = c.blue;
        cpu_end = c.magenta;
        free_start = c.green;
        free_mid = b.green;
        free_end = c.cyan;
        cached_start = c.blue;
        cached_mid = b.blue;
        cached_end = c.cyan;
        available_start = c.yellow;
        available_mid = b.yellow;
        available_end = c.green;
        used_start = c.magenta;
        used_mid = c.red;
        used_end = b.red;
        download_start = c.cyan;
        download_mid = c.blue;
        download_end = c.magenta;
        upload_start = c.green;
        upload_mid = c.yellow;
        upload_end = c.red;
        process_start = c.cyan;
        process_mid = c.blue;
        process_end = c.magenta;
      };

      themeText =
        lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: ''theme[${k}]="${v}"'') entries) + "\n";

      themeFile = pkgs.writeText "themix-btop.theme" themeText;

      wrapperModule = {
        "btop.conf".content = lib.mkBefore ''color_theme = "${themeFile}"'';
      };
    in
    {
      output = {
        inherit
          entries
          themeText
          themeFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "btop/themes/themix.theme".source = themeFile;
          }
          (lib.mkIf autoInclude {
            "btop/btop.conf".text = lib.mkBefore ''color_theme = "themix"'';
          })
        ];
      };
    };
}
