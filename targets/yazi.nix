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
    "yazi"
    "enable"
  ];
  supportsAutoInclude = true;
  autoIncludeDescription = ''
    Override `themix.hjem.autoInclude` for Yazi. When true, writes
    `xdg.config.files."yazi/theme.toml"` selecting the `themix` flavor with `lib.mkDefault`.
    When false, only writes the clash-free flavor at `yazi/flavors/themix.yazi/flavor.toml`.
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

      settings = {
        mgr = {
          cwd = {
            fg = c.cyan;
          };
          hovered = {
            fg = on.selection;
            bg = c.selection;
            bold = true;
          };
          preview_hovered = {
            underline = true;
          };
          find_keyword = {
            fg = c.yellow;
            bold = true;
          };
          find_position = {
            fg = c.magenta;
          };
          marker_copied = {
            fg = c.green;
            bg = c.green;
          };
          marker_cut = {
            fg = c.red;
            bg = c.red;
          };
          marker_marked = {
            fg = c.cyan;
            bg = c.cyan;
          };
          marker_selected = {
            fg = c.accent;
            bg = c.accent;
          };
          count_copied = {
            fg = on.green;
            bg = c.green;
          };
          count_cut = {
            fg = on.red;
            bg = c.red;
          };
          count_selected = {
            fg = on.accent;
            bg = c.accent;
          };
          border_style = {
            fg = c.border;
          };
        };

        tabs = {
          active = {
            fg = on.accent;
            bg = c.accent;
            bold = true;
          };
          inactive = {
            fg = c.secondary;
            bg = c.surface;
          };
        };

        mode = {
          normal_main = {
            fg = on.accent;
            bg = c.accent;
            bold = true;
          };
          normal_alt = {
            fg = c.accent;
            bg = c.surface;
          };
          select_main = {
            fg = on.magenta;
            bg = c.magenta;
            bold = true;
          };
          select_alt = {
            fg = c.magenta;
            bg = c.surface;
          };
          unset_main = {
            fg = on.red;
            bg = c.red;
            bold = true;
          };
          unset_alt = {
            fg = c.red;
            bg = c.surface;
          };
        };

        status = {
          perm_type = {
            fg = c.accent;
          };
          perm_read = {
            fg = c.yellow;
          };
          perm_write = {
            fg = c.red;
          };
          perm_exec = {
            fg = c.green;
          };
          perm_sep = {
            fg = c.muted;
          };
          progress_label = {
            fg = c.fg0;
            bold = true;
          };
          progress_normal = {
            fg = c.accent;
            bg = c.surface;
          };
          progress_error = {
            fg = c.red;
            bg = c.surface;
          };
        };

        input = {
          border = {
            fg = c.accent;
          };
          title = {
            fg = c.fg0;
          };
          value = {
            fg = c.foreground;
          };
          selected = {
            bg = c.selection;
          };
        };

        pick = {
          border = {
            fg = c.accent;
          };
          active = {
            fg = on.selection;
            bg = c.selection;
            bold = true;
          };
          inactive = {
            fg = c.foreground;
          };
        };

        confirm = {
          border = {
            fg = c.accent;
          };
          title = {
            fg = c.accent;
            bold = true;
          };
          body = {
            fg = c.foreground;
          };
          btn_yes = {
            fg = on.accent;
            bg = c.accent;
            bold = true;
          };
          btn_no = {
            fg = c.foreground;
            bg = c.surface;
          };
        };

        which = {
          mask = {
            bg = c.bg0;
          };
          cand = {
            fg = c.cyan;
          };
          rest = {
            fg = c.muted;
          };
          desc = {
            fg = c.foreground;
          };
          separator_style = {
            fg = c.border;
          };
        };

        notify = {
          title_info = {
            fg = c.accent;
          };
          title_warn = {
            fg = c.yellow;
          };
          title_error = {
            fg = c.red;
          };
        };

        help = {
          on = {
            fg = c.cyan;
          };
          run = {
            fg = c.magenta;
          };
          desc = {
            fg = c.foreground;
          };
          hovered = {
            fg = on.selection;
            bg = c.selection;
            bold = true;
          };
          footer = {
            fg = c.secondary;
            bg = c.surface;
          };
        };
      };

      flavorFile = tomlFmt.generate "themix-yazi-flavor.toml" settings;
      themeFile = flavorFile;
      flavorSelectorFile = tomlFmt.generate "themix-yazi-theme.toml" {
        flavor = {
          dark = "themix";
          light = "themix";
        };
      };

      wrapperModule = {
        theme = lib.mapAttrsRecursive (_: lib.mkDefault) settings;
      };
    in
    {
      output = {
        inherit
          settings
          flavorFile
          themeFile
          flavorSelectorFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos =
        lib.optionalAttrs
          (hasOption [
            "programs"
            "yazi"
          ])
          (
            lib.mkIf (cfg.mode == "nixos") {
              programs.yazi.settings.theme = lib.mapAttrsRecursive (_: lib.mkDefault) settings;
            }
          );

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "yazi/flavors/themix.yazi/flavor.toml".source = flavorFile;
          }
          (lib.mkIf autoInclude {
            "yazi/theme.toml".source = lib.mkDefault flavorSelectorFile;
          })
        ];
      };
    };
}
