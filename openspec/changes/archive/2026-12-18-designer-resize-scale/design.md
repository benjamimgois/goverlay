# Design

## Context

See proposal.md. Current state:

- No size/scale fields anywhere: `TMhWindow` (PosX/PosY/Title/Background/gaps), `TMhSection` (padding/gaps/accent), `TMhChip` (`FontSize` 0=inherit, `Padding`, `ColSpan`). Sizes derive in `MeasureDesignerChip/Section/Window` (`mangohud_next_designer_canvas.pas`), recently threaded with a text-mode parameter (`AMode`, default Values) — the same threading shape this change needs for scale.
- Runtime knobs that exist: per-chip `font_size` in YAML (emitted only when `FontSize > 0`, `mangohud_next_designer_model.pas:1725`; bundled themes set it per cell) and global options `font_size` (Settings, default 24). Window YAML emits only `position` + `background` + table (`EmitWindow`, `:1924`); no width/height/scale keys exist in any bundled theme.
- Compilation entry: `TMhDesignerDoc.CompileHudYaml(AGlobalGpuIndex, ADefTxtCol, ...)` (`:1598`), called from `TMangoHudNextConfig.GenerateYaml` (`mangohud_next_config.pas:1432`) — the config owns the global font size, the model does not see it today.
- Canvas interaction: cached hit boxes per level from last paint; mouse down/move/up state machines for window move (Alt/background), chip reorder drag, pan (percent zoom, empty-canvas drag); selection levels now include a reachable Window level (clamp fix) with per-level accent colors and ancestor outlines.
- Editor measure fallback for inherited font is 18 (`MeasureDesignerChip`), while the real global default is 24 — pre-existing approximation; YAML bake-in must use the real global base, not the measure fallback.

## Goals / Non-Goals

**Goals:**
- Drag-to-resize for the selected window/section that visibly scales contents in the editor *and* in the compiled HUD.
- Byte-identical YAML at scale 1.0; legacy layouts load unchanged.
- Precise numeric control via inspector spin, synced both ways.

**Non-Goals:**
- Explicit W/H boxes, non-uniform scaling, per-chip/row scale, runtime YAML width keys.
- Changing measure fallbacks (the 18 vs 24 approximation is pre-existing; only the compile-time base matters).

## Decisions

**D1 — Uniform scale fields, not dimensions.**
`TMhWindow.Scale` and `TMhSection.Scale` (Double, default 1.0, JSON `scale` omitted when 1.0, copied in `Clone`/`Assign`). Rejected: explicit W/H (runtime table auto-sizes; editor box would lie), per-chip scale (multiplies UI complexity for no extra capability — chip FontSize already covers per-chip sizing).

**D2 — Thread scale through measure like text mode.**
`MeasureDesignerChip(..., AMode, AScale)` with default 1.0: effective font `FS := Round((FontSize>0?FontSize:18) * AScale)` for width/height. Section measure: padding/gaps and chip scales compose `WinScale × SecScale` (pass composed product down); window measure multiplies section gap by window scale. Render font size formula multiplies by the same composed scale. Preview PNG uses the same scaled measure (it renders the scaled document, now truthfully).

**D3 — Bake-in at compile time with global base font.**
`CompileHudYaml` gains an `ABaseFontSize` parameter (config passes `FontSize`). Chip emission: `EffFS := Round((Chip.FontSize>0 ? Chip.FontSize : ABaseFontSize) * WinScale * SecScale)`; emit `font_size` when `Chip.FontSize > 0` **or** composed scale ≠ 1.0 (epsilon 0.001), minimum 1. Section padding/col_gap/row_gap and window section gap emitted `Round(value × scale)` (min 0). Accent thickness scales with its section/window likewise. Scale 1.0 path must produce byte-identical output — covered by a GUI/logic assert comparing compiled YAML for an unscaled doc.

**D4 — Drag handles only on the selected level.**
Hit zones: within 6px of the selected window/section rect border (edges+corners) when that level is selected; corners take priority, then edges, computed from cached paint boxes. Drag math: uniform scale from the opposite corner anchor — `newScale = clamp(snap(startScale × newDiagDist/startDiagDist))` using pointer distance to the anchor corner (works for any edge/corner grab, keeps aspect). State machine mirrors existing drag flags (`FDraggingResize` + level + edge + start scale/anchor), commits via `OnMutated` once on mouse-up if scale changed (one undo step, like window move). Hover over handle zones sets `crSizeNWSE`/`crSizeWE`/`crSizeNS` cursors. Interior drags (chip reorder, window move, pan) untouched.

**D5 — Inspector Scale % spin in Basic groups.**
`TSpinEdit` 50–300 (%) in Window Basic (near Layout) and Section Basic, `OnChange` through the existing inspector write path scoped to the active level (scale belongs to window/section writes, coalesced like other fields), synced from canvas in `SyncInspectorFromSelection` and after drags via the mutated/selection sync. Stored as percent int ↔ Double ÷100.

## Risks / Trade-offs

- [Drag hit-zone conflicts with live behaviors] → Zones only on the *selected* level's rect and only within 6px of its border; chip interiors and window backgrounds (move) unchanged. Verified by existing GUI keyboard/drag tests.
- [Rounding drift: repeated drag+spin round-trips] → Store Double, snap only during drag; spin displays rounded percent but editing sets exact percent/100.
- [YAML bake-in changes files for scaled docs only] → Scale-1 byte-identical assert guards the common path; inheriting chips in scaled docs gain explicit `font_size` (intended).
- [Measure fallback 18 vs global 24 divergence grows visually at scale] → Editor already approximate today; compile uses the true global base. Documented, not fixed here.
- [Anchor recalculation with scaled measure] → Anchored positions recompute from scaled sizes — correct: a scaled window anchored top-right should keep its corner pinned to the same screen corner.
