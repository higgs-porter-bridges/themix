{ lib }:

let
  schemes = import ./schemes.nix;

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

  isValidHex =
    hex:
    builtins.isString hex
    && builtins.match "#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})" hex != null;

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

  hexChars = [
    "0"
    "1"
    "2"
    "3"
    "4"
    "5"
    "6"
    "7"
    "8"
    "9"
    "a"
    "b"
    "c"
    "d"
    "e"
    "f"
  ];

  # Normalize hex strings to canonical lowercase `#rrggbb`.
  # Accepts `#rrggbb`, `rrggbb`, `#rgb`, `rgb`, or 8-digit `#rrggbbaa` (stripping alpha).
  normalizeHex =
    hex:
    let
      raw = lib.toLower (stripHash hex);
      len = builtins.stringLength raw;
      expanded =
        if len == 6 then
          raw
        else if len == 3 then
          let
            r = builtins.substring 0 1 raw;
            g = builtins.substring 1 1 raw;
            b = builtins.substring 2 1 raw;
          in
          "${r}${r}${g}${g}${b}${b}"
        else if len == 8 then
          builtins.substring 0 6 raw
        else
          throw "themix: invalid hex color '${hex}' (expected 3, 6, or 8 hex digits)";
      valid = builtins.match "[0-9a-f]{6}" expanded != null;
    in
    if valid then
      "#${expanded}"
    else
      throw "themix: invalid hex color '${hex}' (contains non-hex characters)";

  ensureHash = normalizeHex;

  hexByte =
    s:
    let
      lower = lib.toLower s;
      hi = hexDigits.${builtins.substring 0 1 lower};
      lo = hexDigits.${builtins.substring 1 1 lower};
    in
    hi * 16 + lo;

  byteToHex =
    n:
    let
      clamped =
        if n < 0 then
          0
        else if n > 255 then
          255
        else
          n;
      hi = clamped / 16;
      lo = clamped - hi * 16;
    in
    "${builtins.elemAt hexChars hi}${builtins.elemAt hexChars lo}";

  hexToRgb =
    hex:
    let
      raw = stripHash (normalizeHex hex);
    in
    {
      r = hexByte (builtins.substring 0 2 raw);
      g = hexByte (builtins.substring 2 2 raw);
      b = hexByte (builtins.substring 4 2 raw);
    };

  rgbToHex =
    {
      r,
      g,
      b,
    }:
    "#${byteToHex r}${byteToHex g}${byteToHex b}";

  hexToRgbString =
    hex:
    let
      c = hexToRgb hex;
    in
    "${toString c.r}, ${toString c.g}, ${toString c.b}";

  roundChannel =
    v:
    let
      floored = builtins.floor (v + 0.5);
    in
    if floored < 0 then
      0
    else if floored > 255 then
      255
    else
      floored;

  # Linear sRGB interpolation between hexA (weight 0.0) and hexB (weight 1.0).
  mixHex =
    hexA: hexB: weight:
    let
      a = hexToRgb hexA;
      b = hexToRgb hexB;
      w =
        if weight < 0.0 then
          0.0
        else if weight > 1.0 then
          1.0
        else
          weight;
      inv = 1.0 - w;
    in
    rgbToHex {
      r = roundChannel (a.r * inv + b.r * w);
      g = roundChannel (a.g * inv + b.g * w);
      b = roundChannel (a.b * inv + b.b * w);
    };

  # Approximate relative luminance (WCAG 2.x, using sRGB quadratic transfer in pure Nix).
  channelLinear =
    v:
    let
      s = v / 255.0;
    in
    if s <= 0.04045 then
      s / 12.92
    else
      let
        x = (s + 0.055) / 1.055;
      in
      x * x;

  luminance =
    hex:
    let
      c = hexToRgb hex;
    in
    0.2126 * (channelLinear c.r) + 0.7152 * (channelLinear c.g) + 0.0722 * (channelLinear c.b);

  contrastRatio =
    hexA: hexB:
    let
      la = luminance hexA;
      lb = luminance hexB;
      hi = if la > lb then la else lb;
      lo = if la > lb then lb else la;
    in
    (hi + 0.05) / (lo + 0.05);

  # Pick whichever candidate foreground (`fgA` or `fgB`) has higher WCAG contrast on `bg`.
  onColor =
    bg: fgA: fgB:
    if contrastRatio bg fgA >= contrastRatio bg fgB then fgA else fgB;

  normalizeColors = lib.mapAttrs (_: normalizeHex);

  # Pure-Nix parser for Base16/Base24 YAML files (e.g. `pkgs.base16-schemes` / tinted-theming).
  # Accepts a path (or string path to a file) or raw YAML text.
  fromBase16Yaml =
    input:
    let
      text =
        if
          builtins.isPath input
          || (builtins.isString input && !(lib.hasInfix "\n" input) && builtins.pathExists input)
        then
          builtins.readFile input
        else
          input;

      lines = lib.splitString "\n" text;

      stripQuotes =
        s:
        let
          trimmed = lib.strings.trim s;
          dq = builtins.match ''"(.*)"'' trimmed;
          sq = builtins.match "'(.*)'" trimmed;
        in
        if dq != null then
          builtins.head dq
        else if sq != null then
          builtins.head sq
        else
          trimmed;

      parseLine =
        acc: line:
        let
          # Match base00..base17 (case-insensitive) with optional leading spaces & trailing comment
          bMatch = builtins.match ''^[[:space:]]*(base[01][0-9a-fA-F])[[:space:]]*:[[:space:]]*["']?(#?[0-9a-fA-F]{3,8})["']?[[:space:]]*(#.*)?$'' line;
          nMatch = builtins.match "^[[:space:]]*(name|scheme)[[:space:]]*:[[:space:]]*(.+)$" line;
          vMatch = builtins.match ''^[[:space:]]*variant[[:space:]]*:[[:space:]]*["']?(dark|light)["']?[[:space:]]*(#.*)?$'' line;
        in
        if bMatch != null then
          acc
          // {
            base16 = acc.base16 // {
              ${lib.toLower (builtins.elemAt bMatch 0)} = normalizeHex (builtins.elemAt bMatch 1);
            };
          }
        else if vMatch != null then
          acc // { polarity = builtins.elemAt vMatch 0; }
        else if nMatch != null && acc.name == null then
          acc // { name = stripQuotes (builtins.elemAt nMatch 1); }
        else
          acc;
    in
    builtins.foldl' parseLine {
      name = null;
      polarity = null;
      base16 = { };
    } lines;

  # Convert a Base16 (base00..base0F) or Base24 (optional base10..base17) attrset
  # into themix `{ colors, bright }`. Keys are matched case-insensitively.
  fromBase16 =
    b16:
    let
      norm = lib.mapAttrs' (k: v: lib.nameValuePair (lib.toLower k) (normalizeHex v)) b16;
      opt = name: key: lib.optionalAttrs (norm ? ${key}) { ${name} = norm.${key}; };
    in
    {
      colors =
        opt "background" "base00"
        // opt "bg1" "base00"
        // opt "bg0" "base10"
        // opt "surface" "base01"
        // opt "bg2" "base01"
        // opt "selection" "base02"
        // opt "sel0" "base02"
        // opt "hover" "base02"
        // opt "border" "base02"
        // opt "muted" "base03"
        // opt "secondary" "base04"
        // opt "foreground" "base05"
        // opt "fg1" "base05"
        // opt "cursor" "base05"
        // opt "fg0" "base07"
        // opt "black" "base00"
        // opt "red" "base08"
        // opt "orange" "base09"
        // opt "yellow" "base0a"
        // opt "green" "base0b"
        // opt "cyan" "base0c"
        // opt "blue" "base0d"
        // opt "accent" "base0d"
        // opt "magenta" "base0e"
        // opt "pink" "base0f"
        // opt "white" "base05";

      bright =
        opt "black" "base03"
        // opt "red" "base12"
        // opt "yellow" "base13"
        // opt "green" "base14"
        // opt "cyan" "base15"
        // opt "blue" "base16"
        // opt "magenta" "base17"
        // opt "white" "base07";
    };

  # Resolve a theme configuration into a canonical, ready-to-consume palette
  # and token set for targets and ad-hoc consumers.
  resolveTheme =
    {
      name ? null,
      scheme ? null,
      polarity ? null,
      base16 ? { },
      base16File ? null,
      colors ? { },
      bright ? { },
      fonts ? { },
      cursor ? { },
      opacity ? { },
    }:
    let
      yamlParsed =
        if base16File != null then
          fromBase16Yaml base16File
        else
          {
            name = null;
            polarity = null;
            base16 = { };
          };

      mergedBase16 = yamlParsed.base16 // base16;
      hasExplicitPalette = colors != { } || mergedBase16 != { };

      defaultSchemeName = if polarity == "light" then "catppuccin-latte" else "carbonfox";

      activeSchemeName =
        if scheme != null then
          if schemes ? ${scheme} then
            scheme
          else
            throw "themix: unknown scheme '${scheme}'. Available schemes: ${lib.concatStringsSep ", " (builtins.attrNames schemes)}"
        else if !hasExplicitPalette then
          defaultSchemeName
        else
          null;

      preset = if activeSchemeName != null then schemes.${activeSchemeName} else null;

      resolvedPolarity =
        if polarity != null then
          polarity
        else if yamlParsed.polarity != null then
          yamlParsed.polarity
        else if preset != null then
          preset.polarity
        else
          "dark";

      isDark = resolvedPolarity == "dark";
      isLight = resolvedPolarity == "light";

      resolvedName =
        if name != null then
          name
        else if yamlParsed.name != null then
          yamlParsed.name
        else if activeSchemeName != null then
          activeSchemeName
        else
          "themix";

      presetColors = if preset != null then normalizeColors (preset.colors or { }) else { };
      presetBright = if preset != null then normalizeColors (preset.bright or { }) else { };

      b16Converted =
        if mergedBase16 != { } then
          fromBase16 mergedBase16
        else
          {
            colors = { };
            bright = { };
          };

      normalizedUserColors = normalizeColors colors;
      normalizedUserBright = normalizeColors bright;

      # Explicit color layers: preset < base16/base16File < user colors.
      explicitColors = presetColors // b16Converted.colors // normalizedUserColors;
      explicitBright = presetBright // b16Converted.bright // normalizedUserBright;

      # Polarity-aware base fallbacks when building a minimal custom palette.
      polarityDefaultBg = if isDark then "#11111b" else "#eff1f5";
      polarityDefaultFg = if isDark then "#cdd6f4" else "#4c4f69";
      polarityFallbackAnsi =
        if isDark then
          {
            black = "#45475a";
            red = "#f38ba8";
            green = "#a6e3a1";
            yellow = "#f9e2af";
            blue = "#89b4fa";
            magenta = "#cba6f7";
            cyan = "#94e2d5";
            white = "#bac2de";
          }
        else
          {
            black = "#5c5f77";
            red = "#d20f39";
            green = "#40a02b";
            yellow = "#df8e1d";
            blue = "#1e66f5";
            magenta = "#8839ef";
            cyan = "#179299";
            white = "#acb0be";
          };

      baseFallbackBg =
        explicitColors.background or explicitColors.bg1 or explicitColors.black or polarityDefaultBg;
      baseFallbackFg =
        explicitColors.foreground or explicitColors.fg1 or explicitColors.white or polarityDefaultFg;

      ansiColorMap = lib.genAttrs ansiNames (c: explicitColors.${c} or polarityFallbackAnsi.${c});

      brightTarget = if isDark then "#ffffff" else "#000000";
      bgExtreme = if isDark then "#000000" else "#ffffff";
      fgExtreme = if isDark then "#ffffff" else "#000000";

      brightColorMap = lib.genAttrs ansiNames (
        c:
        explicitBright.${c} or (
          if c == "black" then
            mixHex baseFallbackBg baseFallbackFg 0.30
          else
            mixHex ansiColorMap.${c} brightTarget 0.16
        )
      );

      derivedAccent = explicitColors.accent or ansiColorMap.blue;

      # Semantic defaults layered beneath explicit colors so even a minimal palette
      # (e.g. just background + foreground + accent) produces high-contrast UI tokens.
      semanticDefaults = {
        bg0 = mixHex baseFallbackBg bgExtreme 0.22;
        bg1 = baseFallbackBg;
        bg2 = mixHex baseFallbackBg baseFallbackFg 0.08;
        bg3 = mixHex baseFallbackBg baseFallbackFg 0.14;
        bg4 = mixHex baseFallbackBg baseFallbackFg 0.24;
        fg0 = mixHex baseFallbackFg fgExtreme 0.18;
        fg1 = baseFallbackFg;
        fg2 = mixHex baseFallbackFg baseFallbackBg 0.22;
        fg3 = mixHex baseFallbackFg baseFallbackBg 0.45;
        sel0 = mixHex baseFallbackBg derivedAccent 0.24;
        background = baseFallbackBg;
        foreground = baseFallbackFg;
        surface = explicitColors.bg2 or (mixHex baseFallbackBg baseFallbackFg 0.08);
        hover = explicitColors.bg3 or (explicitColors.bg2 or (mixHex baseFallbackBg baseFallbackFg 0.14));
        border = explicitColors.bg4 or (mixHex baseFallbackBg baseFallbackFg 0.24);
        muted = explicitColors.fg3 or (mixHex baseFallbackFg baseFallbackBg 0.45);
        secondary = explicitColors.fg2 or (mixHex baseFallbackFg baseFallbackBg 0.22);
        selection = explicitColors.sel0 or (mixHex baseFallbackBg derivedAccent 0.24);
        accent = derivedAccent;
        cursor = baseFallbackFg;
        orange = mixHex ansiColorMap.red ansiColorMap.yellow 0.5;
        pink = mixHex ansiColorMap.red ansiColorMap.magenta 0.45;
      };

      resolvedColors = semanticDefaults // ansiColorMap // explicitColors;
      resolvedRaw = lib.mapAttrs (_: stripHash) resolvedColors;
      resolvedBrightRaw = lib.mapAttrs (_: stripHash) brightColorMap;

      # Contrast-safe foreground color for any background token (picks higher WCAG contrast).
      contrastText = bg: onColor bg resolvedColors.bg0 resolvedColors.fg0;

      onTokens = lib.genAttrs [
        "accent"
        "red"
        "green"
        "yellow"
        "blue"
        "magenta"
        "cyan"
        "orange"
        "pink"
        "selection"
        "surface"
      ] (k: contrastText resolvedColors.${k});

      ansi = map (c: resolvedColors.${c}) ansiNames;
      ansiBright = map (c: brightColorMap.${c}) ansiNames;
      ansi16 = ansi ++ ansiBright;
    in
    {
      name = resolvedName;
      scheme = activeSchemeName;
      polarity = resolvedPolarity;

      inherit
        ansiNames
        ansi
        ansiBright
        ansi16
        contrastText
        fonts
        cursor
        opacity
        isDark
        isLight
        ;

      colors = resolvedColors;
      bright = brightColorMap;
      on = onTokens;

      raw = resolvedRaw;
      brightRaw = resolvedBrightRaw;
      onRaw = lib.mapAttrs (_: stripHash) onTokens;
      ansiRaw = map stripHash ansi;
      ansiBrightRaw = map stripHash ansiBright;
      ansi16Raw = map stripHash ansi16;

      rgb = lib.mapAttrs (_: hexToRgb) resolvedColors;
      rgbString = lib.mapAttrs (_: hexToRgbString) resolvedColors;
    };

  # Pure string template substitution for ad-hoc configs.
  # Supports `{{colors.<k>}}`, `{{raw.<k>}}`, `{{bright.<k>}}`, `{{brightRaw.<k>}}`,
  # `{{rgb.<k>}}`, `{{on.<k>}}`, `{{onRaw.<k>}}`, `{{<k>}}` (shorthand for `colors.<k>`),
  # `{{name}}`, and `{{polarity}}`.
  renderTemplate =
    theme: text:
    let
      prefixPairs =
        prefix: attrs:
        lib.mapAttrsToList (k: v: {
          from = "{{${prefix}${k}}}";
          to = v;
        }) attrs;

      pairs = [
        {
          from = "{{name}}";
          to = theme.name;
        }
        {
          from = "{{polarity}}";
          to = theme.polarity;
        }
      ]
      ++ prefixPairs "colors." theme.colors
      ++ prefixPairs "raw." theme.raw
      ++ prefixPairs "bright." theme.bright
      ++ prefixPairs "brightRaw." theme.brightRaw
      ++ prefixPairs "rgb." theme.rgbString
      ++ prefixPairs "on." (theme.on or { })
      ++ prefixPairs "onRaw." (theme.onRaw or { })
      ++ prefixPairs "" theme.colors;
    in
    builtins.replaceStrings (map (p: p.from) pairs) (map (p: p.to) pairs) text;
in
{
  inherit
    ansiNames
    contrastRatio
    ensureHash
    fromBase16
    fromBase16Yaml
    hexToRgb
    hexToRgbString
    isValidHex
    luminance
    mixHex
    normalizeHex
    onColor
    renderTemplate
    resolveTheme
    rgbToHex
    schemes
    stripHash
    ;
}
