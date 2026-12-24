{ lib }:

let
  paletteLib = import ./palette.nix { inherit lib; };
  targets = import ../targets;

  # Pure generator entrypoint: resolve a theme and expose lazy target generators
  # without requiring NixOS or Hjem module evaluation.
  mkTheme =
    {
      pkgs,
      name ? "themix",
      polarity ? "dark",
      colors ? { },
      bright ? { },
      fonts ? { },
      cursor ? { },
      opacity ? { },
      targetConfig ? { },
    }:
    let
      theme = paletteLib.resolveTheme {
        inherit
          name
          polarity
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
          defaultCfg = {
            enable = true;
            mode = target.defaultMode;
            applyFonts = true;
            applyOpacity = true;
            hjem.autoInclude = true;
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
        };
    in
    theme
    // {
      targets = lib.mapAttrs mkTarget targets;
    };
in
paletteLib
// {
  inherit mkTheme targets;
}
