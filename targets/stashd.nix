{
  modes = [
    "nixos"
    "none"
  ];
  defaultMode = "nixos";
  autoEnableIf = [
    "services"
    "stashd"
    "enable"
  ];

  generate =
    {
      lib,
      theme,
      cfg,
      hasOption ? _: false,
      ...
    }:
    let
      c = theme.colors;

      settings = {
        theme = theme.polarity;
        accent_color = c.accent;
      };

      style = {
        popup.background = c.background;
        colors = {
          background = c.background;
          surface = c.surface;
          surfaceAlt = c.hover;
          well = c.bg0;
          fg = c.foreground;
          muted = c.muted;
          border = c.border;
        };
      };
    in
    {
      output = {
        inherit settings style;
      };

      nixos =
        lib.optionalAttrs
          (hasOption [
            "services"
            "stashd"
          ])
          (
            lib.mkIf (cfg.mode == "nixos") {
              services.stashd = {
                settings = lib.mapAttrs (_: lib.mkDefault) settings;
                style = {
                  popup.background = lib.mkDefault style.popup.background;
                  colors = lib.mapAttrs (_: lib.mkDefault) style.colors;
                };
              };
            }
          );

      hjem = { };
    };
}
