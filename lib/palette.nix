{ lib }:

let
  ansiNames = [
    "black"
    "red"
    "green"
    "yellow"
    "blue"
    "magenta"
    "cyan"
    "white"
  ];

  stripHash = lib.removePrefix "#";

  ensureHash = hex: "#${stripHash hex}";

  hexDigits = {
    "0" = 0;
    "1" = 1;
    "2" = 2;
    "3" = 3;
    "4" = 4;
    "5" = 5;
    "6" = 6;
    "7" = 7;
    "8" = 8;
    "9" = 9;
    "a" = 10;
    "b" = 11;
    "c" = 12;
    "d" = 13;
    "e" = 14;
    "f" = 15;
  };

  hexByte =
    s:
    let
      lower = lib.toLower s;
      hi = hexDigits.${builtins.substring 0 1 lower};
      lo = hexDigits.${builtins.substring 1 1 lower};
    in
    hi * 16 + lo;

  hexToRgb =
    hex:
    let
      raw = stripHash hex;
    in
    {
      r = hexByte (builtins.substring 0 2 raw);
      g = hexByte (builtins.substring 2 2 raw);
      b = hexByte (builtins.substring 4 2 raw);
    };

  hexToRgbString =
    hex:
    let
      c = hexToRgb hex;
    in
    "${toString c.r}, ${toString c.g}, ${toString c.b}";

  normalizeColors = lib.mapAttrs (_: ensureHash);

  # Resolve a theme configuration into a canonical, ready-to-consume palette
  # and token set for targets and ad-hoc consumers.
  resolveTheme =
    {
      name ? "themix",
      polarity ? "dark",
      colors ? { },
      bright ? { },
      fonts ? { },
      cursor ? { },
      opacity ? { },
    }:
    let
      normalizedInput = normalizeColors colors;
      normalizedBrightInput = normalizeColors bright;

      # Ensure all 8 ANSI normal colors exist (falling back to foreground/background if omitted).
      baseFallbackBg =
        normalizedInput.background or normalizedInput.bg1 or normalizedInput.black or "#000000";
      baseFallbackFg =
        normalizedInput.foreground or normalizedInput.fg1 or normalizedInput.white or "#ffffff";

      ansiColorMap = lib.genAttrs ansiNames (
        c: normalizedInput.${c} or (if c == "black" then baseFallbackBg else baseFallbackFg)
      );

      brightColorMap = lib.genAttrs ansiNames (c: normalizedBrightInput.${c} or ansiColorMap.${c});

      # Semantic defaults layered beneath user-supplied colors (user keys always win).
      semanticDefaults = {
        bg0 = baseFallbackBg;
        fg0 = baseFallbackFg;
        background = baseFallbackBg;
        foreground = baseFallbackFg;
        surface = normalizedInput.bg2 or baseFallbackBg;
        hover = normalizedInput.bg3 or (normalizedInput.bg2 or baseFallbackBg);
        border = normalizedInput.bg4 or brightColorMap.black;
        muted = normalizedInput.fg3 or brightColorMap.black;
        secondary = normalizedInput.fg2 or baseFallbackFg;
        selection = normalizedInput.sel0 or (normalizedInput.bg2 or brightColorMap.black);
        accent = ansiColorMap.blue;
        cursor = baseFallbackFg;
        orange = ansiColorMap.yellow;
        pink = ansiColorMap.magenta;
      };

      resolvedColors = semanticDefaults // ansiColorMap // normalizedInput;
      resolvedRaw = lib.mapAttrs (_: stripHash) resolvedColors;
      resolvedBrightRaw = lib.mapAttrs (_: stripHash) brightColorMap;

      ansi = map (c: resolvedColors.${c}) ansiNames;
      ansiBright = map (c: brightColorMap.${c}) ansiNames;
      ansi16 = ansi ++ ansiBright;
    in
    {
      inherit
        name
        polarity
        ansiNames
        ansi
        ansiBright
        ansi16
        fonts
        cursor
        opacity
        ;

      isDark = polarity == "dark";
      isLight = polarity == "light";

      colors = resolvedColors;
      bright = brightColorMap;

      raw = resolvedRaw;
      brightRaw = resolvedBrightRaw;
      ansiRaw = map stripHash ansi;
      ansiBrightRaw = map stripHash ansiBright;
      ansi16Raw = map stripHash ansi16;

      rgb = lib.mapAttrs (_: hexToRgb) resolvedColors;
      rgbString = lib.mapAttrs (_: hexToRgbString) resolvedColors;
    };
in
{
  inherit
    ansiNames
    ensureHash
    hexToRgb
    hexToRgbString
    resolveTheme
    stripHash
    ;
}
