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
      hjem = {
        autoInclude = lib.mkOption {
          type = lib.types.nullOr lib.types.bool;
          default = defaultHjem.autoInclude or null;
          description = ''
            Override `themix.hjem.autoInclude` for imv. When true, writes
            `xdg.config.files."imv/config".source` with `lib.mkDefault`.
            When false, only writes the sidecar `imv/themix` file.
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
      iniFmt = pkgs.formats.ini { };
      r = theme.raw;
      sans = theme.fonts.sansSerif or { };
      cfgAutoInclude = (cfg.hjem or { }).autoInclude or null;
      autoInclude = if cfgAutoInclude != null then cfgAutoInclude else hjemAutoInclude;

      options = {
        background = r.background;
        overlay_background_color = r.surface;
        overlay_text_color = r.foreground;
      }
      // lib.optionalAttrs ((sans.name or null) != null) {
        overlay_font = "${sans.name}:${toString (sans.size or 10)}";
      };

      configFile = iniFmt.generate "themix-imv-config" { inherit options; };

      wrapperModule = {
        env.imv_config = lib.mkDefault (toString configFile);
      };
    in
    {
      output = {
        inherit
          options
          configFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "imv/themix".source = configFile;
          }
          (lib.mkIf autoInclude {
            "imv/config".source = lib.mkDefault configFile;
          })
        ];
      };
    };
}
