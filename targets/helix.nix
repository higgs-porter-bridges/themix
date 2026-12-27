{
  modes = [
    "wrapper"
    "hjem"
    "none"
  ];
  defaultMode = "wrapper";
  isApp = true;
  supportsAutoInclude = true;
  autoIncludeDescription = ''
    Override `themix.hjem.autoInclude` for Helix. When true, writes
    `xdg.config.files."helix/config.toml"` setting `theme = "themix"` with `lib.mkDefault`.
  '';

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      autoInclude ? false,
      ...
    }:
    let
      tomlFmt = pkgs.formats.toml { };
      c = theme.colors;
      inherit (theme) on;

      themeSpec = {
        "ui.background" = {
          bg = c.background;
        };
        "ui.text" = c.foreground;
        "ui.text.focus" = {
          fg = c.fg0;
          modifiers = [ "bold" ];
        };
        "ui.cursor" = {
          fg = c.background;
          bg = c.cursor;
        };
        "ui.cursor.match" = {
          fg = c.accent;
          modifiers = [ "bold" ];
        };
        "ui.selection" = {
          bg = c.selection;
        };
        "ui.linenr" = c.muted;
        "ui.linenr.selected" = {
          fg = c.accent;
          modifiers = [ "bold" ];
        };
        "ui.cursorline.primary" = {
          bg = c.surface;
        };
        "ui.statusline" = {
          fg = c.foreground;
          bg = c.surface;
        };
        "ui.statusline.inactive" = {
          fg = c.muted;
          bg = c.bg0;
        };
        "ui.statusline.normal" = {
          fg = on.accent;
          bg = c.accent;
          modifiers = [ "bold" ];
        };
        "ui.statusline.insert" = {
          fg = on.green;
          bg = c.green;
          modifiers = [ "bold" ];
        };
        "ui.statusline.select" = {
          fg = on.magenta;
          bg = c.magenta;
          modifiers = [ "bold" ];
        };
        "ui.popup" = {
          fg = c.foreground;
          bg = c.surface;
        };
        "ui.menu" = {
          fg = c.foreground;
          bg = c.surface;
        };
        "ui.menu.selected" = {
          fg = on.selection;
          bg = c.selection;
        };
        "ui.window" = c.border;
        "ui.virtual.whitespace" = c.border;

        comment = {
          fg = c.muted;
          modifiers = [ "italic" ];
        };
        keyword = c.magenta;
        function = c.blue;
        string = c.green;
        constant = c.orange;
        "constant.numeric" = c.orange;
        type = c.yellow;
        variable = c.foreground;
        "variable.other.member" = c.cyan;
        operator = c.secondary;
        punctuation = c.secondary;
        tag = c.red;
        attribute = c.cyan;

        "diff.plus" = c.green;
        "diff.minus" = c.red;
        "diff.delta" = c.yellow;

        "diagnostic.error".underline = {
          color = c.red;
          style = "curl";
        };
        "diagnostic.warning".underline = {
          color = c.yellow;
          style = "curl";
        };
        "diagnostic.info".underline = {
          color = c.blue;
          style = "curl";
        };
        "diagnostic.hint".underline = {
          color = c.cyan;
          style = "curl";
        };
        error = c.red;
        warning = c.yellow;
        info = c.blue;
        hint = c.cyan;
      };

      themeFile = tomlFmt.generate "themix-helix.toml" themeSpec;
      configFile = tomlFmt.generate "themix-helix-config.toml" { theme = "themix"; };

      wrapperModule = {
        themes.themix = lib.mapAttrsRecursive (_: lib.mkDefault) themeSpec;
        settings.theme = lib.mkDefault "themix";
      };
    in
    {
      output = {
        theme = themeSpec;
        inherit
          themeFile
          configFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "helix/themes/themix.toml".source = themeFile;
          }
          (lib.mkIf autoInclude {
            "helix/config.toml".source = lib.mkDefault configFile;
          })
        ];
      };
    };
}
