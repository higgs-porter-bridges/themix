{
  modes = [
    "wrapper"
    "hjem"
    "none"
  ];
  defaultMode = "wrapper";

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      ...
    }:
    let
      cursor = theme.cursor or { };
      hasCursor = (cursor.name or null) != null || (cursor.size or null) != null;

      cursorSettings =
        lib.optionalAttrs ((cursor.name or null) != null) {
          xcursor-theme = cursor.name;
        }
        // lib.optionalAttrs ((cursor.size or null) != null) {
          xcursor-size = cursor.size;
        };

      kdlText = lib.optionalString hasCursor ''
        cursor {
        ${lib.optionalString ((cursor.name or null) != null) ''xcursor-theme "${cursor.name}"''}
        ${lib.optionalString ((cursor.size or null) != null) "xcursor-size ${toString cursor.size}"}
        }
      '';

      kdlFile = pkgs.writeText "themix-niri.kdl" kdlText;

      wrapperModule = lib.optionalAttrs hasCursor {
        settings.cursor = lib.mapAttrs (_: lib.mkDefault) cursorSettings;
      };
    in
    {
      output = {
        cursor = cursorSettings;
        inherit kdlText kdlFile wrapperModule;
      };

      wrapperModule = if cfg.mode == "wrapper" && hasCursor then wrapperModule else null;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem" && hasCursor) {
        xdg.config.files."niri/themix.kdl".source = kdlFile;
      };
    };
}
