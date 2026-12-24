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

  # 1. Pure library evaluation
  pureTheme = self.lib.mkTheme {
    inherit pkgs;
    name = "carbonfox";
    polarity = "dark";
    colors = carbonfox;
    bright = carbonfoxBright;
    fonts.monospace = {
      name = "Hasklug Nerd Font";
      size = 11;
    };
    opacity.terminal = 0.42;
  };

  # 2. NixOS evaluation WITHOUT Hjem (wrapper mode + local.wrappers one-liner)
  nixosWrapperEval = nixpkgs.lib.nixosSystem {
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
            themix = {
              enable = true;
              name = "carbonfox";
              polarity = "dark";
              colors = carbonfox;
              bright = carbonfoxBright;
              fonts.monospace = {
                name = "Hasklug Nerd Font";
                size = 11;
              };
              opacity.terminal = 0.42;
              targets.ghostty = {
                enable = true;
                mode = "wrapper";
              };
            };

            local.wrappers = config.themix.wrapperModules;
          };
        }
      )
    ];
  };

  # Evaluate the merged wrapperModule with a user override (like ghostty.nix)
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
      nixosWrapperEval.config.local.wrappers.ghostty
      {
        settings = {
          background-opacity = 0.8;
          window-padding-x = 20;
        };
      }
    ];
  };

  # 3. Hjem evaluation (both autoInclude = true with existing .text, and autoInclude = false)
  mkHjemEval =
    extraModule:
    lib.evalModules {
      class = "hjem";
      specialArgs = {
        inherit pkgs;
        osConfig = {
          themix = {
            enable = true;
            name = "carbonfox";
            polarity = "dark";
            colors = carbonfox;
            bright = carbonfoxBright;
            fonts.monospace = {
              name = "Hasklug Nerd Font";
              size = 11;
            };
            opacity.terminal = 0.42;
            targets.ghostty = {
              enable = true;
              mode = "hjem";
            };
          };
        };
      };
      modules = [
        (
          { lib, ... }:
          {
            _class = "hjem";
            options.xdg.config.files = lib.mkOption {
              type = lib.types.attrsOf (
                lib.types.submodule {
                  options = {
                    source = lib.mkOption {
                      type = lib.types.nullOr lib.types.path;
                      default = null;
                    };
                    text = lib.mkOption {
                      type = lib.types.nullOr lib.types.lines;
                      default = null;
                    };
                  };
                }
              );
              default = { };
            };
          }
        )
        self.hjemModules.default
        extraModule
      ];
    };

  hjemMergedText = mkHjemEval {
    xdg.config.files."ghostty/config".text = ''
      window-padding-x = 20
    '';
  };

  hjemNoAutoInclude = mkHjemEval {
    themix.targets.ghostty.hjem.autoInclude = false;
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
    (assertCheck "wrapper-merge-default" (
      mergedGhosttyWrapper.config.settings.background == "#0b0b0b"
    ) "wrapper default background missing")
    (assertCheck "wrapper-user-override" (
      mergedGhosttyWrapper.config.settings.background-opacity == 0.8
    ) "user override did not beat mkDefault")
    (assertCheck "wrapper-user-extra" (
      mergedGhosttyWrapper.config.settings.window-padding-x == 20
    ) "user extra setting missing")
    (assertCheck "hjem-autoInclude-merge" (lib.hasPrefix
      "config-file = ?themix.conf\nwindow-padding-x = 20"
      hjemMergedText.config.xdg.config.files."ghostty/config".text
    ) "hjem autoInclude did not prepend config-file before user text")
    (assertCheck "hjem-no-autoInclude" (
      !(hjemNoAutoInclude.config.xdg.config.files ? "ghostty/config")
    ) "ghostty/config must not be created when autoInclude = false")
    (assertCheck "hjem-theme-file" (
      hjemNoAutoInclude.config.xdg.config.files ? "ghostty/themes/themix"
    ) "ghostty/themes/themix missing")
  ];
in
{
  ghostty-files =
    assert lib.all lib.id assertions;
    pkgs.runCommand "themix-check-ghostty" { } ''
      grep -q '^background = #0b0b0b$' ${pureTheme.targets.ghostty.output.themeFile}
      grep -q '^palette = 0=#282828$' ${pureTheme.targets.ghostty.output.themeFile}
      grep -q '^palette = 15=#e4e4e5$' ${pureTheme.targets.ghostty.output.themeFile}
      ! grep -q '^font-family' ${pureTheme.targets.ghostty.output.themeFile}

      grep -q '^background = #0b0b0b$' ${pureTheme.targets.ghostty.output.configFile}
      grep -q '^font-family = Hasklug Nerd Font$' ${pureTheme.targets.ghostty.output.configFile}
      grep -q '^font-size = 11$' ${pureTheme.targets.ghostty.output.configFile}
      grep -q '^background-opacity = 0\.42' ${pureTheme.targets.ghostty.output.configFile}

      touch $out
    '';
}
