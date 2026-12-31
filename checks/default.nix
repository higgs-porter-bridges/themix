{
  self,
  nixpkgs,
  system,
}:

let
  pkgs = nixpkgs.legacyPackages.${system};
  inherit (nixpkgs) lib;

  baseThemeArgs = {
    scheme = "carbonfox";
    fonts = {
      monospace = {
        name = "Hasklug Nerd Font";
        size = 11;
      };
      sansSerif = {
        name = "Noto Sans";
        size = 10;
      };
    };
    cursor = {
      name = "Bibata-Modern-Ice";
      size = 24;
    };
    opacity.terminal = 0.42;
  };

  # Custom target fixtures to test `mkTargetModule` (pluggable user targets)
  customStashdTarget = {
    modes = [
      "nixos"
      "none"
    ];
    defaultMode = "nixos";
    autoEnableIf = [
      "services"
      "mockStashd"
      "enable"
    ];
    generate =
      {
        lib,
        theme,
        cfg,
        hasOption ? _: false,
        ...
      }:
      let
        settings = {
          theme = theme.polarity;
          accent_color = theme.colors.accent;
        };
      in
      {
        output = {
          inherit settings;
        };
        nixos =
          lib.optionalAttrs
            (hasOption [
              "services"
              "mockStashd"
            ])
            (
              lib.mkIf (cfg.mode == "nixos") {
                services.mockStashd.accent = lib.mkDefault theme.colors.accent;
              }
            );
        hjem = { };
      };
  };

  customIdeTarget = {
    modes = [
      "hjem"
      "none"
    ];
    defaultMode = "hjem";
    autoEnable = false;
    generate =
      {
        lib,
        pkgs,
        theme,
        cfg,
        ...
      }:
      let
        themeFile = pkgs.writeText "custom-ide.json" (
          self.lib.renderTemplate theme ''{"name":"{{name}}","bg":"{{background}}","onAccent":"{{on.accent}}"}''
        );
      in
      {
        output = {
          inherit themeFile;
        };
        nixos = { };
        hjem = lib.mkIf (cfg.mode == "hjem") {
          files.".config/custom-ide/themix.json".source = themeFile;
        };
      };
  };

  # 1. Pure library evaluation: presets, light fallback, Base16, YAML file, minimal derivation, templates
  pureDefaultDark = self.lib.mkTheme { inherit pkgs; };
  pureDefaultLight = self.lib.mkTheme {
    inherit pkgs;
    polarity = "light";
  };
  pureTheme = self.lib.mkTheme ({ inherit pkgs; } // baseThemeArgs);
  pureTokyoOverride = self.lib.mkTheme {
    inherit pkgs;
    scheme = "tokyo-night";
    colors.accent = "#ff007c";
  };
  pureNord = self.lib.mkTheme {
    inherit pkgs;
    scheme = "nord";
  };
  pureRosePine = self.lib.mkTheme {
    inherit pkgs;
    scheme = "rose-pine";
  };
  pureGruvbox = self.lib.mkTheme {
    inherit pkgs;
    scheme = "gruvbox-dark";
  };
  pureMocha = self.lib.mkTheme {
    inherit pkgs;
    scheme = "catppuccin-mocha";
  };
  pureMinimal = self.lib.mkTheme {
    inherit pkgs;
    colors = {
      background = "#10141c";
      foreground = "#e6edf3";
      accent = "#abc";
    };
  };
  pureBase16 = self.lib.mkTheme {
    inherit pkgs;
    name = "custom-b16";
    base16 = {
      base00 = "1e1e2e";
      base01 = "313244";
      base02 = "45475a";
      base03 = "6c7086";
      base04 = "a6adc8";
      base05 = "cdd6f4";
      base06 = "f5e0dc";
      base07 = "b4befe";
      base08 = "f38ba8";
      base09 = "fab387";
      base0A = "f9e2af";
      base0B = "a6e3a1";
      base0C = "94e2d5";
      base0D = "89b4fa";
      base0E = "cba6f7";
      base0F = "f2cdcd";
    };
  };
  pureBase16YamlFile = self.lib.mkTheme {
    inherit pkgs;
    base16File = "${pkgs.base16-schemes}/share/themes/tokyo-night-dark.yaml";
    colors.accent = "#ff007c";
  };
  pureTemplateRendered = self.lib.renderTemplate pureTheme "{{name}}|{{polarity}}|{{background}}|{{raw.accent}}|{{rgb.accent}}|{{on.accent}}";

  # 2. NixOS evaluation with autoEnable = true, defaultAppMode = "wrapper", service detection, and custom targets
  nixosAutoEval = nixpkgs.lib.nixosSystem {
    inherit system;
    modules = [
      self.nixosModules.default
      (self.lib.mkTargetModule "mockStashd" customStashdTarget)
      (self.lib.mkTargetModule "customIde" customIdeTarget)
      (
        { lib, ... }:
        {
          options = {
            programs.spicetify = {
              enable = lib.mkEnableOption "spicetify";
              colorScheme = lib.mkOption {
                type = lib.types.str;
                default = "";
              };
              customColorScheme = lib.mkOption {
                type = lib.types.attrsOf lib.types.str;
                default = { };
              };
            };
            programs.strata = {
              enable = lib.mkEnableOption "strata";
            };
            services.mockStashd = {
              enable = lib.mkEnableOption "mockStashd";
              accent = lib.mkOption {
                type = lib.types.str;
                default = "";
              };
            };
          };

          config = {
            boot.loader.limine.enable = true;
            programs = {
              bat.enable = true;
              foot.enable = true;
              lazygit.enable = true;
              spicetify.enable = true;
              starship.enable = true;
              strata.enable = true;
              tmux.enable = true;
              yazi.enable = true;
            };
            services.mockStashd.enable = true;
            environment.variables.FZF_DEFAULT_OPTS = "--height 40% --layout=reverse";

            themix = baseThemeArgs // {
              enable = true;
              autoEnable = true;
              targets.mpv.enable = false; # explicit opt-out must beat autoEnable
            };
          };
        }
      )
    ];
  };

  # NixOS evaluation WITHOUT limine/ly/cursor/fonts configured to check smart autoEnable guards
  nixosMinimalAutoEval = nixpkgs.lib.nixosSystem {
    inherit system;
    modules = [
      self.nixosModules.default
      {
        themix = {
          enable = true;
          autoEnable = true;
        };
      }
    ];
  };

  # NixOS evaluation with explicit targets in hjem mode (wrapperModules still exposed!)
  nixosHjemModeEval = nixpkgs.lib.nixosSystem {
    inherit system;
    modules = [
      self.nixosModules.default
      {
        themix = baseThemeArgs // {
          enable = true;
          targets = {
            ghostty = {
              enable = true;
              mode = "hjem";
            };
            ly.enable = true;
          };
        };
      }
    ];
  };

  # 3. Wrapper module merge & zero-clash checks
  mergedWrappers = self.lib.mergeWrapperModules nixosAutoEval.config.themix.wrapperModules {
    ghostty = {
      settings = {
        background-opacity = 0.8;
        window-padding-x = 20;
      };
    };
    niri = {
      settings.cursor = {
        xcursor-size = 32;
      };
    };
    yazi = {
      theme.mgr.hovered = {
        bold = false;
      };
    };
    lazygit = {
      settings.gui = {
        showIcons = true;
      };
    };
    fuzzel = {
      settings.main = {
        width = 40;
      };
    };
    helix = {
      settings = {
        editor.line-number = "relative";
      };
    };
  };

  evalGhosttyWrapper = lib.evalModules {
    modules = [
      (
        { lib, ... }:
        {
          options.settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        }
      )
      mergedWrappers.ghostty
    ];
  };

  evalNiriFreeform = lib.evalModules {
    modules = [
      (
        { lib, ... }:
        {
          options.settings = lib.mkOption {
            type = lib.types.submodule {
              freeformType = lib.types.attrs;
            };
            default = { };
          };
        }
      )
      mergedWrappers.niri
    ];
  };

  tomlFmt = pkgs.formats.toml { };
  evalYaziWrapper = lib.evalModules {
    modules = [
      (
        { lib, ... }:
        {
          options.theme = lib.mkOption {
            inherit (tomlFmt) type;
            default = { };
          };
        }
      )
      mergedWrappers.yazi
    ];
  };

  yamlFmt = pkgs.formats.yaml { };
  evalLazygitWrapper = lib.evalModules {
    modules = [
      (
        { lib, ... }:
        {
          options.settings = lib.mkOption {
            inherit (yamlFmt) type;
            default = { };
          };
        }
      )
      mergedWrappers.lazygit
    ];
  };

  evalHelixWrapper = lib.evalModules {
    modules = [
      (
        { lib, ... }:
        {
          options = {
            themes = lib.mkOption {
              type = lib.types.attrsOf tomlFmt.type;
              default = { };
            };
            settings = lib.mkOption {
              inherit (tomlFmt) type;
              default = { };
            };
          };
        }
      )
      mergedWrappers.helix
    ];
  };

  # 4. Hjem evaluation across sidecar default, autoInclude=true, priority overrides, and wrapper mode
  mkFileOption =
    lib:
    lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            type = lib.mkOption {
              type = lib.types.str;
              default = "symlink";
            };
            permissions = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
            };
            source = lib.mkOption {
              type = lib.types.nullOr lib.types.path;
              default = null;
            };
            text = lib.mkOption {
              type = lib.types.nullOr lib.types.lines;
              default = null;
            };
            generator = lib.mkOption {
              type = lib.types.nullOr lib.types.anything;
              default = null;
            };
            value = lib.mkOption {
              type = lib.types.nullOr (lib.types.attrsOf lib.types.anything);
              default = null;
            };
          };
        }
      );
      default = { };
    };

  hjemFallbackThemix = baseThemeArgs // {
    enable = true;
    autoEnable = true;
    defaultAppMode = "hjem";
    targets = {
      antigravity.enable = true;
      customIde.enable = true;
      bat = {
        enable = true;
        mode = "hjem";
      };
      foot = {
        enable = true;
        mode = "hjem";
      };
      lazygit = {
        enable = true;
        mode = "hjem";
      };
      starship = {
        enable = true;
        mode = "hjem";
      };
      strata.enable = true;
      tmux = {
        enable = true;
        mode = "hjem";
      };
      yazi = {
        enable = true;
        mode = "hjem";
      };
    };
  };

  mkHjemEval =
    {
      osThemix ? hjemFallbackThemix,
      extraModule ? { },
      extraHjemModules ? [ (self.lib.mkHjemTargetModule "customIde" customIdeTarget) ],
    }:
    lib.evalModules {
      class = "hjem";
      specialArgs = {
        inherit pkgs;
        osConfig = {
          themix = osThemix;
        };
      };
      modules = [
        (
          { lib, ... }:
          {
            _class = "hjem";
            options = {
              files = mkFileOption lib;
              xdg.config.files = mkFileOption lib;
              environment.sessionVariables = lib.mkOption {
                type = lib.types.attrsOf lib.types.str;
                default = { };
              };
            };
          }
        )
        self.hjemModules.default
        extraModule
      ]
      ++ extraHjemModules;
    };

  # Default Hjem: autoInclude = false -> sidecar files only, zero clash with user .source
  hjemDefaultSafe = mkHjemEval {
    extraModule = {
      xdg.config.files."ghostty/config".source = pkgs.writeText "user-ghostty" "window-padding-x = 20\n";
    };
  };

  # Opt-in autoInclude = true with per-target override (btop disabled) + per-user color override
  hjemAutoInclude = mkHjemEval {
    extraModule = {
      themix = {
        hjem.autoInclude = true;
        colors.accent = "#ff007c";
        targets.btop.hjem.autoInclude = false;
      };
      xdg.config.files."ghostty/config".text = ''
        window-padding-x = 20
      '';
      xdg.config.files."strata/settings.toml".text = ''
        check_for_updates = false
      '';
    };
  };

  # Strata override-default activation (keeps settings.toml untouched)
  hjemStrataOverrideDefault = mkHjemEval {
    extraModule = {
      themix = {
        hjem.autoInclude = true;
        targets.strata.activation = "override-default";
      };
    };
  };

  # Wrapper mode inherited from NixOS: Hjem writes NO app dotfiles, keeps toolkit files
  hjemWrapperMode = mkHjemEval {
    osThemix = nixosAutoEval.config.themix;
  };

  # Per-user Hjem configuring cursor when NixOS did not
  hjemLateCursor = mkHjemEval {
    osThemix = nixosMinimalAutoEval.config.themix;
    extraHjemModules = [ ];
    extraModule = {
      themix.cursor = {
        name = "Bibata-Modern-Classic";
        size = 24;
      };
    };
  };

  assertCheck =
    name: cond: msg:
    if cond then true else throw "themix check '${name}' failed: ${msg}";

  assertions = [
    # Palette, presets, Base16, YAML, WCAG contrast, templates
    (assertCheck "default-dark-preset" (
      pureDefaultDark.scheme == "carbonfox"
      && pureDefaultDark.isDark
      && pureDefaultDark.raw.background == "161616"
    ) "default dark preset mismatch")
    (assertCheck "default-light-preset" (
      pureDefaultLight.scheme == "catppuccin-latte"
      && pureDefaultLight.isLight
      && pureDefaultLight.raw.background == "eff1f5"
    ) "default light preset mismatch")
    (assertCheck "tokyo-override" (
      pureTokyoOverride.name == "tokyo-night"
      && pureTokyoOverride.colors.background == "#1a1b26"
      && pureTokyoOverride.colors.red == "#f7768e"
      && pureTokyoOverride.colors.accent == "#ff007c"
    ) "scheme override mismatch")
    (assertCheck "all-builtin-schemes-official" (
      pureNord.colors.fg0 == "#eceff4"
      && pureRosePine.colors.fg0 == "#e0def4"
      && pureGruvbox.colors.background == "#282828"
      && pureMocha.colors.background == "#1e1e2e"
    ) "built-in nixpkgs scheme resolution mismatch")
    (assertCheck "minimal-derivation" (
      pureMinimal.colors.accent == "#aabbcc"
      && pureMinimal.colors.surface != pureMinimal.colors.background
      && pureMinimal.colors.border != pureMinimal.colors.background
      && pureMinimal.colors.muted != pureMinimal.colors.foreground
      && pureMinimal.bright.blue != pureMinimal.colors.blue
    ) "minimal palette derivation collapsed tokens")
    (assertCheck "base16-conversion" (
      pureBase16.colors.background == "#1e1e2e"
      && pureBase16.colors.foreground == "#cdd6f4"
      && pureBase16.colors.accent == "#89b4fa"
      && pureBase16.colors.red == "#f38ba8"
    ) "base16 conversion mismatch")
    (assertCheck "base16-yaml-file" (
      pureBase16YamlFile.isDark
      && pureBase16YamlFile.colors.background == "#1a1b26"
      && pureBase16YamlFile.colors.accent == "#ff007c"
    ) "base16File YAML parsing or override mismatch")
    (assertCheck "wcag-contrast-dark" (
      pureDefaultDark.on.accent == pureDefaultDark.colors.bg0
      && pureDefaultDark.on.selection == pureDefaultDark.colors.fg0
    ) "dark WCAG contrast foreground mismatch")
    (assertCheck "wcag-contrast-light" (
      pureDefaultLight.on.accent == pureDefaultLight.colors.bg0
      && pureDefaultLight.on.yellow == pureDefaultLight.colors.fg0
    ) "light WCAG contrast foreground mismatch")
    (assertCheck "render-template" (
      pureTemplateRendered == "carbonfox|dark|#161616|78a9ff|120, 169, 255|#111111"
    ) "renderTemplate mismatch: ${pureTemplateRendered}")
    (assertCheck "palette-ansi16" (builtins.length pureTheme.ansi16 == 16) "ansi16 must have 16 colors")
    (assertCheck "palette-rgb" (pureTheme.rgbString.accent == "120, 169, 255") "rgbString mismatch")

    # NixOS autoEnable, service detection, and custom mkTargetModule
    (assertCheck "autoEnable-limine-active" (
      nixosAutoEval.config.themix.targets.limine.enable
      && nixosAutoEval.config.boot.loader.limine.style.backdrop == "161616"
    ) "limine should auto-enable when boot.loader.limine.enable = true")
    (assertCheck "autoEnable-ly-inactive" (
      !nixosAutoEval.config.themix.targets.ly.enable
    ) "ly must not auto-enable when services.displayManager.ly.enable = false")
    (assertCheck "mkTargetModule-service-active" (
      nixosAutoEval.config.themix.targets.mockStashd.enable
      && nixosAutoEval.config.services.mockStashd.accent == "#78a9ff"
    ) "custom mkTargetModule mockStashd did not wire service config")
    (assertCheck "mkTargetModule-optin-respects-autoEnable-false" (
      !nixosAutoEval.config.themix.targets.customIde.enable
      && !nixosAutoEval.config.themix.targets.antigravity.enable
    ) "opt-in targets with autoEnable = false must remain opt-in")
    (assertCheck "autoEnable-explicit-optout" (
      !nixosAutoEval.config.themix.targets.mpv.enable
    ) "explicit targets.mpv.enable = false must beat autoEnable")
    (assertCheck "autoEnable-no-cursor-fonts" (
      !nixosMinimalAutoEval.config.themix.targets.cursor.enable
      && !nixosMinimalAutoEval.config.themix.targets.fonts.enable
      && !nixosMinimalAutoEval.config.themix.targets.limine.enable
      && !nixosMinimalAutoEval.config.themix.targets.bat.enable
      && !nixosMinimalAutoEval.config.themix.targets.foot.enable
      && !nixosMinimalAutoEval.config.themix.targets.lazygit.enable
      && !nixosMinimalAutoEval.config.themix.targets.starship.enable
      && !nixosMinimalAutoEval.config.themix.targets.strata.enable
      && !nixosMinimalAutoEval.config.themix.targets.tmux.enable
      && !nixosMinimalAutoEval.config.themix.targets.yazi.enable
    ) "unconfigured cursor/fonts/services/programs should stay disabled")
    (assertCheck "default-app-mode-is-wrapper" (
      nixosAutoEval.config.themix.defaultAppMode == "wrapper"
      && nixosAutoEval.config.themix.targets.ghostty.mode == "wrapper"
    ) "non-NixOS app targets must default to wrapper mode")
    (assertCheck "native-nixos-program-targets" (
      nixosAutoEval.config.themix.targets.bat.mode == "nixos"
      && nixosAutoEval.config.programs.bat.settings.theme == [ "themix" ]
      && nixosAutoEval.config.environment.variables ? BAT_CACHE_PATH
      && nixosAutoEval.config.themix.targets.foot.mode == "nixos"
      && nixosAutoEval.config.programs.foot.settings.colors.background == "161616"
      && nixosAutoEval.config.themix.targets.lazygit.mode == "nixos"
      && nixosAutoEval.config.programs.lazygit.settings.gui.theme.defaultFgColor == [ "#f2f4f8" ]
      && nixosAutoEval.config.themix.targets.starship.mode == "nixos"
      && nixosAutoEval.config.programs.starship.settings.palette == "themix"
      && nixosAutoEval.config.themix.targets.tmux.mode == "nixos"
      && lib.hasInfix "pane-active-border-style" nixosAutoEval.config.programs.tmux.extraConfig
      && nixosAutoEval.config.themix.targets.yazi.mode == "nixos"
      && nixosAutoEval.config.programs.yazi.settings.theme.mgr.cwd.fg == "#33b1ff"
    ) "native NixOS program targets did not configure programs.* cleanly")
    (assertCheck "autoEnable-strata-active" (
      nixosAutoEval.config.themix.targets.strata.enable
      && nixosAutoEval.config.themix.targets.strata.mode == "hjem"
    ) "strata should auto-enable when programs.strata.enable = true")
    (assertCheck "spicetify-custom-scheme" (
      nixosAutoEval.config.programs.spicetify.colorScheme == "custom"
      && nixosAutoEval.config.programs.spicetify.customColorScheme.main == "161616"
    ) "spicetify should set colorScheme = custom and customColorScheme")
    (assertCheck "fzf-opts-file-no-clash" (
      nixosAutoEval.config.environment.variables ? FZF_DEFAULT_OPTS_FILE
      && nixosAutoEval.config.environment.variables.FZF_DEFAULT_OPTS == "--height 40% --layout=reverse"
    ) "fzf should export FZF_DEFAULT_OPTS_FILE without clashing with FZF_DEFAULT_OPTS")
    (assertCheck "gtk-dconf-polarity" (
      nixosAutoEval.config.programs.dconf.enable
      && builtins.length nixosAutoEval.config.programs.dconf.profiles.user.databases >= 1
    ) "gtk should configure dconf color-scheme for libadwaita")
    (assertCheck "cursor-hyprcursor" (
      nixosAutoEval.config.environment.variables.XCURSOR_THEME == "Bibata-Modern-Ice"
      && nixosAutoEval.config.environment.variables.HYPRCURSOR_THEME == "Bibata-Modern-Ice"
    ) "cursor variables mismatch")
    (assertCheck "ly-bg" (
      nixosHjemModeEval.config.services.displayManager.ly.settings.bg == "0x00161616"
    ) "ly bg mismatch")

    # Wrapper modules exposed regardless of mode & zero-clash merging
    (assertCheck "wrappers-exposed-in-hjem-mode" (
      nixosHjemModeEval.config.themix.wrapperModules ? ghostty
    ) "wrapperModules should be exposed for enabled targets even in hjem mode")
    (assertCheck "wrappers-registered-autoEnable" (lib.all
      (n: nixosAutoEval.config.themix.wrapperModules ? ${n})
      [
        "alacritty"
        "bat"
        "btop"
        "foot"
        "fuzzel"
        "ghostty"
        "helix"
        "imv"
        "kitty"
        "lazygit"
        "mako"
        "niri"
        "rofi"
        "starship"
        "tmux"
        "waybar"
        "yazi"
        "zathura"
      ]
    ) "expected wrapperModules missing")
    (assertCheck "wrapper-ghostty-override" (
      evalGhosttyWrapper.config.settings.background == "#161616"
      && evalGhosttyWrapper.config.settings.background-opacity == 0.8
      && evalGhosttyWrapper.config.settings.window-padding-x == 20
    ) "ghostty wrapper merge mismatch")
    (assertCheck "wrapper-niri-freeform-no-clash" (
      evalNiriFreeform.config.settings.cursor.xcursor-size == 32
      && evalNiriFreeform.config.settings.layout.background-color == "#161616"
    ) "niri freeform wrapper clashed with user cursor")
    (assertCheck "wrapper-yazi-leaf-merge" (
      evalYaziWrapper.config.theme.mgr.hovered.bold == false
      && evalYaziWrapper.config.theme.mgr.hovered.bg == "#353535"
      && evalYaziWrapper.config.theme.mgr.hovered.fg == "#f2f4f8"
    ) "yazi wrapper did not preserve sibling keys on override")
    (assertCheck "wrapper-lazygit-merge" (
      evalLazygitWrapper.config.settings.gui.showIcons == true
      && evalLazygitWrapper.config.settings.gui.theme.defaultFgColor == [ "#f2f4f8" ]
    ) "lazygit wrapper merge mismatch")
    (assertCheck "wrapper-helix-merge" (
      evalHelixWrapper.config.settings.theme == "themix"
      && evalHelixWrapper.config.settings.editor.line-number == "relative"
      && evalHelixWrapper.config.themes.themix.keyword == "#be95ff"
    ) "helix wrapper merge mismatch")

    # Hjem zero-clash sidecar default vs opt-in autoInclude vs wrapper mode
    (assertCheck "hjem-default-no-main-configs" (lib.all
      (p: !(hjemDefaultSafe.config.xdg.config.files ? ${p}))
      [
        "alacritty/alacritty.toml"
        "bat/config"
        "btop/btop.conf"
        "foot/foot.ini"
        "fuzzel/fuzzel.ini"
        "gtk-3.0/gtk.css"
        "gtk-4.0/gtk.css"
        "helix/config.toml"
        "imv/config"
        "kitty/kitty.conf"
        "lazygit/config.yml"
        "mako/config"
        "mpv/mpv.conf"
        "niri/config.kdl"
        "rofi/config.rasi"
        "starship.toml"
        "strata/settings.toml"
        "strata/themes/tokyo-night.toml"
        "tmux/tmux.conf"
        "waybar/style.css"
        "yazi/theme.toml"
        "zathura/zathurarc"
      ]
    ) "hjem.autoInclude=false (default) must not touch main user config files")
    (assertCheck "hjem-default-sidecars" (lib.all (p: hjemDefaultSafe.config.xdg.config.files ? ${p}) [
      "alacritty/themix.toml"
      "bat/themes/themix.tmTheme"
      "bat/themix.conf"
      "btop/themes/themix.theme"
      "foot/themix.ini"
      "fuzzel/themix.ini"
      "ghostty/themes/themix"
      "ghostty/themix.conf"
      "gtk-3.0/settings.ini"
      "gtk-4.0/settings.ini"
      "gtk-3.0/themix.css"
      "gtk-4.0/themix.css"
      "helix/themes/themix.toml"
      "imv/themix"
      "kitty/themix.conf"
      "lazygit/themix.yml"
      "mako/themix"
      "mpv/themix.conf"
      "niri/themix.kdl"
      "qt5ct/qt5ct.conf"
      "qt6ct/qt6ct.conf"
      "qt5ct/colors/themix.conf"
      "qt6ct/colors/themix.conf"
      "rofi/themix.rasi"
      "starship/themix.toml"
      "strata/themes/themix.toml"
      "tmux/themix.conf"
      "waybar/themix.css"
      "yazi/flavors/themix.yazi/flavor.toml"
      "zathura/themix"
    ]) "missing expected sidecar Hjem XDG config files")
    (assertCheck "hjem-cursor-index" (
      hjemDefaultSafe.config.files ? ".icons/default/index.theme"
    ) "cursor index.theme missing in Hjem")
    (assertCheck "hjem-antigravity-plugin" (
      hjemDefaultSafe.config.files ? ".gemini/config/plugins/themix-carbonfox/plugin.json"
      && hjemDefaultSafe.config.files ? ".gemini/config/plugins/themix-carbonfox/themes/carbonfox.json"
    ) "antigravity plugin files missing in Hjem")
    (assertCheck "hjem-custom-target-module" (
      hjemDefaultSafe.config.files ? ".config/custom-ide/themix.json"
    ) "custom mkHjemTargetModule file missing in Hjem")
    (assertCheck "hjem-autoInclude-merge" (
      lib.hasPrefix "config-file = ?themix.conf\nwindow-padding-x = 20"
        hjemAutoInclude.config.xdg.config.files."ghostty/config".text
      && hjemAutoInclude.config.xdg.config.files ? "gtk-3.0/gtk.css"
      && hjemAutoInclude.config.xdg.config.files ? "niri/config.kdl"
      && hjemAutoInclude.config.xdg.config.files ? "lazygit/config.yml"
      && hjemAutoInclude.config.xdg.config.files ? "yazi/theme.toml"
      && hjemAutoInclude.config.xdg.config.files ? "waybar/style.css"
      && hjemAutoInclude.config.xdg.config.files ? "fuzzel/fuzzel.ini"
      &&
        lib.hasPrefix "mode = \"theme\"\ntheme = \"themix\"\n\ncheck_for_updates = false"
          hjemAutoInclude.config.xdg.config.files."strata/settings.toml".text
      && !(hjemAutoInclude.config.xdg.config.files ? "strata/themes/tokyo-night.toml")
      && !(hjemAutoInclude.config.xdg.config.files ? "btop/btop.conf")
      && hjemAutoInclude.config.themix.resolved.colors.accent == "#ff007c"
      && hjemAutoInclude.config.themix.resolved.colors.background == "#161616"
    ) "hjem autoInclude + per-target override + color inheritance mismatch")
    (assertCheck "hjem-strata-override-default" (
      hjemStrataOverrideDefault.config.xdg.config.files ? "strata/themes/themix.toml"
      && hjemStrataOverrideDefault.config.xdg.config.files ? "strata/themes/tokyo-night.toml"
      && !(hjemStrataOverrideDefault.config.xdg.config.files ? "strata/settings.toml")
    ) "strata override-default activation should link tokyo-night.toml without touching settings.toml")
    (assertCheck "hjem-wrapper-mode-skips-apps" (
      !(hjemWrapperMode.config.xdg.config.files ? "ghostty/themix.conf")
      && !(hjemWrapperMode.config.xdg.config.files ? "yazi/flavors/themix.yazi/flavor.toml")
      && !(hjemWrapperMode.config.xdg.config.files ? "niri/themix.kdl")
      && !(hjemWrapperMode.config.xdg.config.files ? "waybar/themix.css")
      && hjemWrapperMode.config.xdg.config.files ? "gtk-3.0/themix.css"
      && hjemWrapperMode.config.xdg.config.files ? "qt5ct/colors/themix.conf"
    ) "defaultAppMode=wrapper should suppress Hjem app files while keeping toolkits")
    (assertCheck "hjem-late-cursor-autoEnable" (
      hjemLateCursor.config.themix.targets.cursor.enable
      && hjemLateCursor.config.files ? ".icons/default/index.theme"
    ) "hjem configuring cursor when NixOS did not should auto-enable cursor target")
  ];
in
{
  targets =
    assert lib.all lib.id assertions;
    pkgs.runCommand "themix-check-targets" { } ''
      # Ghostty
      grep -q '^background = #161616$' ${pureTheme.targets.ghostty.output.themeFile}
      grep -q '^palette = 0=#161616$' ${pureTheme.targets.ghostty.output.themeFile}
      grep -q '^palette = 15=#f2f4f8$' ${pureTheme.targets.ghostty.output.themeFile}
      ! grep -q '^font-family' ${pureTheme.targets.ghostty.output.themeFile}
      grep -q '^font-family = Hasklug Nerd Font$' ${pureTheme.targets.ghostty.output.configFile}
      grep -q '^background-opacity = 0\.42' ${pureTheme.targets.ghostty.output.configFile}

      # GTK & Qt
      grep -q '@define-color window_bg_color #161616;' ${pureTheme.targets.gtk.output.cssFile}
      grep -q '@define-color accent_fg_color #111111;' ${pureTheme.targets.gtk.output.cssFile}
      grep -q '^gtk-application-prefer-dark-theme=true$' ${pureTheme.targets.gtk.output.settingsFile}
      grep -q '^active_colors=#fff2f4f8,' ${pureTheme.targets.qt.output.colorSchemeFile}

      # Existing terminal & desktop apps
      grep -q '^theme\[main_bg\]="#161616"$' ${pureTheme.targets.btop.output.themeFile}
      grep -q 'default-bg "#161616"' ${pureTheme.targets.zathura.output.themeFile}
      grep -q 'osd-color="#f2f4f8"' ${pureTheme.targets.mpv.output.confFile}
      grep -q 'background=161616' ${pureTheme.targets.imv.output.configFile}
      grep -q 'fg = "#33b1ff"' ${pureTheme.targets.yazi.output.flavorFile}
      grep -q 'dark = "themix"' ${pureTheme.targets.yazi.output.flavorSelectorFile}
      grep -q 'activeBorderColor:' ${pureTheme.targets.lazygit.output.configFile}
      grep -q '^  xcursor-theme "Bibata-Modern-Ice"$' ${pureTheme.targets.niri.output.kdlFile}
      grep -q 'active-color "#78a9ff"' ${pureTheme.targets.niri.output.kdlFile}
      grep -q 'bg:#161616' ${pureTheme.targets.fzf.output.optsFile}

      # New Wayland & CLI targets
      grep -q 'background=161616ff' ${pureTheme.targets.fuzzel.output.configFile}
      grep -q 'accent: #78a9ff;' ${pureTheme.targets.rofi.output.themeFile}
      grep -q '@define-color accent #78a9ff;' ${pureTheme.targets.waybar.output.cssFile}
      grep -q 'background-color=#161616' ${pureTheme.targets.mako.output.configFile}
      grep -q '<string>#161616</string>' ${pureTheme.targets.bat.output.themeFile}
      BAT_CACHE_PATH=${pureTheme.targets.bat.output.cacheDir} ${pkgs.bat}/bin/bat --list-themes | grep -qx 'themix'
      grep -q 'pane-active-border-style "fg=#78a9ff"' ${pureTheme.targets.tmux.output.confFile}
      grep -q 'palette = "themix"' ${pureTheme.targets.starship.output.configFile}
      grep -q 'regular0=161616' ${pureTheme.targets.foot.output.configFile}
      grep -q '^background #161616$' ${pureTheme.targets.kitty.output.configFile}
      grep -q 'background = "#161616"' ${pureTheme.targets.alacritty.output.configFile}
      grep -q 'keyword = "#be95ff"' ${pureTheme.targets.helix.output.themeFile}
      grep -q '"id": "themix-carbonfox"' ${pureTheme.targets.antigravity.output.themeFile}
      grep -q '"primary": "#78a9ff"' ${pureTheme.targets.antigravity.output.themeFile}
      grep -q '^name = "carbonfox (themix)"$' ${pureTheme.targets.strata.output.themeFile}
      grep -q '^background = "#161616"$' ${pureTheme.targets.strata.output.themeFile}
      grep -q '^accent = "#78a9ff"$' ${pureTheme.targets.strata.output.themeFile}
      grep -q '^syntax_keyword = "#be95ff"$' ${pureTheme.targets.strata.output.themeFile}

      touch $out
    '';

  formatting = pkgs.runCommand "themix-check-formatting" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
    find ${self} -name '*.nix' -print0 | xargs -0 nixfmt --check
    touch $out
  '';

  deadnix = pkgs.runCommand "themix-check-deadnix" { nativeBuildInputs = [ pkgs.deadnix ]; } ''
    deadnix --fail ${self}
    touch $out
  '';

  statix = pkgs.runCommand "themix-check-statix" { nativeBuildInputs = [ pkgs.statix ]; } ''
    statix check ${self}
    touch $out
  '';
}
