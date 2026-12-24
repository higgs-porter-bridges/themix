{
  modes = [
    "nixos"
    "none"
  ];
  defaultMode = "nixos";

  generate =
    {
      lib,
      theme,
      cfg,
      ...
    }:
    {
      output = {
        colors = theme.ansi16Raw;
      };

      nixos = lib.mkIf (cfg.mode == "nixos") {
        console.colors = lib.mkDefault theme.ansi16Raw;
      };

      hjem = { };
    };
}
