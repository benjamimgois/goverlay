# Proposal

## Why

On the MangoHud Next `Presets` tab, when no YAML theme is active (`ActiveTheme = ''`), the `Themes` card collapses to a text-only empty state ("No YAML theme active") with no preview or creator attribution, causing visual inconsistency compared to when a YAML theme is active. Treating the default Builder Mode state as the built-in **Stock** theme (with a real preview and original creator credits) keeps the UI concise and visually consistent in both the `Presets` tab and the `Browse All` gallery.

Additionally, MangoHud Next's `Color Theme` presets (`Next Stock`, `Goverlay`, `Simple White`, `Old Afterburner`) currently diverge from Classic's palettes—lacking dynamic GPU/CPU vendor detection in `Goverlay`, using non-pure white in `Simple White`, and substituting orange/yellow for fuchsia in `Old Afterburner`—and `GenerateYaml` does not propagate `TextColor` to metric `{value: ...}`, `{format: ...}`, and `{exec: ...}` cells, leaving HUD numbers white regardless of theme or manual text color selection.

## What Changes

- Represent Builder Mode (`ActiveTheme = ''`, `CustomYaml = False`) as a virtual built-in **Stock** theme in both the `Presets` active-theme card and the `Browse All` Theme Gallery modal (pinned at the top of the list), with a real captured preview (`data/mangohud-next/stock-preview.png`) and original creator attribution (`flightlessmango (MangoHud)`).
- Keep **Stock** strictly in Builder Mode so `Layouts`, `Color Theme`, and `Visual / Performance / Metrics / Extras` remain active with no override banner and no `Clear` button on Stock. Applying `Stock` in the gallery clears `ActiveTheme` back to Builder Mode; clicking `Edit in YAML` on `Stock` writes the current Builder Mode YAML, enables `CustomYaml`, and switches to the `YAML` tab. Update the `Browse All (N) →` count to include `Stock`.
- Align `TMangoHudNextConfig.ApplyColorTheme` palettes with Classic (`overlayunit.pas` / `constants.pas`):
  - **Next Stock**: GPU `#2E9762`, CPU `#2E97CB`, VRAM `#AD64C1`, RAM `#C26693`, Engine `#EB5B5B`, Text `#FFFFFF`.
  - **Goverlay**: dynamic hardware vendor detection — GPU & VRAM via `DetectGPUVendor` (`gpuAMD` → `#F1003B`, `gpuNVIDIA` → `#75B800`, `gpuIntel` → `#01C6FE` cyan, unknown fallback `#30BEF0`); CPU & RAM via `/proc/cpuinfo` `vendor_id` (`AuthenticAMD` → `#FA8000`, `GenuineIntel` → `#0055FF`, unknown fallback `#30BEF0`); Engine & Text `#C0C0C0` (`clSilver`).
  - **Simple White**: all `#FFFFFF` (GPU, CPU, VRAM, RAM, Engine, Text).
  - **Old Afterburner**: all `#FF00FF` (`clFuchsia`: GPU, CPU, VRAM, RAM, Engine, Text).
- Propagate `TextColor` (`TxtCol`) in `TMangoHudNextConfig.GenerateYaml` to `{value: ...}`, `{format: ...}`, and `{exec: ...}` cells so metric values reflect the active color theme and manual `TextColor` setting. Keep `{graph: FRAMETIMES, colspan: 3}` without a `color:` key because upstream `mangohud-server` `GraphCell` does not currently implement `color:`.

## Capabilities

### New Capabilities
<!-- None; this extends the existing MangoHud Next configuration and UI capability. -->

### Modified Capabilities
- `mangohud-next-config-and-ui`: Display the virtual built-in `Stock` theme with real preview and creator metadata in the `Presets` card and `Browse All` gallery, align all four `Color Theme` palettes with Classic (including GPU/CPU hardware vendor detection for `Goverlay`), and propagate `TextColor` to metric value/format/exec cells in compiled YAML.

## Impact

- **Pascal / LCL UI & Config**: `mangohud_next_themes.pas`, `mangohud_next_themes_dialog.pas`, `mangohud_next_ui.pas`, `mangohud_next_config.pas`.
- **Data & Packaging**: New `data/mangohud-next/stock-preview.png` asset (already installed recursively by `Makefile` via `cp -r data/mangohud-next/*`).
- **Tests**: New unit/logic tests in `tests/logic/logic_test_cases.pas` and GUI tests in `tests/gui/gui_test_cases.pas`.
