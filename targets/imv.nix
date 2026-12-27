{
  modes = [
    "wrapper"
    "hjem"
    "none"
  ];
  defaultMode = "wrapper";
  isApp = true;
  supportsAutoInclude = true;
  autoIncludeDescription = ''
    Override `themix.hjem.autoInclude` for imv. When true, writes
    `xdg.config.files."imv/config".source` with `lib.mkDefault`.
    When false, only writes the sidecar `imv/themix` file.
  '';

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      autoInclude ? false,
      ...
    }:
    let
      iniFmt = pkgs.formats.ini { };
      r = theme.raw;
      sans = theme.fonts.sansSerif or { };

      options = {
        inherit (r) background;
        overlay_background_color = r.surface;
        overlay_text_color = r.foreground;
      }
      // lib.optionalAttrs ((sans.name or null) != null) {
        overlay_font = "${sans.name}:${toString (sans.size or 10)}";
      };

      configFile = iniFmt.generate "themix-imv-config" { inherit options; };

      wrapperModule = {
        env.imv_config = lib.mkDefault "${configFile}";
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
