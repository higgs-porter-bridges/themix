{
  modes = [
    "nixos"
    "none"
  ];
  defaultMode = "nixos";
  requiresFonts = true;

  generate =
    {
      lib,
      theme,
      cfg,
      ...
    }:
    let
      fonts = theme.fonts or { };
      fontEntries = [
        (fonts.monospace or { })
        (fonts.sansSerif or { })
        (fonts.serif or { })
        (fonts.emoji or { })
      ];

      packages = lib.filter (p: p != null) (map (f: f.package or null) fontEntries);

      optList = name: lib.optional (name != null) name;

      defaultFonts =
        lib.optionalAttrs ((fonts.monospace.name or null) != null) {
          monospace = optList fonts.monospace.name;
        }
        // lib.optionalAttrs ((fonts.sansSerif.name or null) != null) {
          sansSerif = optList fonts.sansSerif.name;
        }
        // lib.optionalAttrs ((fonts.serif.name or null) != null) {
          serif = optList fonts.serif.name;
        }
        // lib.optionalAttrs ((fonts.emoji.name or null) != null) {
          emoji = optList fonts.emoji.name;
        };
    in
    {
      output = {
        inherit packages defaultFonts;
      };

      nixos = lib.mkIf (cfg.mode == "nixos") {
        fonts = {
          inherit packages;
          fontconfig.defaultFonts = lib.mapAttrs (_: lib.mkDefault) defaultFonts;
        };
      };

      hjem = { };
    };
}
