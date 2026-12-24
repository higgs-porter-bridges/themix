{
  config,
  lib,
  pkgs,
  osConfig ? { },
  ...
}:

let
  core = import ./core.nix { inherit lib; };
  targets = import ../targets;

  osDefaults = osConfig.themix or { };
  cfg = config.themix;
  resolvedTheme = core.resolveFromConfig cfg;

  evaluatedTargets = lib.mapAttrs (
    name: target:
    target.generate {
      inherit lib pkgs;
      theme = resolvedTheme;
      cfg = cfg.targets.${name};
      hjemAutoInclude = cfg.hjem.autoInclude;
      hasOption = _: false;
    }
  ) targets;

  activeWrapperModules = lib.mapAttrs (_: g: g.wrapperModule) (
    lib.filterAttrs (
      name: g: cfg.enable && cfg.targets.${name}.enable && (g.wrapperModule or null) != null
    ) evaluatedTargets
  );
in
{
  _class = "hjem";

  options.themix = core.mkCoreOptions {
    defaults = osDefaults;
    inherit targets;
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
      {
        themix.targets = core.mkTargetDefaults {
          inherit cfg targets osDefaults;
          isRoot = false;
        };
      }
    ]
    ++ lib.mapAttrsToList (
      name: _: lib.mkIf (cfg.enable && cfg.targets.${name}.enable) (evaluatedTargets.${name}.hjem or { })
    ) targets
  );
}
