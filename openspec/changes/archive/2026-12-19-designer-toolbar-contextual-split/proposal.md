# Proposal

## Why

The Designer top toolbar (`FToolbarPanel`, `mangohud_next_ui.pas:994`) clashes
with the rest of the Designer: it uses generic Qt QSS instead of the designer
tokens, has no bottom border so it visually leaks into the palette/inspector
panels, packs four unrelated groups (document, history, viewport, palette
mode) into one left-aligned row with ~60% dead space on wide windows, and
lies about zoom state — the `100%` pill lights up for any non-Fit zoom (e.g.
143% via mouse wheel) while the real percentage hides in the bottom status
bar. The palette-mode button also lives far from the palette it controls and
is not even covered by `StyleDesignerControls`, so it renders with default
Qt styling. Users validated the "split contextual" (C) direction in an HTML
simulation over the compact (A) and fully-segmented (B) alternatives.

## What Changes

- **Palette mode moves to the palette**: the P2/P3 toggle leaves the global
  toolbar and becomes a two-state segmented icon control (`☰` list /
  `⊞` grid) in the palette search row, next to the search field, counter and
  clear affordance it belongs with. Active segment shows state (not the
  opposite action); `PaletteGridMode` persistence is unchanged.
- **Toolbar keeps only document + viewport**: `Save Preset` and undo/redo on
  the left; canvas-reference selector and zoom group centered over the
  canvas area (offset by the palette width, sliding when the palette is
  hidden/collapsed); autosave status (`● salvo HH:MM` / pending) anchored
  right, filling today's dead space.
- **Zoom shows the truth**: zoom becomes one joined segment
  `[Fit | <pct>%]` flanked by `−`/`+` steppers — exactly one percentage
  shown at a time. The percent segment displays the real percentage in
  percent mode (active, including at exactly 100%), shows `100%` in Fit,
  and activating it jumps to actual pixels. The duplicate `FZoomLbl`
  readout in the bottom status bar is removed (Labels/Values stays there).
- **Toolbar joins the designer visual language**: bottom border in
  `Tok.Border`, joined segment pills (no 6px gap inside a segment), visible
  `Canvas:` label for the resolution combo instead of hint-only, and the
  controls styled from designer tokens like their neighbours.
- **Responsive rules**: at narrow widths the steppers and `Canvas:` label
  hide first and the centered zoom group yields to the left group before
  anything clips (replacing today's ResCombo-only vanishing at <760px).
- Non-goals (explicit follow-ups, not this change): canvas grid toggle
  (`FShowGrid` hardcoded True), export-PNG of the canvas, snap-to-grid,
  undo-history list, moving Labels/Values. `Save Preset` stays on the left.
  The existing prohibition on duplicating gallery/preset/theme pickers in
  the Designer toolbar remains in force.

## Capabilities

### New Capabilities

<!-- None: this restyles and relocates existing Designer behaviour. -->

### Modified Capabilities

- `mangohud-next-config-and-ui`: palette requirement gains the in-palette
  view-mode control; canvas requirement gains truthful zoom-state display
  (real percentage segment, steppers) and the contextual toolbar placement
  (document/history left, viewport centered over canvas, autosave status
  right).

## Impact

- `mangohud_next_ui.pas`: `BuildDesignerTab` (toolbar + search-row layout),
  `LayoutDesignerToolbar` (grouping, canvas-centered zoom offset, responsive
  hiding), `StyleDesignerControls`/`UpdateSegmentStates` (segmented zoom and
  palette-mode states, token-based toolbar styling), `UpdatePaletteModeUI`
  (active-state segment instead of action glyph), `UpdateStatusFooter`
  (remove `FZoomLbl`), autosave tick/pending flag wiring for the saved
  indicator. Private field/handler names (`FPaletteModeBtn`,
  `PaletteModeBtnClick`, …) are preserved; only the button's parent changes.
- `mangohud_next_designer_canvas.pas`: likely one small addition — a public
  way to step/set zoom percent (wheel code at `:769` mutates `FZoomScale`
  internally; `SetPercentZoom` only clears Fit). No behaviour change to
  rendering, pan, or persistence.
- Visual reference: `scratch/toolbar-proposals.html`, proposal C (untracked
  simulation, not shipped code).

