# Proposal

## Why

Windows and sections have no size of their own: every dimension is derived from chip text, font sizes, padding, and gaps (`MeasureDesignerChip/Section/Window`). A user who wants a bigger HUD must hunt individual chip font sizes and gaps, and window/section borders do nothing when dragged — contrary to the near-universal expectation from design tools that dragging a container's border resizes it.

Approved direction (exploration): add a uniform **scale factor** per window and per section, dragged from the selected element's borders/corner (plus a precise inspector percentage), baked into the compiled YAML through the already-supported per-chip `font_size` and scaled padding/gaps. Explicit width/height fields were rejected: the runtime table auto-sizes to content and has no width/height keys (verified in bundled themes), so an editor-only box would be a lie.

## What Changes

- **Scale fields**: `Scale` (default 1.0) on `TMhWindow` and `TMhSection`, persisted in layout JSON (absent = 1.0, fully backward compatible), copied by `Clone`/`Assign`.
- **Editor measurement/rendering**: chip effective font size and section padding/gaps use `window.Scale × section.Scale`; window section gaps use `window.Scale`. Preview PNG follows the same scaled measurement.
- **YAML compilation bakes scale**: per-chip `font_size` emitted as `round(effectiveFont × winScale × secScale)` (effective = chip `FontSize` if > 0 else the global options font size passed into compilation); section padding/col_gap/row_gap and window section gap emitted scaled. At scale 1.0 output is byte-identical to today (no new `font_size` for inheriting chips).
- **Border/corner drag resize**: with a window or section selected, dragging its border or corner handles adjusts that level's scale uniformly (clamp 0.5–3.0, snap 0.05), with resize cursors on hover over handles; a whole drag is one undo step. Chip drag-reorder and window move (Alt+drag / background drag) keep priority outside handle zones.
- **Inspector scale spin**: `Scale %` field (50–300%) in the Window and Section Basic groups, two-way synced with dragging.

Non-goals: explicit width/height boxes, non-uniform X/Y scaling (fonts would distort), per-chip scale, row-level resize (row height derives from chips), runtime width/height YAML keys (none exist).

## Capabilities

### New Capabilities
<!-- none -->

### Modified Capabilities
- `mangohud-next-config-and-ui`: Designer windows/sections gain a persisted uniform scale driven by border/corner dragging and an inspector percentage, with scale baked into compiled YAML chip font sizes and spacing; scale 1.0 preserves current output exactly.

## Impact

- Code: `mangohud_next_designer_model.pas` (scale fields + JSON/clone, measure threading, YAML bake-in via `CompileHudYaml` gaining the global base font size), `mangohud_next_designer_canvas.pas` (handle hit-zones, resize drag state machine, cursors, scaled font rendering), `mangohud_next_ui.pas` (Scale % spins in Window/Section Basic groups, two-way sync), `mangohud_next_config.pas` (passes global `FontSize` into compilation).
- Compatibility: old layout JSON loads unchanged (scale defaults 1.0); scale-1 documents compile byte-identical YAML. Additive canvas API only.
- Tests: GUI-test asserts for default scale, drag/spin sync, and compiled `font_size` scaling; existing zoom/keyboard/labels-mode asserts must keep passing.
