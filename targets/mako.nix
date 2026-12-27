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
    Override `themix.hjem.autoInclude` for Mako. When true, writes
    `xdg.config.files."mako/config".source` with `lib.mkDefault`.
    When false, only writes the sidecar `mako/themix` file.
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
      c = theme.colors;
      sans = theme.fonts.sansSerif or { };

      settings = {
        background-color = c.background;
        text-color = c.foreground;
        border-color = c.border;
        progress-color = "over ${c.selection}";
      }
      // lib.optionalAttrs ((sans.name or null) != null) {
        font = if (sans.size or null) != null then "${sans.name} ${toString sans.size}" else sans.name;
      };

      configText = lib.generators.toKeyValue { } settings + ''

        [urgency=high]
        border-color=${c.red}
      '';

      configFile = pkgs.writeText "themix-mako" configText;

      wrapperModule = {
        settings = lib.mapAttrs (_: lib.mkDefault) settings;
      };
    in
    {
      output = {
        inherit
          settings
          configText
          configFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "mako/themix".source = configFile;
          }
          (lib.mkIf autoInclude {
            "mako/config".source = lib.mkDefault configFile;
          })
        ];
      };
    };
}
