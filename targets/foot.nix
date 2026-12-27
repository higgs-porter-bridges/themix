{
  modes = [
    "nixos"
    "wrapper"
    "hjem"
    "none"
  ];
  defaultMode = "nixos";
  autoEnableIf = [
    "programs"
    "foot"
    "enable"
  ];
  supportsAutoInclude = true;
  autoIncludeDescription = ''
    Override `themix.hjem.autoInclude` for Foot. When true, prepends
    `include=<themix.ini>` to `xdg.config.files."foot/foot.ini".text`.
  '';

  options =
    { lib, ... }:
    {
      applyFonts = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Apply `themix.fonts.monospace` to Foot when configured.";
      };

      applyOpacity = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Apply `themix.opacity.terminal` to Foot when configured.";
      };
    };

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      autoInclude ? false,
      hasOption ? _: false,
      ...
    }:
    let
      iniFmt = pkgs.formats.ini { };
      r = theme.raw;
      mono = theme.fonts.monospace or { };
      termOpacity = theme.opacity.terminal or null;
      applyFonts = cfg.applyFonts or true;
      applyOpacity = cfg.applyOpacity or true;

      regularColors = builtins.listToAttrs (
        lib.imap0 (i: hex: lib.nameValuePair "regular${toString i}" hex) theme.ansiRaw
      );
      brightColors = builtins.listToAttrs (
        lib.imap0 (i: hex: lib.nameValuePair "bright${toString i}" hex) theme.ansiBrightRaw
      );

      colors = {
        inherit (r) background;
        inherit (r) foreground;
        selection-background = r.selection;
        selection-foreground = r.fg0;
      }
      // regularColors
      // brightColors
      // lib.optionalAttrs (applyOpacity && termOpacity != null) {
        alpha = termOpacity;
      };

      settings = {
        inherit colors;
      }
      // lib.optionalAttrs (applyFonts && (mono.name or null) != null) {
        main.font =
          if (mono.size or null) != null then "${mono.name}:size=${toString mono.size}" else mono.name;
      };

      configFile = iniFmt.generate "themix-foot.ini" settings;

      wrapperModule = {
        settings = lib.mapAttrsRecursive (_: lib.mkDefault) settings;
      };
    in
    {
      output = {
        inherit
          colors
          settings
          configFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos =
        lib.optionalAttrs
          (hasOption [
            "programs"
            "foot"
          ])
          (
            lib.mkIf (cfg.mode == "nixos") {
              programs.foot.settings = lib.mapAttrsRecursive (_: lib.mkDefault) settings;
            }
          );

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "foot/themix.ini".source = configFile;
          }
          (lib.mkIf autoInclude {
            "foot/foot.ini".text = lib.mkBefore "include=${configFile}";
          })
        ];
      };
    };
}
