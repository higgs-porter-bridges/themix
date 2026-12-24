{
  modes = [
    "nixos"
    "none"
  ];
  defaultMode = "nixos";
  autoEnableIf = [
    "programs"
    "spicetify"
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
      r = theme.raw;

      customColorScheme = {
        text = r.foreground;
        subtext = r.secondary;
        main = r.background;
        sidebar = r.bg0;
        player = r.background;
        card = r.surface;
        shadow = r.bg0;
        selected-row = r.secondary;
        button = r.accent;
        button-active = r.cyan;
        button-disabled = r.muted;
        tab-active = r.selection;
        notification = r.surface;
        notification-error = r.red;
        misc = r.border;
      };
    in
    {
      output = {
        inherit customColorScheme;
      };

      nixos =
        lib.optionalAttrs
          (hasOption [
            "programs"
            "spicetify"
          ])
          (
            lib.mkIf (cfg.mode == "nixos") {
              programs.spicetify = {
                colorScheme = lib.mkDefault "custom";
                customColorScheme = lib.mapAttrs (_: lib.mkDefault) customColorScheme;
              };
            }
          );

      hjem = { };
    };
}
