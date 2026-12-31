{
  modes = [
    "hjem"
    "none"
  ];
  defaultMode = "hjem";
  autoEnableIf = [
    "programs"
    "strata"
    "enable"
  ];

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      ...
    }:
    let
      tomlFmt = pkgs.formats.toml { };
      c = theme.colors;

      themeData = {
        name = "${theme.name} (themix)";
        inherit (c)
          background
          surface
          accent
          border
          ;
        text = c.foreground;
        danger = c.red;
        muted = c.hover;
        highlight = c.selection;
        dim_text = c.secondary;
        syntax_keyword = c.magenta;
        syntax_string = c.green;
        syntax_constant = c.orange;
        syntax_type = c.yellow;
        syntax_preprocessor = c.cyan;
      };

      themeFile = tomlFmt.generate "themix-strata-theme.toml" themeData;
    in
    {
      output = {
        inherit
          themeData
          themeFile
          ;
      };

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files."strata/themes/themix.toml".source = themeFile;
      };
    };
}
