# Antigravity

Generates a UI and syntax theme plugin for Google Antigravity.

- **Target:** `themix.targets.antigravity`
- **Modes:** `hjem` (default), `none`
- **Auto-enable:** disabled (opt-in via `themix.targets.antigravity.enable = true`)

## What it sets

Generates a plugin manifest (`plugin.json`) and theme definition (`themes/<name>.json`) mapping `themix` polarity, UI seeds (`background`, `foreground`, `primary`, `sidebar`, `card`, borders, status colors), and syntax highlighting tokens.

## Modes

- **Hjem (`hjem`):** copies `~/.gemini/config/plugins/themix-<name>/plugin.json` and `~/.gemini/config/plugins/themix-<name>/themes/<name>.json` (`0644`).
- **Output:** `config.themix.targets.antigravity.output.{pluginId,pluginManifest,themeData,pluginFile,themeFile}`.
