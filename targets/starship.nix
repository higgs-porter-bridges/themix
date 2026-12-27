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
    "starship"
    "enable"
  ];
  supportsAutoInclude = true;
  autoIncludeDescription = ''
    Override `themix.hjem.autoInclude` for Starship. When true, writes
    `xdg.config.files."starship.toml".source` with `lib.mkDefault`.
    When false, only writes the sidecar `starship/themix.toml` palette file.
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
      tomlFmt = pkgs.formats.toml { };
      c = theme.colors;
      inherit (theme) on;

      palette = {
        inherit (c) bg0;
        inherit (c) background;
        inherit (c) surface;
        inherit (c) hover;
        inherit (c) border;
        inherit (c) selection;
        inherit (c) fg0;
        inherit (c) foreground;
        inherit (c) secondary;
        inherit (c) muted;
        inherit (c) accent;
        on_accent = on.accent;
        inherit (c) red;
        inherit (c) green;
        inherit (c) yellow;
        inherit (c) blue;
        inherit (c) magenta;
        inherit (c) cyan;
        inherit (c) orange;
        inherit (c) pink;
      };

      settings = {
        palette = "themix";
        palettes.themix = palette;
      };

      configFile = tomlFmt.generate "themix-starship.toml" settings;

      wrapperModule = {
        settings = {
          palette = lib.mkDefault "themix";
          palettes.themix = lib.mapAttrs (_: lib.mkDefault) palette;
        };
      };
    in
    {
      output = {
        inherit
          palette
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
            "starship"
          ])
          (
            lib.mkIf (cfg.mode == "nixos") {
              programs.starship.settings = {
                palette = lib.mkDefault "themix";
                palettes.themix = lib.mapAttrs (_: lib.mkDefault) palette;
              };
            }
          );

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "starship/themix.toml".source = configFile;
          }
          (lib.mkIf autoInclude {
            "starship.toml".source = lib.mkDefault configFile;
          })
        ];
      };
    };
}
