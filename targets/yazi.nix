{
  modes = [
    "hjem"
    "wrapper"
    "none"
  ];
  defaultMode = "hjem";

  generate =
    {
      lib,
      pkgs,
      theme,
      cfg,
      ...
    }:
    let
      tomlFmt = pkgs.formats.toml { };
      c = theme.colors;

      settings = {
        mgr = {
          cwd = {
            fg = c.cyan;
          };
          hovered = {
            fg = c.fg0;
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
            fg = c.bg0;
            bg = c.green;
          };
          count_cut = {
            fg = c.bg0;
            bg = c.red;
          };
          count_selected = {
            fg = c.bg0;
            bg = c.accent;
          };
          border_style = {
            fg = c.border;
          };
        };

        tabs = {
          active = {
            fg = c.bg0;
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
            fg = c.bg0;
            bg = c.accent;
            bold = true;
          };
          normal_alt = {
            fg = c.accent;
            bg = c.surface;
          };
          select_main = {
            fg = c.bg0;
            bg = c.magenta;
            bold = true;
          };
          select_alt = {
            fg = c.magenta;
            bg = c.surface;
          };
          unset_main = {
            fg = c.bg0;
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
            fg = c.fg0;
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
            fg = c.bg0;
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
            fg = c.fg0;
            bg = c.selection;
            bold = true;
          };
          footer = {
            fg = c.secondary;
            bg = c.surface;
          };
        };
      };

      themeFile = tomlFmt.generate "themix-yazi-theme.toml" settings;

      wrapperModule = {
        theme = lib.mapAttrs (_: section: lib.mapAttrs (_: lib.mkDefault) section) settings;
      };
    in
    {
      output = {
        inherit
          settings
          themeFile
          wrapperModule
          ;
      };

      wrapperModule = if cfg.mode == "wrapper" then wrapperModule else null;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files."yazi/theme.toml" = {
          generator = tomlFmt.generate "yazi-theme.toml";
          value = lib.mapAttrs (_: section: lib.mapAttrs (_: lib.mkDefault) section) settings;
        };
      };
    };
}
