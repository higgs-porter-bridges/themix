{ lib }:

let
  paletteLib = import ./palette.nix { inherit lib; };
  core = import ../modules/core.nix { inherit lib; };
  builtinTargets = import ../targets;

  # Pure generator entrypoint: resolve a theme and expose lazy target generators
  # without requiring NixOS or Hjem module evaluation.
  mkTheme =
    {
      pkgs,
      name ? null,
      scheme ? null,
      polarity ? null,
      base16 ? { },
      base16File ? null,
      colors ? { },
      bright ? { },
      fonts ? { },
      cursor ? { },
      opacity ? { },
      defaultAppMode ? "wrapper",
      autoInclude ? false,
      targetConfig ? { },
      extraTargets ? { },
    }:
    let
      allTargets = builtinTargets // extraTargets;

      theme = paletteLib.resolveTheme {
        inherit
          pkgs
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

      mkTarget =
        targetName: target:
        let
          userCfg = targetConfig.${targetName} or { };
          isApp = target.isApp or false;
          modes = target.modes or [ "none" ];
          defaultMode = target.defaultMode or (builtins.head modes);
          resolvedDefaultMode =
            if isApp && builtins.elem defaultAppMode modes then defaultAppMode else defaultMode;
          defaultCfg = {
            enable = true;
            mode = resolvedDefaultMode;
          };
          cfg = lib.recursiveUpdate defaultCfg userCfg;
          resolvedAutoInclude = core.resolveAutoInclude cfg autoInclude;
        in
        target.generate {
          inherit
            lib
            pkgs
            theme
            cfg
            ;
          autoInclude = resolvedAutoInclude;
          hjemAutoInclude = autoInclude;
          hasOption = _: false;
        };
    in
    theme
    // {
      targets = lib.mapAttrs mkTarget allTargets;
    };

  # Render a template file from disk into a store derivation using `theme` tokens.
  renderTemplateFile =
    pkgs: name: theme: path:
    pkgs.writeText name (paletteLib.renderTemplate theme (builtins.readFile path));

  # Merge two attrsets of deferred wrapper modules (e.g. `config.themix.wrapperModules`
  # and your own per-app wrapper modules) so user overrides compose cleanly with
  # `lassulus/wrappers` or any `lib.evalModules`-based wrapper.
  mergeWrapperModules =
    base: overrides:
    let
      names = lib.unique (builtins.attrNames base ++ builtins.attrNames overrides);
    in
    lib.genAttrs names (name: {
      imports =
        lib.optional (base ? ${name}) base.${name} ++ lib.optional (overrides ? ${name}) overrides.${name};
    });

  # Build a standalone Hjem module registering a custom target under `themix.targets.<name>`.
  mkHjemTargetModule =
    name: target:
    {
      config,
      lib,
      pkgs,
      osConfig ? { },
      ...
    }:
    let
      osDefaults = osConfig.themix or { };
      osTarget = (osDefaults.targets or { }).${name} or null;
      cfg = config.themix;
      tcfg = cfg.targets.${name};
      evaluated = target.generate {
        inherit lib pkgs;
        theme = cfg.resolved;
        cfg = tcfg;
        autoInclude = core.resolveAutoInclude tcfg cfg.hjem.autoInclude;
        hjemAutoInclude = cfg.hjem.autoInclude;
        hasOption = _: false;
      };
      hasWrapper = (evaluated.wrapperModule or null) != null;
    in
    {
      _class = "hjem";

      options.themix.targets.${name} = core.mkTargetOption name target;

      config = lib.mkMerge [
        {
          themix.targets.${name} = lib.mkMerge [
            (lib.optionalAttrs (osTarget != null) (core.mkInherit (builtins.removeAttrs osTarget [ "output" ])))
            (core.mkSingleTargetDefaults {
              inherit
                cfg
                name
                target
                osDefaults
                ;
              isRoot = false;
            })
            {
              inherit (evaluated) output;
            }
          ];
        }
        (lib.mkIf (cfg.enable && tcfg.enable && hasWrapper) {
          themix.wrapperModules.${name} = evaluated.wrapperModule;
        })
        (lib.mkIf (cfg.enable && tcfg.enable) (evaluated.hjem or { }))
      ];
    };

  # Build a NixOS module registering a custom target under `themix.targets.<name>`.
  # Automatically wires NixOS options, `themix.wrapperModules.<name>`, and Hjem routing
  # (via `hjem.extraModules` when Hjem is present) with zero infinite recursion.
  mkNixosTargetModule =
    name: target:
    let
      hjemMod = mkHjemTargetModule name target;
    in
    {
      config,
      lib,
      options,
      pkgs,
      ...
    }:
    let
      cfg = config.themix;
      tcfg = cfg.targets.${name};
      hasOption = path: lib.hasAttrByPath path options;
      serviceEnabled = path: hasOption path && (lib.attrByPath path false config);

      evaluated = target.generate {
        inherit lib pkgs hasOption;
        theme = cfg.resolved;
        cfg = tcfg;
        autoInclude = core.resolveAutoInclude tcfg cfg.hjem.autoInclude;
        hjemAutoInclude = cfg.hjem.autoInclude;
      };
      hasWrapper = (evaluated.wrapperModule or null) != null;
    in
    {
      _class = "nixos";

      options.themix.targets.${name} = core.mkTargetOption name target;

      config = lib.mkMerge (
        [
          {
            themix.targets.${name} = lib.mkMerge [
              (core.mkSingleTargetDefaults {
                inherit
                  cfg
                  name
                  target
                  serviceEnabled
                  ;
                isRoot = true;
              })
              {
                inherit (evaluated) output;
              }
            ];
          }
          (lib.mkIf (cfg.enable && tcfg.enable && hasWrapper) {
            themix.wrapperModules.${name} = evaluated.wrapperModule;
          })
          (lib.mkIf (cfg.enable && tcfg.enable) (evaluated.nixos or { }))
        ]
        ++ lib.optional (options ? hjem) {
          hjem.extraModules = lib.mkIf cfg.hjem.autoImport [ hjemMod ];
        }
      );
    };

  mkTargetModule = mkNixosTargetModule;
in
paletteLib
// {
  inherit
    mergeWrapperModules
    mkHjemTargetModule
    mkNixosTargetModule
    mkTargetModule
    mkTheme
    renderTemplateFile
    ;
  targets = builtinTargets;
}
