# Tasks

## 1. Designer Data Model, Chip Catalog & YAML Compiler

- [x] 1.1 Create `mangohud_next_designer_model.pas` defining `TMhDesignerDoc`, `TMhWindow`, `TMhSection`, `TMhRow`, `TMhChip`, JSON serialization/deserialization (`fpjson`/`jsonparser`), and `TMhUndoStack` (50-step snapshot undo/redo), and add logic tests verifying JSON round-trip and undo/redo state restoration.
- [x] 1.2 Implement `TMhChipCatalog` in `mangohud_next_designer_model.pas` covering all Performance, GPU, CPU & RAM, System/Extras metrics and Widgets (`graph`, `progress`, `text`, `icon`, `divider`, `spacer`, `exec`), with search filtering, and verify all catalog entries compile to valid `mangohud-next` YAML keys in logic tests.
- [x] 1.3 Implement `TMhDesignerDoc.CompileHudYaml` (supporting multi-window, horizontal/vertical sections, accent bars, section/row backgrounds, `progress`, `graph`, `format`, `align`, `colspan`, `truncate`, `value_reserve`, and right separators) and `BuildPresetDoc` for the 5 built-in presets (*Default*, *FPS Only*, *Minimal Horizontal*, *Detailed*, *Multi-Window*) plus `ApplyColorPalette`, verified by unit tests checking compiled YAML output.

## 2. Editable Theme Migration & Theme Registry Updates

- [x] 2.1 Create `layout.json` files for all 7 bundled themes under `data/mangohud-next/themes/` (`horizontal-clean`, `horizontal-compact-ribbon`, `horizontal-telemetry-deck`, `horizontal-trio-cards`, `vertical-minimal-stack`, `vertical-neon-rail`, `vertical-next-telemetry`) and verify via logic tests that compiling each `layout.json` produces valid `hud:` YAML matching its visual structure.
- [x] 2.2 Update `mangohud_next_themes.pas` and `mangohud_next_themes_dialog.pas` to detect `layout.json` (`LayoutPath`, `IsEditable`), add `SaveUserPreset` (writing `layout.json`, `theme.yml`, `theme.json`, and `preview.png` into `<GoverlayConfigDir>/mangohud-next/themes/<slug>/`), and add logic tests for editable vs. YAML-only theme discovery and user preset saving.

## 3. Config Persistence & Migration Bridge

- [x] 3.1 Update `mangohud_next_config.pas` to integrate `TMhDesignerDoc`, persist `mangohud-next-layout.json` and `CanvasResMode` (`auto` or `WxH`), synthesize an initial `TMhDesignerDoc` when migrating from an existing `mangohud-next.conf` without `mangohud-next-layout.json`, and keep YAML-only theme fallback in `GenerateYaml`—verified by logic tests.

## 4. WYSIWYG Canvas, Resolution Scaling & Quick Anchors

- [x] 4.1 Create `mangohud_next_designer_canvas.pas` (`TMhDesignerCanvas`) implementing 16:9 canvas rendering of windows, sections, accent bars, rows, and chips with mock telemetry, plus offscreen `TBitmap` → `TPortableNetworkGraphic` export for `Save as Preset`, and verify rendered thumbnail generation in GUI/logic tests.
- [x] 4.2 Implement hit-testing (`Window`, `Section`, `Row`, `Chip`), drag-and-drop drop zones (beside chip = same row, between rows = new row, empty canvas = new window), window dragging with snap, auto-detected display resolution + manual resolution override, and 3×3 quick anchor recalculation in `mangohud_next_designer_canvas.pas`, verified by unit tests on anchor/coordinate math.

## 5. Two-Tab UI (`Designer` & `Settings`) and Debounced Autosave

- [x] 5.1 Refactor `mangohud_next_ui.pas` to replace the 6 sub-tabs with `DesignerTabSheet` and `SettingsTabSheet`, building the 3-pane `Designer` tab (collapsible searchable Chip Palette with double-click insert, WYSIWYG Canvas, and contextual Inspector with `Window › Section › Chip` breadcrumb and `↑↓←→` reorder controls) plus toolbar actions (Preset/Theme picker, `Browse All`, Color Palette, `Save as Preset`, Undo/Redo, Resolution selector, `Toggle HUD`).
- [x] 5.2 Build the `Settings` tab in `mangohud_next_ui.pas` consolidating `options:` (`output`, `fps_limit`, `font`, `font_size`, `no_display`, `remember_focus`), hardware overrides (`gpu_index`, `cpu_sensor`), `blacklist`, live `Toggle HUD`, and the opt-in `Custom YAML` editor, plus a YAML-only theme guidance banner in `Designer` when a YAML-only theme is active.
- [x] 5.3 Wire the 280ms debounced autosave `TTimer` in `mangohud_next_ui.pas` so Designer and Settings edits persist `mangohud-next-layout.json` / `mangohud-next.conf` and recompile `MangoHud.yml` automatically (skipping overwrite when `CustomYaml` is enabled), and update GUI tests in `tests/gui/gui_test_cases.pas` to verify `Designer`/`Settings` tabs, chip insertion, `Save as Preset`, and debounced autosave.

## 6. Shell, Sidebar & Project Integration

- [x] 6.1 Update `overlayunit.pas`, `sidebar_nav.pas`, and `goverlay.lpi` to register `mangohud_next_designer_model.pas` and `mangohud_next_designer_canvas.pas`, replace the 6 `next*TabSheet` fields with `nextDesignerTabSheet` and `nextSettingsTabSheet` in `HideMangoHudNextTabs`, `ApplyMangoHudEngineTabs`, missing-dependency banner parenting, and `SetControlTreeEnabled`.
- [x] 6.2 Build the main `goverlay` binary (`lazbuild goverlay.lpi`), run the logic and GUI test suites (`logic_tests`, `gui_tests`), and verify `MangoHud.yml` hot-reload with `pascube` in `Next` mode.
