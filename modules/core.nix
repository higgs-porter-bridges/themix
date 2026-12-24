{ lib }:

let
  paletteLib = import ../lib/palette.nix { inherit lib; };

  mkFontOption =
    {
      description,
      defaults ? { },
    }:
    {
      package = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = defaults.package or null;
        description = "${description} package.";
      };

      name = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = defaults.name or null;
        description = "${description} font family name.";
      };

      size = lib.mkOption {
        type = lib.types.nullOr (lib.types.either lib.types.int lib.types.float);
        default = defaults.size or null;
        description = "${description} point size.";
      };
    };

  # Shared `options.themix` core schema.
  # When evaluated inside Hjem, `defaults` is populated from `osConfig.themix`
  # so per-user configs inherit system settings cleanly and can override any field.
  mkCoreOptions =
    {
      defaults ? { },
      targets,
    }:
    let
      defaultFonts = defaults.fonts or { };
      defaultCursor = defaults.cursor or { };
      defaultOpacity = defaults.opacity or { };
      defaultTargets = defaults.targets or { };
    in
    {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = defaults.enable or false;
        description = "Enable themix theming.";
      };

      name = lib.mkOption {
        type = lib.types.str;
        default = defaults.name or "themix";
        description = "Active theme identifier.";
      };

      polarity = lib.mkOption {
        type = lib.types.enum [
          "dark"
          "light"
        ];
        default = defaults.polarity or "dark";
        description = "Theme polarity (dark or light).";
      };

      colors = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = defaults.colors or { };
        description = "Semantic and base ANSI hex color palette (leading '#' optional).";
      };

      bright = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = defaults.bright or { };
        description = "Bright ANSI hex color overrides (falls back to normal ANSI colors).";
      };

      fonts = {
        monospace = mkFontOption {
          description = "Monospace font";
          defaults = defaultFonts.monospace or { };
        };

        sansSerif = mkFontOption {
          description = "Sans-serif UI font";
          defaults = defaultFonts.sansSerif or { };
        };

        serif = mkFontOption {
          description = "Serif font";
          defaults = defaultFonts.serif or { };
        };

        emoji = mkFontOption {
          description = "Emoji font";
          defaults = defaultFonts.emoji or { };
        };
      };

      cursor = {
        package = lib.mkOption {
          type = lib.types.nullOr lib.types.package;
          default = defaultCursor.package or null;
          description = "Cursor theme package.";
        };

        name = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = defaultCursor.name or null;
          description = "Cursor theme name.";
        };

        size = lib.mkOption {
          type = lib.types.nullOr lib.types.int;
          default = defaultCursor.size or null;
          description = "Cursor size in pixels.";
        };
      };

      opacity = {
        terminal = lib.mkOption {
          type = lib.types.nullOr lib.types.float;
          default = defaultOpacity.terminal or null;
          description = "Background opacity for terminal targets (0.0 to 1.0).";
        };
      };

      resolved = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        readOnly = true;
        description = "Normalized theme palette, tokens, and color helpers.";
      };

      targets = lib.mapAttrs (
        targetName: target:
        let
          targetDefaults = defaultTargets.${targetName} or { };
          extraOptions =
            if target ? options then
              target.options {
                inherit lib;
                defaults = targetDefaults;
              }
            else
              { };
        in
        {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = targetDefaults.enable or false;
            description = "Enable the ${targetName} theme target.";
          };

          mode = lib.mkOption {
            type = lib.types.enum target.modes;
            default = targetDefaults.mode or target.defaultMode;
            description = "Delivery mode for the ${targetName} target.";
          };

          output = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            readOnly = true;
            description = "Pure generated outputs for the ${targetName} target.";
          };
        }
        // extraOptions
      ) targets;
    };

  resolveFromConfig =
    cfg:
    paletteLib.resolveTheme {
      inherit (cfg)
        name
        polarity
        colors
        bright
        fonts
        cursor
        opacity
        ;
    };
in
{
  inherit mkCoreOptions resolveFromConfig;
}
