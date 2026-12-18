# Design

## Context

See [proposal.md](proposal.md) for motivation and scope. GOverlay is built in Free Pascal / Lazarus LCL targeting Qt6 (`goverlay.lpi`) and already uses `fpjson` / `jsonparser` across multiple units (`mangohud_next_themes.pas`, `game_discovery.pas`, `goverlay_system.pas`). Currently, `TMangoHudNextUiHelper` (`mangohud_next_ui.pas`) creates 6 `TTabSheet`s wired into `overlayunit.pas` and `sidebar_nav.pas`, while `TMangoHudNextConfig` (`mangohud_next_config.pas`) persists options to `mangohud-next.conf` and compiles flat toggle booleans (or pastes a theme's raw `hud:` YAML) into `MangoHud.yml`.

## Goals / Non-Goals

**Goals:**
- Provide a fixed-depth 3-level Designer document (`Windows → Sections → Rows → Chips`) in `mangohud_next_designer_model.pas` that serializes cleanly to JSON (`mangohud-next-layout.json`) and deterministically compiles to `mangohud-next` YAML.
- Express 100% of the 5 built-in presets and all 7 bundled themes (`horizontal-clean`, `horizontal-compact-ribbon`, `horizontal-telemetry-deck`, `horizontal-trio-cards`, `vertical-minimal-stack`, `vertical-neon-rail`, `vertical-next-telemetry`) as editable `layout.json` templates without requiring a general-purpose YAML-to-AST parser.
- Deliver a responsive, hardware-accelerated-feeling LCL `TPaintBox` WYSIWYG canvas (`mangohud_next_designer_canvas.pas`) with hit-testing, drag-and-drop drop zones, auto-detected + overridable resolution scaling, 3×3 quick anchors, and PNG preview export for `Save as Preset`.
- Automatically persist and recompile `MangoHud.yml` via a debounced timer so running `pascube` / `mangohud-next` previews update live.

**Non-Goals:**
- Parsing arbitrary external YAML (`theme.yml` from third parties without `layout.json`) back into Designer blocks; those remain supported via YAML-only Theme Mode fallback or `CustomYaml`.
- Supporting arbitrary recursive table nesting beyond `Window → Section → Row → Chip` inside the visual Designer.
- Modifying Classic `mangohud` (`mangohud_ui.pas`) tabs or per-game `Custom` profile locking in Next mode.

## Decisions

### 1. Hierarchical Document Model (`Model 2` with Sections)

**Decision**: Model each layout as `TMhDesignerDoc` → `Windows[]` → `Sections[]` → `Rows[]` → `Chips[]`, rather than flat `Window → Rows → Chips` or unbounded recursive tables.

**Rationale**: Inspecting all 7 bundled themes in `data/mangohud-next/themes/` shows every theme fits cleanly into 3 fixed levels:
- `TMhWindow`: `id`, `pos_x`, `pos_y`, `anchor` (`none` or 9-point `top_left`..`bottom_right`), `margin_x`, `margin_y`, `background` (boolean), `section_direction` (`vertical` | `horizontal`), `section_gap`, `window_accent` (optional top/left/right bar, e.g. `horizontal-telemetry-deck`).
- `TMhSection`: `bg_color` (RGBA hex), `padding`, `col_gap`, `row_gap`, `accent_edge` (`none` | `top` | `left` | `right` | `left_right`), `accent_color`, `accent_color_2` (for `left_right` like `horizontal-compact-ribbon`), `accent_thickness`, `separator_after` (`none` | `line`), `separator_color`, `separator_thickness`.
- `TMhRow`: `bg_color` (optional override, e.g. header row in `horizontal-trio-cards`), `padding` (optional override), `col_gap` (optional override), `chips[]`.
- `TMhChip`: `kind` (`metric` | `text` | `icon` | `graph` | `progress` | `divider` | `spacer` | `exec`), `metric_key` (e.g. `FPS`, `FRAMETIME`, `GPU.LOAD`, `GPU.TEMP`, `VRAM.USED_TOTAL`, `CPU.LOAD`, `RAM.USED_TOTAL`), `gpu_index`, `core_index`, `text`, `format`, `precision`, `unit_mode` (`auto` | `none` | `custom`), `custom_unit`, `color`, `bg_color`, `font_size`, `align` (`left` | `center` | `right`), `colspan`, `truncate`, `value_reserve`, `separator_right` (`none` | `char` | `line`), `separator_char`, `separator_color`, `exec_cmd`.

**Alternatives considered**:
- *Flat 2-level (`Window → Rows → Chips`)*: Cannot keep side-by-side cards (`horizontal-trio-cards`, `horizontal-clean`) aligned dynamically when metric text widths change at runtime.
- *Unbounded recursive tables*: High UI complexity (nested tree-view + ambiguous drop targets) with no practical benefit over fixed Sections.

### 2. JSON Template Format (`layout.json`) & YAML Compiler

**Decision**: Store Designer state in `mangohud-next-layout.json` and bundle `layout.json` in each theme folder alongside `theme.yml`, `theme.json`, and `preview.png`. Compilation is one-way (`TMhDesignerDoc` + `TMangoHudNextConfig` options → `MangoHud.yml`).

**Rationale**: Free Pascal includes `fpjson` and `jsonparser` in the RTL with zero new dependencies. Compiling `TMhDesignerDoc` to YAML guarantees valid `mangohud-next` syntax:
- Accent edges (`top`, `left`, `right`, `left_right`) compile to 1–2px empty `{table: {rows: []}}` spacer cells with `background_color` and `padding: <thickness>`, matching the exact idiom used in `horizontal-trio-cards`, `horizontal-compact-ribbon`, `vertical-neon-rail`, and `vertical-minimal-stack`.
- Multi-row headers with distinct background (like `horizontal-trio-cards`) compile consecutive rows sharing the same `bg_color`/`padding` into a grouped sub-table, or emit per-cell `background_color` when uniform across the row (like `vertical-next-telemetry`).
- External community themes that only ship `theme.yml` (no `layout.json`) continue to work via `ResolveThemeHudYaml` fallback, displaying a discreet canvas overlay banner with actions to *Switch to Editable Layout* or *Edit in Settings YAML*.

### 3. Unit & Module Architecture

| Unit | Responsibility |
| :--- | :--- |
| `mangohud_next_designer_model.pas` (new) | `TMhDesignerDoc`, `TMhWindow`, `TMhSection`, `TMhRow`, `TMhChip`; `TMhChipCatalog` (metadata, default format/unit/color, search filter); `TMhUndoStack` (JSON snapshot stack, max 50 steps); `CompileHudYaml`; JSON load/save; builders for the 5 built-in presets and `ApplyColorPalette`. |
| `mangohud_next_designer_canvas.pas` (new) | `TMhDesignerCanvas` (`TPaintBox` controller): layout measurement & realistic mock telemetry rendering; hit-testing (`Window`, `Section`, `Row`, `Chip`); drag-and-drop drop-zone detection (left/right of chip = same row, top/bottom gap = new row, outside windows = new window); window dragging with edge/grid snap; resolution auto-detection (`Screen.Monitors`) + override + 3×3 anchor solver; offscreen `TBitmap` → `TPortableNetworkGraphic` (`preview.png`) export. |
| `mangohud_next_ui.pas` (refactored) | Exposes only `DesignerTabSheet` and `SettingsTabSheet`. Builds the Designer toolbar (Preset/Theme dropdown, `Browse All`, Color Palette quick-apply, `Save as Preset`, Undo/Redo, Resolution selector, `Toggle HUD`), 3-pane layout (collapsible Palette/Inspector for compact viewports like 1280×800), Inspector with `Window › Section › Chip` breadcrumb and `↑↓←→` reorder buttons, and the `Settings` tab (`Options`, `Hardware`, `Blacklist`, `Custom YAML`). Owns the debounced autosave `TTimer` (280ms). |
| `mangohud_next_config.pas` (updated) | Holds `DesignerDoc: TMhDesignerDoc`, `LayoutFilePath` (`mangohud-next-layout.json`), `CanvasResMode` (`auto` or `WxH`). `GenerateYaml` emits `options:` + `DesignerDoc.CompileHudYaml` (unless `ActiveTheme` is a YAML-only theme). |
| `mangohud_next_themes.pas` & `mangohud_next_themes_dialog.pas` (updated) | Detect `layout.json` (`LayoutPath`, `IsEditable: Boolean`); add `SaveUserPreset(ADoc, AName, APreviewPng)` writing `layout.json`, `theme.yml`, `theme.json`, `preview.png` into `<GoverlayConfigDir>/mangohud-next/themes/<slug>/`. |
| `overlayunit.pas`, `sidebar_nav.pas`, `goverlay.lpi` (updated) | Replace 6 `next*TabSheet` references with `nextDesignerTabSheet` and `nextSettingsTabSheet` in `HideMangoHudNextTabs`, `ApplyMangoHudEngineTabs`, missing-dependency banner parenting, and `SetControlTreeEnabled`. |

### 4. Resolution Reference, Anchors & Debounced Autosave

- **Resolution detection**: In `Auto` mode, read `FOwnerForm.Monitor.Width` / `FOwnerForm.Monitor.Height` (fallback `1920×1080`). Store `CanvasResMode` (`auto` | `1280x800` | `1920x1080` | `2560x1440` | `3840x2160` | `2560x1080` | `custom:WxH`) in `mangohud-next.conf`.
- **3×3 Quick Anchors**: Clicking an anchor sets `Window.Anchor` and computes `pos_x, pos_y` from `(CanvasW, CanvasH)`, estimated window `(EstW, EstH)`, and margin (`32px` default). Dragging a window manually on the canvas sets `Window.Anchor := 'none'` so manual pixel offsets are never unexpectedly overwritten. Switching resolution recalculates all windows where `Anchor <> 'none'`.
- **Debounced Autosave**: Any Designer mutation or Settings control change pushes an Undo snapshot (for Designer edits) and resets a 280ms `TTimer`. On timer fire, if `not Config.CustomYaml`, GOverlay saves `mangohud-next.conf` + `mangohud-next-layout.json`, writes `MangoHud.yml` atomically (`WriteYamlFile`), and invokes `FOnConfigSaved`.

## Risks / Trade-offs

- **[Risk] Qt6 / LCL drag-and-drop quirks on Linux (Wayland/X11)** → *Mitigation*: Implement canvas drag-and-drop and palette-to-canvas insertion using standard mouse capture (`OnMouseDown`/`OnMouseMove`/`OnMouseUp`) and LCL `DragMode` fallback, plus **double-click** on any palette chip and **Inspector `↑↓←→` / `+ Row` / `+ Section` buttons** so 100% of operations work cleanly with mouse clicks or gamepad/keyboard without relying solely on OS drag-and-drop.
- **[Risk] Existing users upgrading with `mangohud-next.conf` but no `mangohud-next-layout.json`** → *Mitigation*: On first load when `mangohud-next-layout.json` is absent, synthesize an initial `TMhDesignerDoc` from the user's legacy `ActivePreset` / `ActiveTheme` / metric flags in `mangohud-next.conf` so existing setups migrate seamlessly.
- **[Risk] Narrow viewport (e.g., Steam Deck 1280×800) squeezing 3 panes** → *Mitigation*: Make the Palette and Inspector drawers compact (~220px / ~250px) with toggle buttons to collapse either side pane when `ClientWidth < 1100`.
- **[Risk] Estimated canvas size vs. real `mangohud-next` font metrics** → *Mitigation*: Use conservative font-size-proportional cell measurements in `TMhDesignerCanvas` and rely on live debounced `MangoHud.yml` hot-reload with `pascube` for exact pixel verification.

## Migration Plan

1. Implement `mangohud_next_designer_model.pas` and unit-test YAML compilation against all 7 bundled theme layouts and 5 presets.
2. Generate and commit `layout.json` for all 7 bundled themes in `data/mangohud-next/themes/*/`.
3. Implement `mangohud_next_designer_canvas.pas`, refactor `mangohud_next_ui.pas` to 2 tabs (`Designer`, `Settings`), and wire `overlayunit.pas` / `sidebar_nav.pas` / `goverlay.lpi`.
4. Update logic and GUI test suites (`tests/logic/`, `tests/gui/`) to cover the 2-tab structure, Designer model round-trip, YAML compilation, anchor recalculation, `Save as Preset`, and debounced autosave.
5. **Rollback**: Since `theme.yml` files remain intact alongside `layout.json`, reverting the change restores the prior 6-tab UI without losing bundled theme assets.
