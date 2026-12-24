{
  modes = [
    "hjem"
    "wrapper"
    "none"
  ];
  defaultMode = "hjem";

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
          type = lib.types.bool;
          default = defaultHjem.autoInclude or true;
          description = ''
            Prepend `include=~~/themix.conf` to `xdg.config.files."mpv/mpv.conf".text`
            when `mode = "hjem"`. Disable if you manage `mpv.conf` via `.source`.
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
      ...
    }:
    let
      c = theme.colors;
      autoInclude = (cfg.hjem or { }).autoInclude or true;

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

      wrapperModule = if cfg.mode == "wrapper" then wrapperModule else null;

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
