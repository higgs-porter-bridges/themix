{
  modes = [
    "nixos"
    "none"
  ];
  defaultMode = "nixos";

  generate =
    {
      lib,
      theme,
      cfg,
      ...
    }:
    let
      cursor = theme.cursor or { };
      pkg = cursor.package or null;
      name = cursor.name or null;
      size = cursor.size or null;

      variables =
        lib.optionalAttrs (name != null) {
          XCURSOR_THEME = name;
        }
        // lib.optionalAttrs (size != null) {
          XCURSOR_SIZE = toString size;
        };
    in
    {
      output = {
        package = pkg;
        inherit name size variables;
      };

      nixos = lib.mkIf (cfg.mode == "nixos") {
        environment = {
          systemPackages = lib.optional (pkg != null) pkg;
          variables = lib.mapAttrs (_: lib.mkDefault) variables;
        };
      };

      hjem = { };
    };
}
