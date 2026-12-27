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
    Override `themix.hjem.autoInclude` for Kitty. When true, prepends
    `include themix.conf` to `xdg.config.files."kitty/kitty.conf".text`.
  '';

  options =
    { lib, ... }:
    {
      applyFonts = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Apply `themix.fonts.monospace` to Kitty when configured.";
      };

      applyOpacity = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Apply `themix.opacity.terminal` to Kitty when configured.";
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
      c = theme.colors;
      inherit (theme) on;
      mono = theme.fonts.monospace or { };
      termOpacity = theme.opacity.terminal or null;
      applyFonts = cfg.applyFonts or true;
      applyOpacity = cfg.applyOpacity or true;

      ansiSettings = builtins.listToAttrs (
        lib.imap0 (i: hex: lib.nameValuePair "color${toString i}" hex) theme.ansi16
      );

      settings = {
        inherit (c) background;
        inherit (c) foreground;
        inherit (c) cursor;
        cursor_text_color = c.background;
        selection_background = c.selection;
        selection_foreground = on.selection;
        active_border_color = c.accent;
        inactive_border_color = c.border;
        active_tab_background = c.accent;
        active_tab_foreground = on.accent;
        inactive_tab_background = c.surface;
        inactive_tab_foreground = c.secondary;
      }
      // ansiSettings
      // lib.optionalAttrs (applyFonts && (mono.name or null) != null) {
        font_family = mono.name;
      }
      // lib.optionalAttrs (applyFonts && (mono.size or null) != null) {
        font_size = mono.size;
      }
      // lib.optionalAttrs (applyOpacity && termOpacity != null) {
        background_opacity = termOpacity;
      };

      confText =
        lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "${k} ${toString v}") settings) + "\n";

      configFile = pkgs.writeText "themix-kitty.conf" confText;

      wrapperModule = {
        settings = lib.mapAttrs (_: lib.mkDefault) settings;
      };
    in
    {
      output = {
        inherit
          settings
          confText
          configFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "kitty/themix.conf".source = configFile;
          }
          (lib.mkIf autoInclude {
            "kitty/kitty.conf".text = lib.mkBefore "include themix.conf";
          })
        ];
      };
    };
}
