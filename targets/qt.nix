{
  modes = [
    "both"
    "nixos"
    "hjem"
    "none"
  ];
  defaultMode = "both";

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
        manageConfig = lib.mkOption {
          type = lib.types.bool;
          default = defaultHjem.manageConfig or true;
          description = ''
            Write `qt5ct/qt5ct.conf` and `qt6ct/qt6ct.conf` with `lib.mkDefault` in Hjem mode.
            Disable if you manage `qt5ct.conf`/`qt6ct.conf` yourself and only want the color scheme files.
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
      iniFmt = pkgs.formats.ini { };
      r = theme.raw;
      sans = theme.fonts.sansSerif or { };
      mono = theme.fonts.monospace or { };
      manageConfig = (cfg.hjem or { }).manageConfig or true;

      opaque = hex: "#ff${hex}";
      dimmed = hex: "#80${hex}";

      # QPalette::ColorRole order (0..20) used by qt5ct and qt6ct.
      mkPalette =
        {
          text,
          buttonText,
          accent,
          highlight,
          highlightText,
        }:
        lib.concatStringsSep ", " [
          text # 0  WindowText
          (opaque r.surface) # 1  Button
          (opaque r.border) # 2  Light
          (opaque r.hover) # 3  Midlight
          (opaque r.bg0) # 4  Dark
          (opaque r.surface) # 5  Mid
          text # 6  Text
          (opaque r.fg0) # 7  BrightText
          buttonText # 8  ButtonText
          (opaque r.bg0) # 9  Base
          (opaque r.background) # 10 Window
          (opaque r.bg0) # 11 Shadow
          highlight # 12 Highlight
          highlightText # 13 HighlightedText
          accent # 14 Link
          (opaque r.magenta) # 15 LinkVisited
          (opaque r.surface) # 16 AlternateBase
          (opaque r.background) # 17 NoRole
          (opaque r.surface) # 18 ToolTipBase
          text # 19 ToolTipText
          (dimmed r.muted) # 20 PlaceholderText
        ];

      colorScheme = {
        ColorScheme = {
          active_colors = mkPalette {
            text = opaque r.foreground;
            buttonText = opaque r.foreground;
            accent = opaque r.accent;
            highlight = opaque r.selection;
            highlightText = opaque r.fg0;
          };
          disabled_colors = mkPalette {
            text = opaque r.muted;
            buttonText = opaque r.muted;
            accent = dimmed r.accent;
            highlight = opaque r.surface;
            highlightText = opaque r.muted;
          };
          inactive_colors = mkPalette {
            text = opaque r.secondary;
            buttonText = opaque r.secondary;
            accent = opaque r.accent;
            highlight = opaque r.surface;
            highlightText = opaque r.foreground;
          };
        };
      };

      colorSchemeFile = iniFmt.generate "themix-qtct-colors.conf" colorScheme;

      mkQtFont =
        font: fallbackSize:
        if (font.name or null) != null then
          ''"${font.name},${toString (font.size or fallbackSize)},-1,5,400,0,0,0,0,0,0,0,0,0,0,1"''
        else
          null;

      generalFont = mkQtFont sans 10;
      fixedFont = mkQtFont mono 10;

      qtctSettings = {
        Appearance = {
          color_scheme_path = toString colorSchemeFile;
          custom_palette = true;
          style = "Fusion";
        };
      }
      // lib.optionalAttrs (generalFont != null || fixedFont != null) {
        Fonts =
          lib.optionalAttrs (generalFont != null) { general = generalFont; }
          // lib.optionalAttrs (fixedFont != null) { fixed = fixedFont; };
      };

      qt5ctFile = iniFmt.generate "themix-qt5ct.conf" qtctSettings;
      qt6ctFile = iniFmt.generate "themix-qt6ct.conf" qtctSettings;
    in
    {
      output = {
        inherit
          colorScheme
          colorSchemeFile
          qtctSettings
          qt5ctFile
          qt6ctFile
          ;
      };

      nixos = lib.mkIf (cfg.mode == "both" || cfg.mode == "nixos") {
        qt = {
          enable = lib.mkDefault true;
          platformTheme = lib.mkDefault "qt5ct";
        };
      };

      hjem = lib.mkIf (cfg.mode == "both" || cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "qt5ct/colors/themix.conf".source = colorSchemeFile;
            "qt6ct/colors/themix.conf".source = colorSchemeFile;
          }
          (lib.mkIf manageConfig {
            "qt5ct/qt5ct.conf".source = lib.mkDefault qt5ctFile;
            "qt6ct/qt6ct.conf".source = lib.mkDefault qt6ctFile;
          })
        ];
      };
    };
}
