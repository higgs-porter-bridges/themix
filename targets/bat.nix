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
    "bat"
    "enable"
  ];
  supportsAutoInclude = true;
  autoIncludeDescription = ''
    Override `themix.hjem.autoInclude` for bat. When true, prepends
    `--theme="themix"` to `xdg.config.files."bat/config".text`.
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
      c = theme.colors;

      mkScope = name: scope: fg: ''
        <dict>
          <key>name</key><string>${name}</string>
          <key>scope</key><string>${scope}</string>
          <key>settings</key>
          <dict>
            <key>foreground</key><string>${fg}</string>
          </dict>
        </dict>'';

      themeText = ''
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
          <key>name</key><string>${theme.name} (themix)</string>
          <key>settings</key>
          <array>
            <dict>
              <key>settings</key>
              <dict>
                <key>background</key><string>${c.background}</string>
                <key>foreground</key><string>${c.foreground}</string>
                <key>caret</key><string>${c.cursor}</string>
                <key>selection</key><string>${c.selection}</string>
                <key>lineHighlight</key><string>${c.surface}</string>
                <key>gutterForeground</key><string>${c.muted}</string>
              </dict>
            </dict>
            ${mkScope "Comment" "comment, punctuation.definition.comment" c.muted}
            ${mkScope "String" "string" c.green}
            ${mkScope "Constant" "constant.numeric, constant.language, constant.character" c.orange}
            ${mkScope "Keyword" "keyword, storage.type, storage.modifier" c.magenta}
            ${mkScope "Function" "entity.name.function, support.function" c.blue}
            ${mkScope "Type" "entity.name.type, entity.name.class, support.type" c.yellow}
            ${mkScope "Variable" "variable, variable.parameter" c.foreground}
            ${mkScope "Property" "variable.other.property, entity.other.attribute-name" c.cyan}
            ${mkScope "Tag" "entity.name.tag" c.red}
            ${mkScope "Deleted" "markup.deleted" c.red}
            ${mkScope "Inserted" "markup.inserted" c.green}
            ${mkScope "Changed" "markup.changed" c.yellow}
          </array>
        </dict>
        </plist>
      '';

      themeFile = pkgs.writeText "themix-bat.tmTheme" themeText;
      configFile = pkgs.writeText "themix-bat.conf" ''--theme="themix"'' + "\n";

      cacheDir = pkgs.runCommand "themix-bat-cache" { nativeBuildInputs = [ pkgs.bat ]; } ''
        mkdir -p config/themes "$out"
        cp ${themeFile} config/themes/themix.tmTheme
        BAT_CONFIG_DIR="$PWD/config" BAT_CACHE_PATH="$out" bat cache --build
      '';

      wrapperModule = {
        env = {
          BAT_THEME = lib.mkDefault "themix";
          BAT_CACHE_PATH = lib.mkDefault "${cacheDir}";
        };
      };
    in
    {
      output = {
        inherit
          themeText
          themeFile
          configFile
          cacheDir
          wrapperModule
          ;
      };

      inherit wrapperModule;

      nixos =
        lib.optionalAttrs
          (hasOption [
            "programs"
            "bat"
          ])
          (
            lib.mkIf (cfg.mode == "nixos") {
              programs.bat.settings.theme = lib.mkDefault "themix";
              environment.variables.BAT_CACHE_PATH = lib.mkDefault "${cacheDir}";
            }
          );

      hjem = lib.mkIf (cfg.mode == "hjem") {
        xdg.config.files = lib.mkMerge [
          {
            "bat/themes/themix.tmTheme".source = themeFile;
            "bat/themix.conf".source = configFile;
          }
          (lib.mkIf autoInclude {
            "bat/config".text = lib.mkBefore ''--theme="themix"'';
          })
        ];
      };
    };
}
