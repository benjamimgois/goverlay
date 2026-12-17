# Proposal

## Why

MangoHud Next supports rich, deeply customized `hud:` YAML layouts (nested tables, per-cell padding and background colors, mixed font sizes, and custom format strings) that go far beyond what GOverlay's toggle-based UI tabs can express. Adding a scalable, drop-in **Themes** system on the `Presets` tab lets users browse and apply community-contributed or local HUD layouts with visual previews while preserving each user's personal `options:` (FPS limit, blacklist, output mode, font, CPU sensor).

## What Changes

- Add a **Themes** section to the MangoHud Next `Presets` tab (wrapped in a `TScrollBox` to prevent clipping on smaller displays), featuring up to 3 wide preview cards (`~262×140`) and a `Browse All (N) →` action.
- Add a Master-Detail **Theme Gallery** modal dialog with text search, category filter pills (`All`, `Horizontal`, `Vertical`, `Minimal`, `User`), a large aspect-fit preview viewport, metadata display, and **Apply Theme**, **Edit in YAML**, and **Open User Themes Folder** actions.
- Introduce drop-in theme folder discovery across built-in (`data/mangohud-next/themes/<id>/`) and user-local (`<GoverlayConfigDir>/mangohud-next/themes/<id>/`) directories, with each folder containing `theme.yml`, `theme.json`, and `preview.png`.
- Extend `TMangoHudNextConfig` with `ActiveTheme` persistence and **Theme Mode** YAML composition: `options:` remains user-managed while the `hud:` section is extracted defensively from the selected theme's `theme.yml` (stripping any accidental `options:` block).
- Show a discreet info banner across the `Visual`, `Performance`, `Metrics`, and `Extras` tabs when a theme is active, keeping all controls enabled so `options:` edits continue to apply immediately.
- Bundle the first built-in theme, `horizontal-clean` (`data/mangohud-next/themes/horizontal-clean/`), adapted to use dynamic `[GPU, 0, NAME]`.
- Defer in-app theme import, "Save current YAML as Theme", and online/GitHub theme downloading to a future iteration.

## Capabilities

### New Capabilities
<!-- None; this extends the existing MangoHud Next configuration and UI capability. -->

### Modified Capabilities
- `mangohud-next-config-and-ui`: Add drop-in theme discovery, `ActiveTheme` persistence with `options:`/`hud:` composition, the `Presets` Themes strip, the Master-Detail Theme Gallery dialog, Theme Mode status banner on managed tabs, and the bundled `horizontal-clean` theme.

## Impact

- **Pascal / LCL UI & Config**: `mangohud_next_config.pas`, `mangohud_next_ui.pas`, `configmanager.pas`, `constants.pas`, plus new units `mangohud_next_themes.pas` and `mangohud_next_themes_dialog.pas` (registered in `goverlay.lpi`).
- **Data & Packaging**: New `data/mangohud-next/themes/horizontal-clean/` assets (`theme.json`, `theme.yml`, `preview.png`) and `Makefile` `install` target update.
- **Tests**: New unit/logic tests in `tests/logic/logic_test_cases.pas` and GUI tests in `tests/gui/gui_test_cases.pas`.
