{
  self,
  nixpkgs,
  system,
}:

let
  pkgs = nixpkgs.legacyPackages.${system};
  lib = nixpkgs.lib;

  carbonfox = {
    bg0 = "#060606";
    bg1 = "#0b0b0b";
    bg2 = "#252525";
    bg3 = "#353535";
    bg4 = "#535353";
    fg0 = "#f9fbff";
    fg1 = "#f2f4f8";
    fg2 = "#b6b8bb";
    fg3 = "#7b7c7e";
    sel0 = "#2a2a2a";
    black = "#282828";
    red = "#ee5396";
    green = "#25be6a";
    yellow = "#08bdba";
    blue = "#78a9ff";
    magenta = "#be95ff";
    cyan = "#33b1ff";
    white = "#dfdfe0";
    orange = "#3ddbd9";
    pink = "#ff7eb6";
    background = "#0b0b0b";
    foreground = "#f2f4f8";
    surface = "#252525";
    hover = "#353535";
    border = "#535353";
    muted = "#7b7c7e";
    secondary = "#b6b8bb";
    selection = "#2a2a2a";
    accent = "#78a9ff";
  };

  carbonfoxBright = {
    black = "#484848";
    red = "#f16da6";
    green = "#46c880";
    yellow = "#2dc7c4";
    blue = "#8cb6ff";
    magenta = "#c8a5ff";
    cyan = "#52bdff";
    white = "#e4e4e5";
  };

  baseThemeArgs = {
    name = "carbonfox";
    polarity = "dark";
    colors = carbonfox;
    bright = carbonfoxBright;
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

  # 1. Pure library evaluation across all targets
  pureTheme = self.lib.mkTheme ({ inherit pkgs; } // baseThemeArgs);

  # 2. NixOS evaluation WITHOUT Hjem, spicetify-nix, or stashd imported
  #    Verifies external-option guards, native NixOS targets, and wrapperModules.
  nixosEval = nixpkgs.lib.nixosSystem {
    inherit system;
    modules = [
      self.nixosModules.default
      (
        { config, lib, ... }:
        {
          options.local.wrappers = lib.mkOption {
            type = lib.types.attrsOf lib.types.deferredModule;
            default = { };
          };

          config = {
            themix = baseThemeArgs // {
              enable = true;
              targets = {
                console.enable = true;
                cursor.enable = true;
                fonts.enable = true;
                fzf.enable = true;
                limine.enable = true;
                ly.enable = true;
                qt = {
                  enable = true;
                  mode = "nixos";
                };
                # External-module targets stay safe when their upstream modules are absent.
                spicetify.enable = true;
                stashd.enable = true;
                # Wrapper-mode targets populate config.themix.wrapperModules.
                ghostty = {
                  enable = true;
                  mode = "wrapper";
                };
                zathura = {
                  enable = true;
                  mode = "wrapper";
                };
                mpv = {
                  enable = true;
                  mode = "wrapper";
                };
                btop = {
                  enable = true;
                  mode = "wrapper";
                };
                yazi = {
                  enable = true;
                  mode = "wrapper";
                };
                niri = {
                  enable = true;
                  mode = "wrapper";
                };
              };
            };

            local.wrappers = config.themix.wrapperModules;
          };
        }
      )
    ];
  };

  mergedGhosttyWrapper = lib.evalModules {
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
      nixosEval.config.local.wrappers.ghostty
      {
        settings = {
          background-opacity = 0.8;
          window-padding-x = 20;
        };
      }
    ];
  };

  # 3. Hjem evaluation across all Hjem targets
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
    extraModule:
    lib.evalModules {
      class = "hjem";
      specialArgs = {
        inherit pkgs;
        osConfig = {
          themix = baseThemeArgs // {
            enable = true;
            targets = {
              antigravity.enable = true;
              btop = {
                enable = true;
                mode = "hjem";
              };
              fzf = {
                enable = true;
                mode = "hjem";
              };
              ghostty = {
                enable = true;
                mode = "hjem";
              };
              gtk.enable = true;
              imv.enable = true;
              lazygit.enable = true;
              mpv = {
                enable = true;
                mode = "hjem";
              };
              qt = {
                enable = true;
                mode = "hjem";
              };
              yazi = {
                enable = true;
                mode = "hjem";
              };
              zathura = {
                enable = true;
                mode = "hjem";
              };
            };
          };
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

  hjemMerged = mkHjemEval {
    xdg.config.files."ghostty/config".text = ''
      window-padding-x = 20
    '';
  };

  hjemNoAutoInclude = mkHjemEval {
    themix.targets = {
      ghostty.hjem.autoInclude = false;
      gtk.hjem.autoInclude = false;
      btop.hjem.autoInclude = false;
      zathura.hjem.autoInclude = false;
      mpv.hjem.autoInclude = false;
    };
  };

  assertCheck =
    name: cond: msg:
    if cond then true else throw "themix check '${name}' failed: ${msg}";

  assertions = [
    (assertCheck "palette-raw" (pureTheme.raw.background == "0b0b0b") "raw background mismatch")
    (assertCheck "palette-ansi16" (builtins.length pureTheme.ansi16 == 16) "ansi16 must have 16 colors")
    (assertCheck "palette-rgb" (pureTheme.rgbString.accent == "120, 169, 255") "rgbString mismatch")
    (assertCheck "ghostty-palette" (
      builtins.head pureTheme.targets.ghostty.output.settings.palette == "0=#282828"
    ) "ghostty palette[0] mismatch")
    (assertCheck "console-colors" (
      builtins.length nixosEval.config.console.colors == 16
    ) "console.colors must have 16 entries")
    (assertCheck "cursor-env" (
      nixosEval.config.environment.variables.XCURSOR_THEME == "Bibata-Modern-Ice"
    ) "XCURSOR_THEME mismatch")
    (assertCheck "limine-backdrop" (
      nixosEval.config.boot.loader.limine.style.backdrop == "0b0b0b"
    ) "limine backdrop mismatch")
    (assertCheck "ly-bg" (
      nixosEval.config.services.displayManager.ly.settings.bg == "0x000b0b0b"
    ) "ly bg mismatch")
    (assertCheck "qt-platform" (
      nixosEval.config.qt.enable && nixosEval.config.qt.platformTheme == "qt5ct"
    ) "qt platformTheme mismatch")
    (assertCheck "fzf-env"
      (lib.hasInfix "bg:#0b0b0b" nixosEval.config.environment.variables.FZF_DEFAULT_OPTS)
      "FZF_DEFAULT_OPTS missing background"
    )
    (assertCheck "wrappers-registered" (lib.all (n: nixosEval.config.local.wrappers ? ${n}) [
      "ghostty"
      "zathura"
      "mpv"
      "btop"
      "yazi"
      "niri"
    ]) "expected wrapperModules missing from local.wrappers")
    (assertCheck "wrapper-merge-default" (
      mergedGhosttyWrapper.config.settings.background == "#0b0b0b"
    ) "wrapper default background missing")
    (assertCheck "wrapper-user-override" (
      mergedGhosttyWrapper.config.settings.background-opacity == 0.8
    ) "user override did not beat mkDefault")
    (assertCheck "hjem-autoInclude-merge" (lib.hasPrefix
      "config-file = ?themix.conf\nwindow-padding-x = 20"
      hjemMerged.config.xdg.config.files."ghostty/config".text
    ) "hjem autoInclude did not prepend config-file before user text")
    (assertCheck "hjem-no-autoInclude" (lib.all (p: !(hjemNoAutoInclude.config.xdg.config.files ? ${p}))
      [
        "ghostty/config"
        "gtk-3.0/gtk.css"
        "gtk-4.0/gtk.css"
        "btop/btop.conf"
        "zathura/zathurarc"
        "mpv/mpv.conf"
      ]
    ) "autoInclude=false must not create main user config files")
    (assertCheck "hjem-target-files" (lib.all (p: hjemMerged.config.xdg.config.files ? ${p}) [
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
      "lazygit/config.yml"
      "imv/config"
    ]) "missing expected Hjem XDG config files")
    (assertCheck "hjem-antigravity" (
      hjemMerged.config.files ? ".gemini/config/plugins/carbonfox-theme/themes/carbonfox.json"
    ) "antigravity theme file missing")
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

      touch $out
    '';
}
