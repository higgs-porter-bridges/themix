{
  modes = [
    "hjem"
    "none"
  ];
  defaultMode = "hjem";

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      ...
    }:
    let
      yamlFmt = pkgs.formats.yaml { };
      c = theme.colors;

      guiTheme = {
        activeBorderColor = [
          c.accent
          "bold"
        ];
        inactiveBorderColor = [ c.border ];
        searchingActiveBorderColor = [
          c.magenta
          "bold"
        ];
        optionsTextColor = [ c.accent ];
        selectedLineBgColor = [ c.selection ];
        cherryPickedCommitFgColor = [ c.accent ];
        cherryPickedCommitBgColor = [ c.surface ];
        unstagedChangesColor = [ c.red ];
        defaultFgColor = [ c.foreground ];
      };

      settings = {
        gui.theme = guiTheme;
      };

      configFile = yamlFmt.generate "themix-lazygit.yml" settings;
    in
    {
      output = {
        theme = guiTheme;
        inherit settings configFile;
      };

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files."lazygit/config.yml" = {
          generator = yamlFmt.generate "lazygit-config.yml";
          value.gui.theme = lib.mapAttrs (_: lib.mkDefault) guiTheme;
        };
      };
    };
}
