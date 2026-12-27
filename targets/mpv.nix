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
    Override `themix.hjem.autoInclude` for mpv. When true, prepends
    `include=~~/themix.conf` to `xdg.config.files."mpv/mpv.conf".text`.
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
      c = theme.colors;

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
