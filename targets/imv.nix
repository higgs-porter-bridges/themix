{
  modes = [
    "hjem"
    "none"
  ];
  defaultMode = "hjem";

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      ...
    }:
    let
      iniFmt = pkgs.formats.ini { };
      r = theme.raw;
      sans = theme.fonts.sansSerif or { };

      options = {
        background = r.background;
        overlay_background_color = r.surface;
        overlay_text_color = r.foreground;
      }
      // lib.optionalAttrs ((sans.name or null) != null) {
        overlay_font = "${sans.name}:${toString (sans.size or 10)}";
      };

      configFile = iniFmt.generate "themix-imv-config" { inherit options; };
    in
    {
      output = {
        inherit options configFile;
      };

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files."imv/config" = {
          generator = iniFmt.generate "imv-config";
          value.options = lib.mapAttrs (_: lib.mkDefault) options;
        };
      };
    };
}
