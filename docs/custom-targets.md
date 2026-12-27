# Custom Targets

Using an app themix doesn't support yet? You can register your own target so it automatically follows your active color scheme, fonts, cursor, and polarity — just like the built-in ones.

## Quick Templates

If you only need a single config file with colors filled in, `renderTemplate` replaces simple `{{...}}` placeholders:

```nix
let
  text = inputs.themix.lib.renderTemplate config.themix.resolved ''
    # {{name}} ({{polarity}})
    background = "{{background}}"
    accent_hex = "{{raw.accent}}"
    accent_rgb = "{{rgb.accent}}"
    text_on_accent = "{{on.accent}}"
  '';
in
text
```

You can use:

- `{{name}}` and `{{polarity}}`
- `{{<color>}}` or `{{colors.<color>}}` (like `#7aa2f7`)
- `{{raw.<color>}}` (without `#`, like `7aa2f7`)
- `{{bright.<color>}}` and `{{brightRaw.<color>}}`
- `{{rgb.<color>}}` (like `122, 162, 247`)
- `{{on.<color>}}` and `{{onRaw.<color>}}` (readable text color on top of that background)

For a template stored in a file, use `inputs.themix.lib.renderTemplateFile pkgs "my-app.conf" theme ./my-app.conf.in`.

## Registering a First-Class Target

Use `mkTargetModule` to add a custom target under `themix.targets.<name>`. Once imported, it automatically hooks into NixOS, Hjem (if you use it), and `themix.wrapperModules`.

```nix
{ inputs, ... }:
{
  imports = [
    (inputs.themix.lib.mkTargetModule "my-app" {
      modes = [ "hjem" "none" ];
      defaultMode = "hjem";

      generate = { lib, pkgs, theme, cfg, ... }:
        let
          confFile = inputs.themix.lib.renderTemplateFile
            pkgs
            "my-app.conf"
            theme
            ./my-app.conf.in;
        in
        {
          output.confFile = confFile;
          nixos = { };
          hjem = lib.mkIf (cfg.mode == "hjem") {
            xdg.config.files."my-app/themix.conf".source = confFile;
          };
        };
    })
  ];

  themix.targets.my-app.enable = true;
}
```

### Handy optional fields

When defining your target, you can also set:

- `autoEnable = false;` — keep it opt-in even when `themix.autoEnable = true`.
- `autoEnableIf = [ "services" "myApp" "enable" ];` — only auto-enable when that NixOS option is turned on.
- `isApp = true;` — follow `themix.defaultAppMode`.
- `supportsAutoInclude = true;` — add a per-target `hjem.autoInclude` override option (and use the `autoInclude` argument passed into `generate`).
- `wrapperModule = ...;` — expose a wrapper module at `config.themix.wrapperModules.<name>`.

If you use Hjem standalone (without NixOS), use `inputs.themix.lib.mkHjemTargetModule` instead.

---

[← Delivery Modes](delivery-modes.md) · [Targets Reference →](targets/README.md)
