{ lib }:

let
  paletteLib = import ./palette.nix { inherit lib; };
  targets = import ../targets;

  # Pure generator entrypoint: resolve a theme and expose lazy target generators
  # without requiring NixOS or Hjem module evaluation.
  mkTheme =
    {
      pkgs,
      name ? null,
      scheme ? null,
      polarity ? null,
      base16 ? { },
      colors ? { },
      bright ? { },
      fonts ? { },
      cursor ? { },
      opacity ? { },
      defaultAppMode ? "hjem",
      autoInclude ? false,
      targetConfig ? { },
    }:
    let
      theme = paletteLib.resolveTheme {
        inherit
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

      mkTarget =
        targetName: target:
        let
          userCfg = targetConfig.${targetName} or { };
          isApp = target.isApp or false;
          resolvedDefaultMode =
            if isApp && builtins.elem defaultAppMode target.modes then defaultAppMode else target.defaultMode;
          defaultCfg = {
            enable = true;
            mode = resolvedDefaultMode;
          };
          cfg = lib.recursiveUpdate defaultCfg userCfg;
        in
        target.generate {
          inherit
            lib
            pkgs
            theme
            cfg
            ;
          hjemAutoInclude = autoInclude;
          hasOption = _: false;
        };
    in
    theme
    // {
      targets = lib.mapAttrs mkTarget targets;
    };
  # Merge two attrsets of deferred wrapper modules (e.g. `config.themix.wrapperModules`
  # and your own per-app wrapper modules) so user overrides compose cleanly with
  # `lassulus/wrappers`, `nix-wrapper-modules`, or any `lib.evalModules`-based wrapper.
  mergeWrapperModules =
    base: overrides:
    let
      names = lib.unique (builtins.attrNames base ++ builtins.attrNames overrides);
    in
    lib.genAttrs names (name: {
      imports =
        lib.optional (base ? ${name}) base.${name} ++ lib.optional (overrides ? ${name}) overrides.${name};
    });
in
paletteLib
// {
  inherit
    mergeWrapperModules
    mkTheme
    targets
    ;
}
