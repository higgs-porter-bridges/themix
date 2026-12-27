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
    Override `themix.hjem.autoInclude` for Ghostty. When true, prepends
    `config-file = ?themix.conf` to `xdg.config.files."ghostty/config".text`.
    Leave false if you manage `ghostty/config` via `.source`/`.generator` or externally
    and add `config-file = ?themix.conf` (or `theme = themix`) yourself.
  '';

  options =
    { lib, ... }:
    {
      applyFonts = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Apply `themix.fonts.monospace` to Ghostty when configured.";
      };

      applyOpacity = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Apply `themix.opacity.terminal` to Ghostty when configured.";
      };
    };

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
      kvFmt = pkgs.formats.keyValue {
        listsAsDuplicateKeys = true;
        mkKeyValue = lib.generators.mkKeyValueDefault { } " = ";
      };

      mono = theme.fonts.monospace or { };
      termOpacity = theme.opacity.terminal or null;

      colorSettings = {
        background = theme.colors.background;
        foreground = theme.colors.foreground;
        cursor-color = theme.colors.cursor;
        cursor-text = theme.colors.background;
        selection-background = theme.colors.selection;
        selection-foreground = theme.colors.foreground;
        palette = lib.imap0 (i: color: "${toString i}=${color}") theme.ansi16;
      };

      applyFonts = cfg.applyFonts or true;
      applyOpacity = cfg.applyOpacity or true;

      settings =
        colorSettings
        // lib.optionalAttrs (applyFonts && (mono.name or null) != null) {
          font-family = mono.name;
        }
        // lib.optionalAttrs (applyFonts && (mono.size or null) != null) {
          font-size = mono.size;
        }
        // lib.optionalAttrs (applyOpacity && termOpacity != null) {
          background-opacity = termOpacity;
        };

      themeFile = kvFmt.generate "themix-ghostty-theme" colorSettings;
      configFile = kvFmt.generate "themix-ghostty.conf" settings;

      wrapperModule = {
        settings = lib.mapAttrs (_: lib.mkDefault) settings;
      };
    in
    {
      output = {
        inherit
          colorSettings
          settings
          themeFile
          configFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "ghostty/themes/themix".source = themeFile;
            "ghostty/themix.conf".source = configFile;
          }
          (lib.mkIf autoInclude {
            "ghostty/config".text = lib.mkBefore "config-file = ?themix.conf";
          })
        ];
      };
    };
}
