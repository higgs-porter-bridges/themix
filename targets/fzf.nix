{
  modes = [
    "nixos"
    "hjem"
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
    let
      c = theme.colors;

      colors = {
        "bg+" = c.selection;
        bg = c.background;
        spinner = c.accent;
        hl = c.red;
        fg = c.foreground;
        header = c.muted;
        info = c.yellow;
        pointer = c.accent;
        marker = c.green;
        "fg+" = c.fg0;
        prompt = c.accent;
        "hl+" = c.red;
        border = c.border;
      };

      colorSpec = lib.concatStringsSep "," (lib.mapAttrsToList (k: v: "${k}:${v}") colors);
      opts = "--color=${colorSpec}";
    in
    {
      output = {
        inherit colors colorSpec opts;
      };

      nixos = lib.mkIf (cfg.mode == "nixos") {
        environment.variables.FZF_DEFAULT_OPTS = lib.mkDefault opts;
      };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        environment.sessionVariables.FZF_DEFAULT_OPTS = lib.mkDefault opts;
      };
    };
}
