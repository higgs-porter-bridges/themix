{
  modes = [
    "nixos"
    "wrapper"
    "hjem"
    "none"
  ];
  defaultMode = "nixos";
  autoEnableIf = [
    "programs"
    "lazygit"
    "enable"
  ];
  supportsAutoInclude = true;
  autoIncludeDescription = ''
    Override `themix.hjem.autoInclude` for lazygit. When true, writes
    `xdg.config.files."lazygit/config.yml".source` with `lib.mkDefault`.
    When false, only writes the sidecar `lazygit/themix.yml` (which you can
    layer via `LG_CONFIG_FILE="$HOME/.config/lazygit/themix.yml,$HOME/.config/lazygit/config.yml"`).
  '';

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      autoInclude ? false,
      hasOption ? _: false,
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

      wrapperModule =
        { lib, ... }:
        {
          settings.gui.theme = lib.mapAttrs (_: lib.mkDefault) guiTheme;
        };
    in
    {
      output = {
        theme = guiTheme;
        inherit
          settings
          configFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos =
        lib.optionalAttrs
          (hasOption [
            "programs"
            "lazygit"
          ])
          (
            lib.mkIf (cfg.mode == "nixos") {
              programs.lazygit.settings.gui.theme = lib.mapAttrs (_: lib.mkDefault) guiTheme;
            }
          );

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "lazygit/themix.yml".source = configFile;
          }
          (lib.mkIf autoInclude {
            "lazygit/config.yml".source = lib.mkDefault configFile;
          })
        ];
      };
    };
}
