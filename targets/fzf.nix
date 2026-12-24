{
  modes = [
    "nixos"
    "hjem"
    "none"
  ];
  defaultMode = "nixos";

  options =
    {
      lib,
      defaults ? { },
    }:
    {
      useOptsFile = lib.mkOption {
        type = lib.types.bool;
        default = defaults.useOptsFile or true;
        description = ''
          Export `FZF_DEFAULT_OPTS_FILE` instead of `FZF_DEFAULT_OPTS` so user
          `FZF_DEFAULT_OPTS` (layout, height, bindings) layer cleanly on top without clashing.
        '';
      };
    };

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      ...
    }:
    let
      c = theme.colors;
      useOptsFile = cfg.useOptsFile or true;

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
      optsFile = pkgs.writeText "themix-fzf-opts" "${opts}\n";

      envVars =
        if useOptsFile then
          {
            FZF_DEFAULT_OPTS_FILE = lib.mkDefault (toString optsFile);
          }
        else
          {
            FZF_DEFAULT_OPTS = lib.mkDefault opts;
          };
    in
    {
      output = {
        inherit
          colors
          colorSpec
          opts
          optsFile
          ;
      };

      nixos = lib.mkIf (cfg.mode == "nixos") {
        environment.variables = envVars;
      };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        environment.sessionVariables = envVars;
      };
    };
}
