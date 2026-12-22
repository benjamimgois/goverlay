# Proposal

## Why

MangoHud Next is a tree-based layout engine (`hud.windows[]`, nested tables, formatted metric cells, progress bars, graphs, RGBA backgrounds, and accent bars) whose expressiveness far exceeds a flat list of toggle switches. In the current 6-tab MangoHud Next UI (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `YAML`), selecting any rich theme disables the toggle tabs with override banners and forces users into manual YAML editing for any layout adjustment.

Replacing those 6 tabs with a visual **WYSIWYG `Designer`** tab (plus a focused **`Settings`** tab) lets users start from any curated preset or theme and freely assemble, rearrange, and style atomic metric chips across sections and windows without writing YAML.

## What Changes

- **BREAKING** Replace the 6-tab MangoHud Next sub-tab layout (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `YAML`) with **2 tabs**: **`Designer`** and **`Settings`**.
- Introduce a hierarchical **Model 2 Designer document** (`Window → Sections → Rows → Chips`) persisted as structured JSON (`mangohud-next-layout.json`) and deterministically compiled to `MangoHud.yml`.
- Build a 3-pane **`Designer` tab**:
  - **Left — Searchable Atomic Chip Palette**: Categorized chips covering all Performance, GPU, CPU & RAM, System/Extras metrics, plus layout widgets (`Frametime Graph`, `Progress Bar`, `Text/Label`, `Icon`, `Horizontal Divider`, `Vertical Separator`, `Spacer`, `Custom Exec`), supporting drag-and-drop and double-click insertion.
  - **Center — WYSIWYG 16:9 Canvas**: Renders windows, side-by-side or stacked sections, accent bars, rows, and chips with realistic mock telemetry; supports dragging chips into rows, between rows, or onto empty canvas (creating a new window), dragging windows, auto-detected display resolution with manual resolution override (`1280×800`, `1920×1080`, `2560×1440`, `3840×2160`, `2560×1080`, or custom `W×H`), and **3×3 quick anchor buttons** (`↖ ↑ ↗ / ← · → / ↙ ↓ ↘`).
  - **Right — Contextual Inspector**: 3-level selection breadcrumb (`Window › Section › Chip`), per-element properties (colors, RGBA background, padding, gaps, accent edges, format prefix, precision, unit, alignment, colspan, separator), reorder controls, and Undo/Redo history.
- Migrate all 5 built-in presets (*Default*, *FPS Only*, *Minimal Horizontal*, *Detailed*, *Multi-Window*) and all 7 bundled themes (`horizontal-clean`, `horizontal-compact-ribbon`, `horizontal-telemetry-deck`, `horizontal-trio-cards`, `vertical-minimal-stack`, `vertical-neon-rail`, `vertical-next-telemetry`) into editable Designer templates (`layout.json`), while preserving YAML-only fallback for external community `theme.yml` packages without `layout.json`.
- Add **`Save as Preset`** in the Designer toolbar to export the user's current layout (`layout.json`, compiled `theme.yml`, `theme.json`, and a rendered canvas `preview.png`) into `<GoverlayConfigDir>/mangohud-next/themes/<slug>/`.
- Add **debounced automatic YAML persistence** (~250–300ms) on Designer and Settings changes so running `mangohud-next` / `pascube` previews hot-reload live without restarting, while respecting `CustomYaml` mode so manual YAML edits are never overwritten.
- Consolidate non-visual `options:` (`output`, `fps_limit`, `font`, `font_size`, `no_display`, `remember_focus`), hardware overrides (`gpu_index`, `cpu_sensor`), `blacklist`, live `Toggle HUD` D-Bus action, and the opt-in **Custom YAML** editor into the **`Settings`** tab.

## Capabilities

### New Capabilities
<!-- None; this evolves the existing MangoHud Next configuration/UI and engine-selector capabilities. -->

### Modified Capabilities
- `mangohud-next-config-and-ui`: Replace the 6-tab toggle UI with the 2-tab WYSIWYG `Designer` + `Settings` architecture, hierarchical `Window → Section → Row → Chip` JSON document model and YAML compiler, searchable atomic chip palette, resolution-aware canvas with 3×3 quick anchors, editable `layout.json` migration for presets/themes, `Save as Preset` user export, debounced automatic YAML persistence, and relocated Custom YAML editor in `Settings`.
- `mangohud-engine-selector`: Update Next mode sub-tab switching to show the 2-tab set (`Designer`, `Settings`) with `Designer` active by default while keeping Classic's 6-tab set unchanged.

## Impact

- **New Pascal Units**: `mangohud_next_designer_model.pas` (JSON model, chip catalog, Undo/Redo, YAML compiler, preset builders), `mangohud_next_designer_canvas.pas` (WYSIWYG canvas renderer, hit-testing, drag-and-drop, resolution/anchor math, PNG thumbnail export).
- **Modified Pascal Units & Project**: `mangohud_next_ui.pas`, `mangohud_next_config.pas`, `mangohud_next_themes.pas`, `mangohud_next_themes_dialog.pas`, `overlayunit.pas`, `sidebar_nav.pas`, `goverlay.lpi`.
- **Bundled Data**: `data/mangohud-next/themes/*/layout.json` added alongside existing `theme.json`, `theme.yml`, and `preview.png` for all 7 bundled themes.
- **Tests**: Updated/new logic tests in `tests/logic/logic_test_cases.pas` and GUI tests in `tests/gui/gui_test_cases.pas`.
