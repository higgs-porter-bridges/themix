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
      hasOption = _: false;
    }
  ) targets;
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
          targets = lib.mapAttrs (_: g: { output = g.output; }) evaluatedTargets;
        };
      }
    ]
    ++ lib.mapAttrsToList (
      name: _: lib.mkIf (cfg.enable && cfg.targets.${name}.enable) (evaluatedTargets.${name}.hjem or { })
    ) targets
  );
}
