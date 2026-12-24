{
  modes = [
    "nixos"
    "none"
  ];
  defaultMode = "nixos";
  autoEnableIf = [
    "services"
    "displayManager"
    "ly"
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
      # Ly 1.5+ uses 32-bit 0xSSRRGGBB values (0x00 normal, 0x01 bold).
      settings = {
        bg = "0x00${r.background}";
        fg = "0x00${r.foreground}";
        border_fg = "0x00${r.border}";
        error_bg = "0x00${r.background}";
        error_fg = "0x01${r.red}";
      };
    in
    {
      output = {
        inherit settings;
      };

      nixos = lib.mkIf (cfg.mode == "nixos") {
        services.displayManager.ly.settings = lib.mapAttrs (_: lib.mkDefault) settings;
      };

      hjem = { };
    };
}
