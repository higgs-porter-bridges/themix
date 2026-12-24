{
  modes = [
    "hjem"
    "wrapper"
    "none"
  ];
  defaultMode = "hjem";
  isApp = true;

  options =
    {
      lib,
      defaults ? { },
    }:
    let
      defaultHjem = defaults.hjem or { };
    in
    {
      applyColors = lib.mkOption {
        type = lib.types.bool;
        default = defaults.applyColors or true;
        description = "Apply palette colors to Niri's focus-ring, border, layout background, and overview backdrop.";
      };

      hjem = {
        autoInclude = lib.mkOption {
          type = lib.types.nullOr lib.types.bool;
          default = defaultHjem.autoInclude or null;
          description = ''
            Override `themix.hjem.autoInclude` for Niri. When true, prepends
            `include "themix.kdl"` to `xdg.config.files."niri/config.kdl".text`.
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
      hjemAutoInclude ? false,
      ...
    }:
    let
      c = theme.colors;
      cursor = theme.cursor or { };
      applyColors = cfg.applyColors or true;
      cfgAutoInclude = (cfg.hjem or { }).autoInclude or null;
      autoInclude = if cfgAutoInclude != null then cfgAutoInclude else hjemAutoInclude;

      hasCursor = (cursor.name or null) != null || (cursor.size or null) != null;

      cursorSettings =
        lib.optionalAttrs ((cursor.name or null) != null) {
          xcursor-theme = cursor.name;
        }
        // lib.optionalAttrs ((cursor.size or null) != null) {
          xcursor-size = cursor.size;
        };

      layoutSettings = {
        background-color = c.background;
        focus-ring = {
          active-color = c.accent;
          inactive-color = c.border;
          urgent-color = c.red;
        };
        border = {
          active-color = c.accent;
          inactive-color = c.border;
          urgent-color = c.red;
        };
      };

      overviewSettings = {
        backdrop-color = c.bg0;
      };

      settings =
        lib.optionalAttrs hasCursor {
          cursor = cursorSettings;
        }
        // lib.optionalAttrs applyColors {
          layout = layoutSettings;
          overview = overviewSettings;
        };

      cursorKdl = lib.optionalString hasCursor ''
        cursor {
        ${lib.optionalString ((cursor.name or null) != null) ''xcursor-theme "${cursor.name}"''}
        ${lib.optionalString ((cursor.size or null) != null) "  xcursor-size ${toString cursor.size}"}
        }
      '';

      colorsKdl = lib.optionalString applyColors ''
        layout {
          background-color "${c.background}"
          focus-ring {
            active-color "${c.accent}"
            inactive-color "${c.border}"
            urgent-color "${c.red}"
          }
          border {
            active-color "${c.accent}"
            inactive-color "${c.border}"
            urgent-color "${c.red}"
          }
        }
        overview {
          backdrop-color "${c.bg0}"
        }
      '';

      kdlText = lib.concatStringsSep "\n" (
        lib.filter (s: s != "") [
          cursorKdl
          colorsKdl
        ]
      );

      kdlFile = pkgs.writeText "themix-niri.kdl" kdlText;

      # `lassulus/wrappers`'s niri module uses `submodule { freeformType = lib.types.attrs; }`,
      # which merges via `//` without unwrapping `lib.mkDefault` inside freeform attrs.
      # Keeping plain attrs avoids leaking `{ _type = "override"; }` into generated KDL;
      # import `themix.wrapperModules.niri` before user overrides so user attrs win cleanly.
      wrapperModule = if settings != { } then { inherit settings; } else null;
    in
    {
      output = {
        cursor = cursorSettings;
        inherit
          settings
          kdlText
          kdlFile
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos = { };

      hjem = lib.mkIf (cfg.mode == "hjem" && settings != { }) {
        xdg.config.files = lib.mkMerge [
          {
            "niri/themix.kdl".source = kdlFile;
          }
          (lib.mkIf autoInclude {
            "niri/config.kdl".text = lib.mkBefore ''include "themix.kdl"'';
          })
        ];
      };
    };
}
