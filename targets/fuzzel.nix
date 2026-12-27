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
    Override `themix.hjem.autoInclude` for Fuzzel. When true, prepends
    `include=<themix.ini>` to `xdg.config.files."fuzzel/fuzzel.ini".text`.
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
      onR = theme.onRaw;
      sans = theme.fonts.sansSerif or { };

      opaque = hex: "${hex}ff";

      settings = {
        colors = {
          background = opaque r.background;
          text = opaque r.foreground;
          prompt = opaque r.accent;
          placeholder = opaque r.muted;
          input = opaque r.foreground;
          match = opaque r.accent;
          selection = opaque r.selection;
          selection-text = opaque onR.selection;
          selection-match = opaque r.accent;
          counter = opaque r.muted;
          border = opaque r.border;
        };
      }
      // lib.optionalAttrs ((sans.name or null) != null) {
        main.font =
          if (sans.size or null) != null then "${sans.name}:size=${toString sans.size}" else sans.name;
      };

      configFile = iniFmt.generate "themix-fuzzel.ini" settings;

      wrapperModule = {
        settings = lib.mapAttrsRecursive (_: lib.mkDefault) settings;
      };
    in
    {
      output = {
        inherit
          settings
          configFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "fuzzel/themix.ini".source = configFile;
          }
          (lib.mkIf autoInclude {
            "fuzzel/fuzzel.ini".text = lib.mkBefore "include=${configFile}";
          })
        ];
      };
    };
}
