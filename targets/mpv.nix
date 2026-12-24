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
            Override `themix.hjem.autoInclude` for mpv. When true, prepends
            `include=~~/themix.conf` to `xdg.config.files."mpv/mpv.conf".text`.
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
        osd-back-color = ''"${c.background}"'';
        osd-border-color = ''"${c.background}"'';
        osd-color = ''"${c.foreground}"'';
        osd-shadow-color = ''"${c.background}"'';
      };

      confText = lib.generators.toKeyValue { } settings;
      confFile = pkgs.writeText "themix-mpv.conf" confText;

      wrapperModule = {
        "mpv.conf".content = lib.mkBefore confText;
      };
    in
    {
      output = {
        inherit
          settings
          confText
          confFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "mpv/themix.conf".source = confFile;
          }
          (lib.mkIf autoInclude {
            "mpv/mpv.conf".text = lib.mkBefore "include=~~/themix.conf";
          })
        ];
      };
    };
}
