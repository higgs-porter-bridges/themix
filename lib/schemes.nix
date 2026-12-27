{
  carbonfox = {
    polarity = "dark";
    source = "pkgs.vimPlugins.nightfox-nvim.src (extra/carbonfox/base16.yaml)";
    load =
      { pkgs, paletteLib }:
      let
        parsed = paletteLib.fromBase16Yaml "${pkgs.vimPlugins.nightfox-nvim.src}/extra/carbonfox/base16.yaml";
      in
      {
        polarity = "dark";
        inherit (paletteLib.fromBase16 parsed.base16) colors bright;
      };
  };

  tokyo-night = {
    polarity = "dark";
    source = "pkgs.vimPlugins.tokyonight-nvim.src (extras/kitty/tokyonight_night.conf)";
    load =
      { pkgs, paletteLib }:
      paletteLib.fromKittyTheme "${pkgs.vimPlugins.tokyonight-nvim.src}/extras/kitty/tokyonight_night.conf";
  };

  catppuccin-mocha = {
    polarity = "dark";
    source = "pkgs.catppuccin (palette/palette.json)";
    load =
      { pkgs, paletteLib }:
      paletteLib.fromCatppuccinPalette "${pkgs.catppuccin}/palette/palette.json" "mocha";
  };

  catppuccin-latte = {
    polarity = "light";
    source = "pkgs.catppuccin (palette/palette.json)";
    load =
      { pkgs, paletteLib }:
      paletteLib.fromCatppuccinPalette "${pkgs.catppuccin}/palette/palette.json" "latte";
  };

  gruvbox-dark = {
    polarity = "dark";
    source = "pkgs.base24-schemes (share/themes/gruvbox-dark.yaml)";
    load =
      { pkgs, paletteLib }:
      let
        parsed = paletteLib.fromBase16Yaml "${pkgs.base24-schemes}/share/themes/gruvbox-dark.yaml";
      in
      {
        polarity = parsed.polarity or "dark";
        inherit (paletteLib.fromBase16 parsed.base16) colors bright;
      };
  };

  nord = {
    polarity = "dark";
    source = "pkgs.base16-schemes (share/themes/nord.yaml)";
    load =
      { pkgs, paletteLib }:
      let
        parsed = paletteLib.fromBase16Yaml "${pkgs.base16-schemes}/share/themes/nord.yaml";
      in
      {
        polarity = parsed.polarity or "dark";
        inherit (paletteLib.fromBase16 parsed.base16) colors bright;
      };
  };

  rose-pine = {
    polarity = "dark";
    source = "pkgs.base16-schemes (share/themes/rose-pine.yaml)";
    load =
      { pkgs, paletteLib }:
      let
        parsed = paletteLib.fromBase16Yaml "${pkgs.base16-schemes}/share/themes/rose-pine.yaml";
      in
      {
        polarity = parsed.polarity or "dark";
        inherit (paletteLib.fromBase16 parsed.base16) colors bright;
      };
  };
}
