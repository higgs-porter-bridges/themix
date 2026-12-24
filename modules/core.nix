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
      defaultHjem = defaults.hjem or { };
      defaultTargets = defaults.targets or { };
    in
    {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = defaults.enable or false;
        description = "Enable themix theming.";
      };

      autoEnable = lib.mkOption {
        type = lib.types.bool;
        default = defaults.autoEnable or false;
        description = ''
          Automatically enable safe targets when `themix.enable` is true
          (system/toolkit targets, enabled NixOS services, and general apps).
          Individual targets can still be disabled via `themix.targets.<name>.enable = false`.
        '';
      };

      scheme = lib.mkOption {
        type = lib.types.nullOr (lib.types.enum (builtins.attrNames paletteLib.schemes));
        default = defaults.scheme or null;
        description = ''
          Built-in color scheme preset. When `scheme`, `base16`, and `colors` are all unset,
          themix defaults to `carbonfox` (dark) or `catppuccin-latte` (light).
        '';
      };

      name = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = defaults.name or null;
        description = "Active theme identifier (defaults to `scheme` or `\"themix\"`).";
      };

      polarity = lib.mkOption {
        type = lib.types.nullOr (
          lib.types.enum [
            "dark"
            "light"
          ]
        );
        default = defaults.polarity or null;
        description = "Theme polarity (`dark` or `light`). Defaults to the active scheme's polarity, or `dark`.";
      };

      base16 = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = defaults.base16 or { };
        description = "Optional Base16 (`base00`..`base0F`) or Base24 (`base10`..`base17`) hex palette.";
      };

      colors = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = defaults.colors or { };
        description = "Semantic and base ANSI hex color palette overrides (leading '#' optional).";
      };

      bright = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = defaults.bright or { };
        description = "Bright ANSI hex color overrides (derived automatically when omitted).";
      };

      defaultAppMode = lib.mkOption {
        type = lib.types.enum [
          "hjem"
          "wrapper"
          "none"
        ];
        default = defaults.defaultAppMode or "hjem";
        description = ''
          Default delivery mode for application targets (`btop`, `ghostty`, `imv`,
          `lazygit`, `mpv`, `niri`, `yazi`, `zathura`). Set to `"wrapper"` if you wrap
          your apps and do not want Hjem writing `~/.config` files.
        '';
      };

      hjem = {
        autoInclude = lib.mkOption {
          type = lib.types.bool;
          default = defaultHjem.autoInclude or false;
          description = ''
            Global default for whether Hjem targets write/prepend include lines into
            main user config files (e.g. `ghostty/config`, `gtk-3.0/gtk.css`, `mpv/mpv.conf`).
            Defaults to `false` so only sidecar theme files are written and existing
            `.source`/`.generator`/unmanaged dotfiles never clash.
          '';
        };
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

      wrapperModules = lib.mkOption {
        type = lib.types.attrsOf lib.types.unspecified;
        readOnly = true;
        description = ''
          Enabled targets' `lassulus/wrappers`-compatible Nix modules,
          ready to import individually or merge into wrapper configurations.
          Populated for all enabled wrapper-capable targets regardless of `mode`.
        '';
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

  hasCursorConfigured =
    cfg:
    (cfg.cursor.name or null) != null
    || (cfg.cursor.package or null) != null
    || (cfg.cursor.size or null) != null;

  hasFontsConfigured =
    cfg:
    lib.any
      (
        role:
        let
          f = cfg.fonts.${role} or { };
        in
        (f.name or null) != null || (f.package or null) != null
      )
      [
        "monospace"
        "sansSerif"
        "serif"
        "emoji"
      ];

  # Compute `themix.targets.<name>.{enable,mode}` defaults from `autoEnable` and `defaultAppMode`.
  mkTargetDefaults =
    {
      cfg,
      targets,
      isRoot ? true,
      osDefaults ? { },
      serviceEnabled ? _: false,
    }:
    let
      shouldApplyAutoEnableFor =
        name:
        cfg.autoEnable
        && (isRoot || !(osDefaults.autoEnable or false) || !(osDefaults.targets.${name} or { } ? enable));
      shouldApplyAppMode =
        isRoot || !(osDefaults ? targets) || (cfg.defaultAppMode != (osDefaults.defaultAppMode or "hjem"));

      targetEligibleForAutoEnable =
        target:
        if !(target.autoEnable or true) then
          false
        else if (target.requiresCursor or false) && !(hasCursorConfigured cfg) then
          false
        else if (target.requiresFonts or false) && !(hasFontsConfigured cfg) then
          false
        else if (target.autoEnableIf or null) != null then
          serviceEnabled target.autoEnableIf
        else
          true;
    in
    lib.mapAttrs (
      name: target:
      {
        enable = lib.mkIf (shouldApplyAutoEnableFor name && targetEligibleForAutoEnable target) (
          lib.mkDefault true
        );
      }
      // lib.optionalAttrs ((target.isApp or false) && builtins.elem cfg.defaultAppMode target.modes) {
        mode = lib.mkIf shouldApplyAppMode (lib.mkDefault cfg.defaultAppMode);
      }
    ) targets;

  resolveFromConfig =
    cfg:
    paletteLib.resolveTheme {
      inherit (cfg)
        name
        scheme
        polarity
        base16
        colors
        bright
        fonts
        cursor
        opacity
        ;
    };
in
{
  inherit
    mkCoreOptions
    mkTargetDefaults
    resolveFromConfig
    ;
}
