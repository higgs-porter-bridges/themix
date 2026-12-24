{
  config,
  lib,
  options,
  pkgs,
  ...
}:

let
  core = import ./core.nix { inherit lib; };
  targets = import ../targets;

  cfg = config.themix;
  resolvedTheme = core.resolveFromConfig cfg;

  evaluatedTargets = lib.mapAttrs (
    name: target:
    target.generate {
      inherit lib pkgs;
      theme = resolvedTheme;
      cfg = cfg.targets.${name};
      hasOption = path: lib.hasAttrByPath path options;
    }
  ) targets;

  activeWrapperModules = lib.mapAttrs (_: g: g.wrapperModule) (
    lib.filterAttrs (
      name: g: cfg.enable && cfg.targets.${name}.enable && (g.wrapperModule or null) != null
    ) evaluatedTargets
  );
in
{
  _class = "nixos";

  options.themix =
    (core.mkCoreOptions {
      inherit targets;
    })
    // {
      hjem.autoImport = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Automatically register themix's Hjem module in `hjem.extraModules`
          when Hjem is imported in this NixOS configuration.
        '';
      };

      wrapperModules = lib.mkOption {
        type = lib.types.attrsOf lib.types.deferredModule;
        readOnly = true;
        description = ''
          Enabled targets' `lassulus/wrappers`-compatible deferred modules,
          ready to merge (e.g. `local.wrappers = config.themix.wrapperModules;`)
          or import individually.
        '';
      };
    };

  config = lib.mkMerge (
    [
      {
        themix = {
          resolved = resolvedTheme;
          wrapperModules = activeWrapperModules;
          targets = lib.mapAttrs (_: g: { output = g.output; }) evaluatedTargets;
        };
      }
    ]
    ++ lib.optional (options ? hjem) {
      hjem.extraModules = lib.mkIf cfg.hjem.autoImport [ ./hjem.nix ];
    }
    ++ lib.mapAttrsToList (
      name: _: lib.mkIf (cfg.enable && cfg.targets.${name}.enable) (evaluatedTargets.${name}.nixos or { })
    ) targets
  );
}
