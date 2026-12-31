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
  supportsAutoInclude = true;
  autoIncludeDescription = ''
    Override `themix.hjem.autoInclude` for Strata. When true, automatically activates
    the generated theme according to `themix.targets.strata.activation`:
    - `"settings"` (default): prepends `mode = "theme"` and `theme = "themix"` to
      `xdg.config.files."strata/settings.toml".text`.
    - `"override-default"`: symlinks `strata/themes/tokyo-night.toml` to override
      Strata's hardcoded default theme ID while leaving `settings.toml` writable.
  '';

  options =
    { lib, ... }:
    {
      activation = lib.mkOption {
        type = lib.types.enum [
          "settings"
          "override-default"
        ];
        default = "settings";
        description = ''
          How `hjem.autoInclude` activates the generated theme in Strata:
          - `"settings"`: prepends `mode = "theme"` and `theme = "themix"` to
            `xdg.config.files."strata/settings.toml".text` (composable with declarative
            user preferences).
          - `"override-default"`: links `strata/themes/tokyo-night.toml` to the generated
            theme file, overriding Strata's default theme without touching `settings.toml`.
        '';
      };
    };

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
      activation = cfg.activation or "settings";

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

      settingsSnippet = ''
        mode = "theme"
        theme = "themix"
      '';
    in
    {
      output = {
        inherit
          themeData
          themeFile
          settingsSnippet
          ;
      };

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "strata/themes/themix.toml".source = themeFile;
          }
          (lib.mkIf (autoInclude && activation == "settings") {
            "strata/settings.toml".text = lib.mkBefore settingsSnippet;
          })
          (lib.mkIf (autoInclude && activation == "override-default") {
            "strata/themes/tokyo-night.toml".source = lib.mkDefault themeFile;
          })
        ];
      };
    };
}
