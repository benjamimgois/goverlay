# Proposal

## Why

The Designer tab shows ~120 simultaneous controls across three competing columns, so a beginner who wants a quick HUD faces a wall of chips, hex fields, and unlabeled spins before touching the canvas — the actual product. Auditing the current UI (`mangohud_next_ui.pas`, `mangohud_next_designer_canvas.pas`) also found concrete defects behind the clutter: the chip palette renders in reverse order (most-used Performance chips at the bottom of the scroll, category headers below their own items), rows have no selection highlight, window drag requires an undocumented Alt+click, the canvas has no zoom, and there is no keyboard support at all.

## What Changes

- **Slice 1 — quick wins (correctness/readability, no paradigm change):**
  - Fix palette ordering: catalog order top-to-bottom, category header above its items; search keeps headers clear and shows an empty state.
  - Real `TLabel`s on every inspector field (no hint-only spins), full-word action labels (`+ Window`, `Delete`) with hints, visible active state for quick anchors.
  - Row selection highlight on canvas and Row included in the breadcrumb; breadcrumb segments navigate up the hierarchy.
  - Keyboard: Ctrl+Z/Ctrl+Y, Delete, arrow keys to move the selection.
  - Undo coalesced per field edit instead of per keystroke; an "unsaved → live" status line stating changes apply live via autosave.
  - Panel visibility (Palette/Props) persisted.
- **Slice 2 — canvas-first for beginners (direction A):**
  - Canvas starts from the currently active theme (generally Stock), never blank; an all-deleted canvas shows a restore action for the active theme.
  - Slim Designer toolbar: remove the preset combo, color-theme combo, and Browse All **BREAKING** (duplicates of the Presets tab; `BrowseThemesBtn` visibility assert in GUI tests updated accordingly). Remaining: undo/redo, Save Preset, zoom Fit/100%, panel toggles, live status.
  - Global sidebar collapsible (existing 60px mode) so the canvas gains width in the Designer.
  - Palette becomes a collapsible-category drawer, open by default because drag-and-drop palette→canvas is the primary gesture; drop targets show a visible insertion indicator (replacing the 4px tolerance).
  - Inspector shows only the selected level (Window/Section/Row/Chip) with a Basic group first and an Advanced disclosure (existing hex/format/exec/spacing controls, collapsed by default): Window basic = anchor, direction, background; Section basic = color, padding, separator; Chip basic = text, color, font size.
  - Canvas zoom (Fit/100% + mouse wheel) and pan.
- **Non-goals (later):** advanced editing tools (free-form hex/Format/Exec editing experience, color-picker-first workflows) and the outline-tree alternative (direction B) are deferred; the Advanced disclosure in slice 2 is their landing spot without a rebuild.

## Capabilities

### New Capabilities
<!-- none: behavior changes land in the existing MangoHud Next UI capability -->

### Modified Capabilities
- `mangohud-next-config-and-ui`: Designer tab gains beginner-first canvas/palette/inspector behavior, keyboard support, zoom, and live-status disclosure; the `Browse All` gallery action is removed from the Designer toolbar (it remains on the Presets tab, whose scenario already exposes it) and preset/color selection remains Presets-tab-only.

## Impact

- Code: `mangohud_next_ui.pas` (`BuildDesignerTab`, `RebuildPaletteList`, `SyncInspectorFromSelection`, `Reflow`, toolbar/panel toggles), `mangohud_next_designer_canvas.pas` (selection rendering, drop targets, zoom/pan, keyboard), `sidebar_nav.pas` (collapse mode reuse), `mangohud_next_designer_model.pas` (no model change expected).
- Tests: GUI-test asserts on Designer toolbar visibility (`BrowseThemesBtn.Visible`) and any palette-order/inspector assumptions must be updated with the change; `Select`/`SelWin…` canvas APIs and the public tab-sheet properties stay intact.
- No change to persistence (`mangohud-next.conf`, `mangohud-next-layout.json`), YAML compilation, or the Designer document model.
