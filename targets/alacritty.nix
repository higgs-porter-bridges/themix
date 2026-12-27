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
    Override `themix.hjem.autoInclude` for Alacritty. When true, writes
    `xdg.config.files."alacritty/alacritty.toml"` importing `themix.toml` with `lib.mkDefault`.
  '';

  options =
    { lib, ... }:
    {
      applyFonts = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Apply `themix.fonts.monospace` to Alacritty when configured.";
      };

      applyOpacity = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Apply `themix.opacity.terminal` to Alacritty when configured.";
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
      tomlFmt = pkgs.formats.toml { };
      c = theme.colors;
      b = theme.bright;
      inherit (theme) on;
      mono = theme.fonts.monospace or { };
      termOpacity = theme.opacity.terminal or null;
      applyFonts = cfg.applyFonts or true;
      applyOpacity = cfg.applyOpacity or true;

      settings = {
        colors = {
          primary = {
            inherit (c) background;
            inherit (c) foreground;
          };
          cursor = {
            text = c.background;
            inherit (c) cursor;
          };
          selection = {
            text = on.selection;
            background = c.selection;
          };
          normal = {
            inherit (c)
              black
              red
              green
              yellow
              blue
              magenta
              cyan
              white
              ;
          };
          bright = {
            inherit (b)
              black
              red
              green
              yellow
              blue
              magenta
              cyan
              white
              ;
          };
        };
      }
      // lib.optionalAttrs (applyFonts && ((mono.name or null) != null || (mono.size or null) != null)) {
        font =
          lib.optionalAttrs ((mono.name or null) != null) {
            normal.family = mono.name;
          }
          // lib.optionalAttrs ((mono.size or null) != null) {
            inherit (mono) size;
          };
      }
      // lib.optionalAttrs (applyOpacity && termOpacity != null) {
        window.opacity = termOpacity;
      };

      configFile = tomlFmt.generate "themix-alacritty.toml" settings;
      includeFile = tomlFmt.generate "themix-alacritty-import.toml" {
        general.import = [ "${configFile}" ];
      };

      wrapperModule = {
        settings = lib.mapAttrsRecursive (_: lib.mkDefault) settings;
      };
    in
    {
      output = {
        inherit
          settings
          configFile
          includeFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "alacritty/themix.toml".source = configFile;
          }
          (lib.mkIf autoInclude {
            "alacritty/alacritty.toml".source = lib.mkDefault includeFile;
          })
        ];
      };
    };
}
