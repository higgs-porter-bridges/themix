{
  modes = [
    "nixos"
    "none"
  ];
  defaultMode = "nixos";
  autoEnableIf = [
    "boot"
    "loader"
    "limine"
    "enable"
  ];

  generate =
    {
      lib,
      theme,
      cfg,
      ...
    }:
    let
      r = theme.raw;

      style = {
        backdrop = r.background;
        interface = {
          brandingColor = r.accent;
          helpColor = r.accent;
          helpColorBright = r.accent;
        };
        graphicalTerminal = {
          palette = lib.concatStringsSep ";" theme.ansiRaw;
          brightPalette = lib.concatStringsSep ";" theme.ansiBrightRaw;
          background = r.background;
          foreground = r.foreground;
          brightBackground = r.background;
          brightForeground = r.fg0;
        };
      };
    in
    {
      output = {
        inherit style;
      };

      nixos = lib.mkIf (cfg.mode == "nixos") {
        boot.loader.limine.style = {
          backdrop = lib.mkDefault style.backdrop;
          interface = lib.mapAttrs (_: lib.mkDefault) style.interface;
          graphicalTerminal = lib.mapAttrs (_: lib.mkDefault) style.graphicalTerminal;
        };
      };

      hjem = { };
    };
}
