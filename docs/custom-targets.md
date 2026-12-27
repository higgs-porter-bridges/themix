# Custom Targets

## Templates

`renderTemplate` substitutes `{{...}}` tokens from `config.themix.resolved`:

```nix
inputs.themix.lib.renderTemplate config.themix.resolved ''
  # {{name}} ({{polarity}})
  background = "{{background}}"
  accent_hex = "{{raw.accent}}"
  accent_rgb = "{{rgb.accent}}"
  text_on_accent = "{{on.accent}}"
''
```

Supported placeholders:

- `{{name}}`, `{{polarity}}`
- `{{<color>}}`, `{{colors.<color>}}` (`#rrggbb`)
- `{{raw.<color>}}` (`rrggbb`)
- `{{bright.<color>}}`, `{{brightRaw.<color>}}`
- `{{rgb.<color>}}` (`r, g, b`)
- `{{on.<color>}}`, `{{onRaw.<color>}}` (contrasting foreground for that color)

To render a file into a Nix store derivation, use `inputs.themix.lib.renderTemplateFile pkgs "my-app.conf" theme ./my-app.conf.in`.

## Registering a target module

`mkTargetModule` registers a custom target under `themix.targets.<name>` and wires NixOS, Hjem, and `wrapperModules`:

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

Optional target attributes:

- `autoEnable = false;` - keep opt-in even when `themix.autoEnable = true`.
- `autoEnableIf = [ "services" "myApp" "enable" ];` - auto-enable only when that NixOS option is true.
- `isApp = true;` - follow `themix.defaultAppMode`.
- `supportsAutoInclude = true;` - add `themix.targets.<name>.hjem.autoInclude` and pass resolved `autoInclude` into `generate`.
- `wrapperModule = ...;` - expose at `config.themix.wrapperModules.<name>`.

For standalone Hjem, use `inputs.themix.lib.mkHjemTargetModule`.
