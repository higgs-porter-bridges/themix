{
  modes = [
    "hjem"
    "wrapper"
    "none"
  ];
  defaultMode = "hjem";
  isApp = true;

  options =
    {
      lib,
      defaults ? { },
    }:
    let
      defaultHjem = defaults.hjem or { };
    in
    {
      hjem = {
        autoInclude = lib.mkOption {
          type = lib.types.nullOr lib.types.bool;
          default = defaultHjem.autoInclude or null;
          description = ''
            Override `themix.hjem.autoInclude` for Zathura. When true, prepends
            `include themix` to `xdg.config.files."zathura/zathurarc".text`.
          '';
        };
      };
    };

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      hjemAutoInclude ? false,
      ...
    }:
    let
      c = theme.colors;
      cfgAutoInclude = (cfg.hjem or { }).autoInclude or null;
      autoInclude = if cfgAutoInclude != null then cfgAutoInclude else hjemAutoInclude;

      settings = {
        default-bg = c.background;
        default-fg = c.foreground;
        completion-bg = c.background;
        completion-fg = c.foreground;
        completion-group-bg = c.surface;
        completion-group-fg = c.accent;
        completion-highlight-bg = c.selection;
        completion-highlight-fg = c.foreground;
        index-bg = c.background;
        index-fg = c.foreground;
        index-active-bg = c.selection;
        index-active-fg = c.foreground;
        inputbar-bg = c.background;
        inputbar-fg = c.foreground;
        statusbar-bg = c.background;
        statusbar-fg = c.foreground;
        notification-bg = c.background;
        notification-fg = c.foreground;
        notification-error-bg = c.background;
        notification-error-fg = c.red;
        notification-warning-bg = c.background;
        notification-warning-fg = c.yellow;
        highlight-color = c.accent;
        highlight-active-color = c.magenta;
        recolor-lightcolor = c.background;
        recolor-darkcolor = c.foreground;
      };

      themeText =
        lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: ''set ${k} "${v}"'') settings) + "\n";

      themeFile = pkgs.writeText "themix-zathura" themeText;

      wrapperModule = {
        settings = lib.mapAttrs (_: lib.mkDefault) settings;
      };
    in
    {
      output = {
        inherit
          settings
          themeText
          themeFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "zathura/themix".source = themeFile;
          }
          (lib.mkIf autoInclude {
            "zathura/zathurarc".text = lib.mkBefore "include themix";
          })
        ];
      };
    };
}
