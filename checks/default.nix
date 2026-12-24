{
  self,
  nixpkgs,
  system,
}:

let
  pkgs = nixpkgs.legacyPackages.${system};
  lib = nixpkgs.lib;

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

  # 1. Pure library evaluation: presets, light fallback, Base16, minimal color derivation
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

  # 2. NixOS evaluation with autoEnable = true, defaultAppMode = "wrapper", and service detection
  nixosAutoEval = nixpkgs.lib.nixosSystem {
    inherit system;
    modules = [
      self.nixosModules.default
      (
        { lib, ... }:
        {
          # Stub external spicetify option to verify autoEnableIf + colorScheme = "custom".
          options.programs.spicetify = {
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

          config = {
            boot.loader.limine.enable = true;
            programs.spicetify.enable = true;
            # User's own FZF_DEFAULT_OPTS must coexist with themix's FZF_DEFAULT_OPTS_FILE.
            environment.variables.FZF_DEFAULT_OPTS = "--height 40% --layout=reverse";

            themix = baseThemeArgs // {
              enable = true;
              autoEnable = true;
              defaultAppMode = "wrapper";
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
            ghostty.enable = true;
            ly.enable = true;
            stashd.enable = true; # stays safe when stashd module is absent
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

  # Niri freeform schema matching `lassulus/wrappers` (`submodule { freeformType = lib.types.attrs; }`)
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

  # Yazi TOML freeform schema: leaf-level mkDefault preserves sibling keys
  tomlFmt = pkgs.formats.toml { };
  evalYaziWrapper = lib.evalModules {
    modules = [
      (
        { lib, ... }:
        {
          options.theme = lib.mkOption {
            type = tomlFmt.type;
            default = { };
          };
        }
      )
      mergedWrappers.yazi
    ];
  };

  # Lazygit YAML freeform schema
  yamlFmt = pkgs.formats.yaml { };
  evalLazygitWrapper = lib.evalModules {
    modules = [
      (
        { lib, ... }:
        {
          options.settings = lib.mkOption {
            type = yamlFmt.type;
            default = { };
          };
        }
      )
      mergedWrappers.lazygit
    ];
  };

  # 4. Hjem evaluation across sidecar default, autoInclude=true, and wrapper mode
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

  mkHjemEval =
    {
      osThemix ? (
        baseThemeArgs
        // {
          enable = true;
          autoEnable = true;
          targets.antigravity.enable = true;
        }
      ),
      extraModule ? { },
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
      ];
    };

  # Default Hjem: autoInclude = false -> sidecar files only, zero clash with user .source
  hjemDefaultSafe = mkHjemEval {
    extraModule = {
      xdg.config.files."ghostty/config".source = pkgs.writeText "user-ghostty" "window-padding-x = 20\n";
    };
  };

  # Opt-in autoInclude = true with per-target override (btop disabled)
  hjemAutoInclude = mkHjemEval {
    extraModule = {
      themix = {
        hjem.autoInclude = true;
        targets.btop.hjem.autoInclude = false;
      };
      xdg.config.files."ghostty/config".text = ''
        window-padding-x = 20
      '';
    };
  };

  # Wrapper mode inherited from NixOS: Hjem writes NO app dotfiles, keeps toolkit files
  hjemWrapperMode = mkHjemEval {
    osThemix = nixosAutoEval.config.themix;
  };

  assertCheck =
    name: cond: msg:
    if cond then true else throw "themix check '${name}' failed: ${msg}";

  assertions = [
    # Palette, presets, Base16, and color math
    (assertCheck "default-dark-preset" (
      pureDefaultDark.scheme == "carbonfox"
      && pureDefaultDark.isDark
      && pureDefaultDark.raw.background == "0b0b0b"
    ) "default dark preset mismatch")
    (assertCheck "default-light-preset" (
      pureDefaultLight.scheme == "catppuccin-latte"
      && pureDefaultLight.isLight
      && pureDefaultLight.raw.background == "eff1f5"
    ) "default light preset mismatch")
    (assertCheck "tokyo-override" (
      pureTokyoOverride.name == "tokyo-night"
      && pureTokyoOverride.colors.background == "#1a1b26"
      && pureTokyoOverride.colors.accent == "#ff007c"
    ) "scheme override mismatch")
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
    (assertCheck "palette-ansi16" (builtins.length pureTheme.ansi16 == 16) "ansi16 must have 16 colors")
    (assertCheck "palette-rgb" (pureTheme.rgbString.accent == "120, 169, 255") "rgbString mismatch")

    # NixOS autoEnable, service detection, and bug fixes
    (assertCheck "autoEnable-limine-active" (
      nixosAutoEval.config.themix.targets.limine.enable
      && nixosAutoEval.config.boot.loader.limine.style.backdrop == "0b0b0b"
    ) "limine should auto-enable when boot.loader.limine.enable = true")
    (assertCheck "autoEnable-ly-inactive" (
      !nixosAutoEval.config.themix.targets.ly.enable
    ) "ly must not auto-enable when services.displayManager.ly.enable = false")
    (assertCheck "autoEnable-antigravity-optin" (
      !nixosAutoEval.config.themix.targets.antigravity.enable
    ) "antigravity must remain opt-in under autoEnable")
    (assertCheck "autoEnable-explicit-optout" (
      !nixosAutoEval.config.themix.targets.mpv.enable
    ) "explicit targets.mpv.enable = false must beat autoEnable")
    (assertCheck "autoEnable-no-cursor-fonts" (
      !nixosMinimalAutoEval.config.themix.targets.cursor.enable
      && !nixosMinimalAutoEval.config.themix.targets.fonts.enable
      && !nixosMinimalAutoEval.config.themix.targets.limine.enable
    ) "cursor/fonts/limine should stay disabled when unconfigured")
    (assertCheck "spicetify-custom-scheme" (
      nixosAutoEval.config.programs.spicetify.colorScheme == "custom"
      && nixosAutoEval.config.programs.spicetify.customColorScheme.main == "0b0b0b"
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
      nixosHjemModeEval.config.services.displayManager.ly.settings.bg == "0x000b0b0b"
    ) "ly bg mismatch")

    # Wrapper modules exposed regardless of mode & zero-clash merging
    (assertCheck "wrappers-exposed-in-hjem-mode" (
      nixosHjemModeEval.config.themix.wrapperModules ? ghostty
    ) "wrapperModules should be exposed for enabled targets even in hjem mode")
    (assertCheck "wrappers-registered-autoEnable" (lib.all
      (n: nixosAutoEval.config.themix.wrapperModules ? ${n})
      [
        "ghostty"
        "btop"
        "imv"
        "lazygit"
        "niri"
        "yazi"
        "zathura"
      ]
    ) "expected wrapperModules missing")
    (assertCheck "wrapper-ghostty-override" (
      evalGhosttyWrapper.config.settings.background == "#0b0b0b"
      && evalGhosttyWrapper.config.settings.background-opacity == 0.8
      && evalGhosttyWrapper.config.settings.window-padding-x == 20
    ) "ghostty wrapper merge mismatch")
    (assertCheck "wrapper-niri-freeform-no-clash" (
      evalNiriFreeform.config.settings.cursor.xcursor-size == 32
      && evalNiriFreeform.config.settings.layout.background-color == "#0b0b0b"
    ) "niri freeform wrapper clashed with user cursor")
    (assertCheck "wrapper-yazi-leaf-merge" (
      evalYaziWrapper.config.theme.mgr.hovered.bold == false
      && evalYaziWrapper.config.theme.mgr.hovered.bg == "#2a2a2a"
      && evalYaziWrapper.config.theme.mgr.hovered.fg == "#f9fbff"
    ) "yazi wrapper did not preserve sibling keys on override")
    (assertCheck "wrapper-lazygit-merge" (
      evalLazygitWrapper.config.settings.gui.showIcons == true
      && evalLazygitWrapper.config.settings.gui.theme.defaultFgColor == [ "#f2f4f8" ]
    ) "lazygit wrapper merge mismatch")

    # Hjem zero-clash sidecar default vs opt-in autoInclude vs wrapper mode
    (assertCheck "hjem-default-no-main-configs" (lib.all
      (p: !(hjemDefaultSafe.config.xdg.config.files ? ${p}))
      [
        "gtk-3.0/gtk.css"
        "gtk-4.0/gtk.css"
        "btop/btop.conf"
        "zathura/zathurarc"
        "mpv/mpv.conf"
        "niri/config.kdl"
        "lazygit/config.yml"
        "imv/config"
      ]
    ) "hjem.autoInclude=false (default) must not touch main user config files")
    (assertCheck "hjem-default-sidecars" (lib.all (p: hjemDefaultSafe.config.xdg.config.files ? ${p}) [
      "ghostty/themes/themix"
      "ghostty/themix.conf"
      "gtk-3.0/settings.ini"
      "gtk-4.0/settings.ini"
      "gtk-3.0/themix.css"
      "gtk-4.0/themix.css"
      "qt5ct/qt5ct.conf"
      "qt6ct/qt6ct.conf"
      "qt5ct/colors/themix.conf"
      "qt6ct/colors/themix.conf"
      "btop/themes/themix.theme"
      "yazi/theme.toml"
      "zathura/themix"
      "mpv/themix.conf"
      "niri/themix.kdl"
      "lazygit/themix.yml"
      "imv/themix"
    ]) "missing expected sidecar Hjem XDG config files")
    (assertCheck "hjem-cursor-index" (
      hjemDefaultSafe.config.files ? ".icons/default/index.theme"
    ) "cursor index.theme missing in Hjem")
    (assertCheck "hjem-antigravity-namespaced" (
      hjemDefaultSafe.config.files ? ".gemini/config/plugins/themix-carbonfox/themes/carbonfox.json"
    ) "antigravity plugin should be namespaced as themix-<name>")
    (assertCheck "hjem-autoInclude-merge" (
      lib.hasPrefix "config-file = ?themix.conf\nwindow-padding-x = 20"
        hjemAutoInclude.config.xdg.config.files."ghostty/config".text
      && hjemAutoInclude.config.xdg.config.files ? "gtk-3.0/gtk.css"
      && hjemAutoInclude.config.xdg.config.files ? "niri/config.kdl"
      && hjemAutoInclude.config.xdg.config.files ? "lazygit/config.yml"
      && !(hjemAutoInclude.config.xdg.config.files ? "btop/btop.conf")
    ) "hjem autoInclude + per-target override mismatch")
    (assertCheck "hjem-wrapper-mode-skips-apps" (
      !(hjemWrapperMode.config.xdg.config.files ? "ghostty/themix.conf")
      && !(hjemWrapperMode.config.xdg.config.files ? "yazi/theme.toml")
      && !(hjemWrapperMode.config.xdg.config.files ? "niri/themix.kdl")
      && hjemWrapperMode.config.xdg.config.files ? "gtk-3.0/themix.css"
      && hjemWrapperMode.config.xdg.config.files ? "qt5ct/colors/themix.conf"
    ) "defaultAppMode=wrapper should suppress Hjem app files while keeping toolkits")
  ];
in
{
  targets =
    assert lib.all lib.id assertions;
    pkgs.runCommand "themix-check-targets" { } ''
      # Ghostty
      grep -q '^background = #0b0b0b$' ${pureTheme.targets.ghostty.output.themeFile}
      grep -q '^palette = 0=#282828$' ${pureTheme.targets.ghostty.output.themeFile}
      grep -q '^palette = 15=#e4e4e5$' ${pureTheme.targets.ghostty.output.themeFile}
      ! grep -q '^font-family' ${pureTheme.targets.ghostty.output.themeFile}
      grep -q '^font-family = Hasklug Nerd Font$' ${pureTheme.targets.ghostty.output.configFile}
      grep -q '^background-opacity = 0\.42' ${pureTheme.targets.ghostty.output.configFile}

      # GTK & Qt
      grep -q '@define-color window_bg_color #0b0b0b;' ${pureTheme.targets.gtk.output.cssFile}
      grep -q '^gtk-application-prefer-dark-theme=true$' ${pureTheme.targets.gtk.output.settingsFile}
      grep -q '^active_colors=#fff2f4f8,' ${pureTheme.targets.qt.output.colorSchemeFile}

      # Terminal & desktop apps
      grep -q '^theme\[main_bg\]="#0b0b0b"$' ${pureTheme.targets.btop.output.themeFile}
      grep -q 'default-bg "#0b0b0b"' ${pureTheme.targets.zathura.output.themeFile}
      grep -q 'osd-color="#f2f4f8"' ${pureTheme.targets.mpv.output.confFile}
      grep -q 'background=0b0b0b' ${pureTheme.targets.imv.output.configFile}
      grep -q 'fg = "#33b1ff"' ${pureTheme.targets.yazi.output.themeFile}
      grep -q 'activeBorderColor:' ${pureTheme.targets.lazygit.output.configFile}
      grep -q '"background": "#0b0b0b"' ${pureTheme.targets.antigravity.output.themeFile}
      grep -q 'xcursor-theme "Bibata-Modern-Ice"' ${pureTheme.targets.niri.output.kdlFile}
      grep -q 'active-color "#78a9ff"' ${pureTheme.targets.niri.output.kdlFile}
      grep -q 'bg:#0b0b0b' ${pureTheme.targets.fzf.output.optsFile}

      touch $out
    '';
}
