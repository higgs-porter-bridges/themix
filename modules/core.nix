{ lib }:

let
  paletteLib = import ../lib/palette.nix { inherit lib; };

  hexColorType = lib.types.strMatching "#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})";

  isBase16Key = k: builtins.match "base[01][0-9a-fA-F]" k != null;

  base16AttrsType = lib.types.addCheck (lib.types.attrsOf hexColorType) (
    attrs: lib.all isBase16Key (builtins.attrNames attrs)
  );

  brightAttrsType = lib.types.addCheck (lib.types.attrsOf hexColorType) (
    attrs: lib.all (k: builtins.elem k paletteLib.ansiNames) (builtins.attrNames attrs)
  );

  mkFontOption = description: {
    package = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = null;
      description = "${description} package.";
    };

    name = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "${description} font family name.";
    };

    size = lib.mkOption {
      type = lib.types.nullOr (lib.types.either lib.types.ints.positive lib.types.float);
      default = null;
      description = "${description} point size.";
    };
  };

  # Resolve per-target `hjem.autoInclude` override against global `themix.hjem.autoInclude`.
  resolveAutoInclude =
    targetCfg: globalAutoInclude:
    let
      override = (targetCfg.hjem or { }).autoInclude or null;
    in
    if override != null then override else globalAutoInclude;

  # Build `options.themix.targets.<name>` for a single built-in or user target.
  mkTargetOption =
    targetName: target:
    let
      modes = target.modes or [ "none" ];
      defaultMode = target.defaultMode or (builtins.head modes);
      supportsAutoInclude = target.supportsAutoInclude or false;

      autoIncludeOption = lib.optionalAttrs supportsAutoInclude {
        hjem.autoInclude = lib.mkOption {
          type = lib.types.nullOr lib.types.bool;
          default = null;
          description =
            target.autoIncludeDescription or "Override `themix.hjem.autoInclude` for ${targetName}.";
        };
      };

      extraOptions =
        if target ? options then
          target.options {
            inherit lib;
          }
        else
          { };
    in
    lib.recursiveUpdate (
      {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Enable the ${targetName} theme target.";
        };

        mode = lib.mkOption {
          type = lib.types.enum modes;
          default = defaultMode;
          description = "Delivery mode for the ${targetName} target.";
        };

        output = lib.mkOption {
          type = lib.types.lazyAttrsOf lib.types.raw;
          readOnly = true;
          description = "Pure generated outputs for the ${targetName} target.";
        };
      }
      // autoIncludeOption
    ) extraOptions;

  # Shared `options.themix` core schema (no manual `defaults` threading;
  # Hjem inherits `osConfig.themix` via module priorities in `modules/hjem.nix`).
  mkCoreOptions =
    {
      targets,
    }:
    {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable themix theming.";
      };

      autoEnable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Automatically enable safe targets when `themix.enable` is true
          (system/toolkit targets, enabled NixOS services, and general apps).
          Individual targets can still be disabled via `themix.targets.<name>.enable = false`.
        '';
      };

      scheme = lib.mkOption {
        type = lib.types.nullOr (lib.types.enum (builtins.attrNames paletteLib.schemes));
        default = null;
        description = ''
          Built-in color scheme preset. When `scheme`, `base16`, `base16File`, and `colors`
          are all unset, themix defaults to `carbonfox` (dark) or `catppuccin-latte` (light).
        '';
      };

      name = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Active theme identifier (defaults to `scheme`, YAML name, or `\"themix\"`).";
      };

      polarity = lib.mkOption {
        type = lib.types.nullOr (
          lib.types.enum [
            "dark"
            "light"
          ]
        );
        default = null;
        description = "Theme polarity (`dark` or `light`). Defaults to the active scheme/YAML polarity, or `dark`.";
      };

      base16 = lib.mkOption {
        type = base16AttrsType;
        default = { };
        description = "Optional Base16 (`base00`..`base0F`) or Base24 (`base10`..`base17`) hex palette.";
      };

      base16File = lib.mkOption {
        type = lib.types.nullOr (lib.types.either lib.types.path lib.types.str);
        default = null;
        description = ''
          Optional path to a Base16/Base24 YAML scheme file (e.g. from `pkgs.base16-schemes`
          or tinted-theming). Layered above `scheme` and below `base16` and `colors`.
        '';
      };

      colors = lib.mkOption {
        type = lib.types.attrsOf hexColorType;
        default = { };
        description = "Semantic, ANSI, or custom hex color palette overrides (leading '#' optional).";
      };

      bright = lib.mkOption {
        type = brightAttrsType;
        default = { };
        description = "Bright ANSI hex color overrides (derived automatically when omitted).";
      };

      defaultAppMode = lib.mkOption {
        type = lib.types.enum [
          "wrapper"
          "hjem"
          "none"
        ];
        default = "wrapper";
        description = ''
          Default delivery mode for application targets that do not have a native
          NixOS `programs.*` module. Defaults to `"wrapper"` to avoid writing files
          into the home directory; set to `"hjem"` as a fallback if you prefer
          declarative user dotfiles in `~/.config`.
        '';
      };

      hjem = {
        autoInclude = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = ''
            Global default for whether Hjem targets write/prepend include lines into
            main user config files (e.g. `ghostty/config`, `gtk-3.0/gtk.css`, `mpv/mpv.conf`).
            Defaults to `false` so only sidecar theme files are written and existing
            `.source`/`.generator`/unmanaged dotfiles never clash.
          '';
        };
      };

      fonts = {
        monospace = mkFontOption "Monospace font";
        sansSerif = mkFontOption "Sans-serif UI font";
        serif = mkFontOption "Serif font";
        emoji = mkFontOption "Emoji font";
      };

      cursor = {
        package = lib.mkOption {
          type = lib.types.nullOr lib.types.package;
          default = null;
          description = "Cursor theme package.";
        };

        name = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Cursor theme name.";
        };

        size = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          description = "Cursor size in pixels.";
        };
      };

      opacity = {
        terminal = lib.mkOption {
          type = lib.types.nullOr (lib.types.numbers.between 0.0 1.0);
          default = null;
          description = "Background opacity for terminal targets (0.0 to 1.0).";
        };
      };

      resolved = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.raw;
        readOnly = true;
        description = "Normalized theme palette, tokens, and color helpers.";
      };

      wrapperModules = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.unspecified;
        default = { };
        description = ''
          Enabled targets' `lassulus/wrappers`-compatible Nix modules,
          ready to import individually or merge into wrapper configurations.
          Populated for all enabled wrapper-capable targets regardless of `mode`.
        '';
      };

      targets = lib.mapAttrs mkTargetOption targets;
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

  # Wrap inherited NixOS values at priority 1200:
  # beats `mkOptionDefault` (1500), yields to `mkDefault` (1000) and user overrides (100).
  mkInherit = lib.mapAttrsRecursiveCond (as: !(lib.isDerivation as) && !(as ? _type)) (
    _: lib.mkOverride 1200
  );

  # Inherit `osConfig.themix` into Hjem using NixOS module priorities.
  mkOsInheritance =
    osDefaults: targetNames:
    let
      inheritedScalars = lib.filterAttrs (
        k: _:
        builtins.elem k [
          "enable"
          "autoEnable"
          "scheme"
          "name"
          "polarity"
          "base16"
          "base16File"
          "colors"
          "bright"
          "defaultAppMode"
          "fonts"
          "cursor"
          "opacity"
        ]
      ) osDefaults;

      inheritedHjem = lib.optionalAttrs (osDefaults ? hjem && osDefaults.hjem ? autoInclude) {
        hjem.autoInclude = osDefaults.hjem.autoInclude;
      };

      osTargets = osDefaults.targets or { };
      inheritedTargets = lib.optionalAttrs (osTargets != { }) {
        targets = lib.genAttrs (lib.filter (n: osTargets ? ${n}) targetNames) (
          n: builtins.removeAttrs osTargets.${n} [ "output" ]
        );
      };
    in
    mkInherit (inheritedScalars // inheritedHjem // inheritedTargets);

  # Compute `enable` and `mode` defaults for a single target under `autoEnable` and `defaultAppMode`.
  mkSingleTargetDefaults =
    {
      cfg,
      name,
      target,
      isRoot ? true,
      osDefaults ? { },
      serviceEnabled ? _: false,
    }:
    let
      modes = target.modes or [ "none" ];
      osHasTarget = (osDefaults.targets or { }) ? ${name};

      # When NixOS already ran autoEnable, preserve its per-target opt-outs unless
      # Hjem newly configured cursor/fonts that NixOS did not have.
      newlyConfiguredInHjem =
        !isRoot
        && (
          ((target.requiresCursor or false) && hasCursorConfigured cfg && !(hasCursorConfigured osDefaults))
          || ((target.requiresFonts or false) && hasFontsConfigured cfg && !(hasFontsConfigured osDefaults))
        );

      shouldApplyAutoEnable =
        cfg.autoEnable
        && (isRoot || !(osDefaults.autoEnable or false) || !osHasTarget || newlyConfiguredInHjem);

      shouldApplyAppMode =
        isRoot || !osHasTarget || (cfg.defaultAppMode != (osDefaults.defaultAppMode or "wrapper"));

      targetEligibleForAutoEnable =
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
    {
      enable = lib.mkIf (shouldApplyAutoEnable && targetEligibleForAutoEnable) (lib.mkDefault true);
    }
    // lib.optionalAttrs ((target.isApp or false) && builtins.elem cfg.defaultAppMode modes) {
      mode = lib.mkIf shouldApplyAppMode (lib.mkDefault cfg.defaultAppMode);
    };

  mkTargetDefaults =
    {
      cfg,
      targets,
      isRoot ? true,
      osDefaults ? { },
      serviceEnabled ? _: false,
    }:
    lib.mapAttrs (
      name: target:
      mkSingleTargetDefaults {
        inherit
          cfg
          name
          target
          isRoot
          osDefaults
          serviceEnabled
          ;
      }
    ) targets;

  resolveFromConfig =
    pkgs: cfg:
    paletteLib.resolveTheme {
      inherit pkgs;
      inherit (cfg)
        name
        scheme
        polarity
        base16
        base16File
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
    hexColorType
    mkCoreOptions
    mkInherit
    mkOsInheritance
    mkSingleTargetDefaults
    mkTargetDefaults
    mkTargetOption
    resolveAutoInclude
    resolveFromConfig
    ;
}
