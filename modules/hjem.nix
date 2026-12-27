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
  resolvedTheme = core.resolveFromConfig pkgs cfg;

  evaluatedTargets = lib.mapAttrs (
    name: target:
    target.generate {
      inherit lib pkgs;
      theme = resolvedTheme;
      cfg = cfg.targets.${name};
      autoInclude = core.resolveAutoInclude cfg.targets.${name} cfg.hjem.autoInclude;
      hjemAutoInclude = cfg.hjem.autoInclude;
      hasOption = _: false;
    }
  ) targets;
in
{
  _class = "hjem";

  options.themix = core.mkCoreOptions {
    inherit targets;
  };

  config = lib.mkMerge (
    [
      (lib.optionalAttrs (osDefaults != { }) {
        themix = core.mkOsInheritance osDefaults (builtins.attrNames targets);
      })
      {
        themix = {
          resolved = resolvedTheme;
          targets = lib.mapAttrs (_: g: { inherit (g) output; }) evaluatedTargets;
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
      name: g:
      lib.mkIf (cfg.enable && cfg.targets.${name}.enable && (g.wrapperModule or null) != null) {
        themix.wrapperModules.${name} = g.wrapperModule;
      }
    ) evaluatedTargets
    ++ lib.mapAttrsToList (
      name: _: lib.mkIf (cfg.enable && cfg.targets.${name}.enable) (evaluatedTargets.${name}.hjem or { })
    ) targets
  );
}
