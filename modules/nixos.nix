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
  resolvedTheme = core.resolveFromConfig pkgs cfg;

  hasOption = path: lib.hasAttrByPath path options;
  serviceEnabled = path: hasOption path && (lib.attrByPath path false config);

  evaluatedTargets = lib.mapAttrs (
    name: target:
    target.generate {
      inherit lib pkgs hasOption;
      theme = resolvedTheme;
      cfg = cfg.targets.${name};
      autoInclude = core.resolveAutoInclude cfg.targets.${name} cfg.hjem.autoInclude;
      hjemAutoInclude = cfg.hjem.autoInclude;
    }
  ) targets;

  coreOptions = core.mkCoreOptions {
    inherit targets;
  };
in
{
  _class = "nixos";

  options.themix = coreOptions // {
    hjem = coreOptions.hjem // {
      autoImport = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Automatically register themix's Hjem module in `hjem.extraModules`
          when Hjem is imported in this NixOS configuration.
        '';
      };
    };
  };

  config = lib.mkMerge (
    [
      {
        themix = {
          resolved = resolvedTheme;
          targets = lib.mapAttrs (_: g: { inherit (g) output; }) evaluatedTargets;
        };
      }
      {
        themix.targets = core.mkTargetDefaults {
          inherit cfg targets serviceEnabled;
          isRoot = true;
        };
      }
    ]
    ++ lib.mapAttrsToList (
      name: g:
      lib.mkIf (cfg.enable && cfg.targets.${name}.enable && (g.wrapperModule or null) != null) {
        themix.wrapperModules.${name} = g.wrapperModule;
      }
    ) evaluatedTargets
    ++ lib.optional (options ? hjem) {
      hjem.extraModules = lib.mkIf cfg.hjem.autoImport [ ./hjem.nix ];
    }
    ++ lib.mapAttrsToList (
      name: _: lib.mkIf (cfg.enable && cfg.targets.${name}.enable) (evaluatedTargets.${name}.nixos or { })
    ) targets
  );
}
