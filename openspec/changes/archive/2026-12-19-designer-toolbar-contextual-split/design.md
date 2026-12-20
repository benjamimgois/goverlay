# Design

## Context

See `proposal.md` for motivation. Implementation facts that shape this design
(all in `mangohud_next_ui.pas` unless noted):

- Toolbar is `FToolbarPanel` (`alTop`, 42px, `:994`); controls are
  absolutely positioned in `BuildDesignerTab` (`:1002-1058`) and re-packed
  left-to-right with a uniform 6px gap by `LayoutDesignerToolbar` (`:5389`).
  `FPaletteModeBtn` (34×26) is a toolbar child; its handler
  `PaletteModeBtnClick` (`:4655`) toggles `FPaletteGridMode`, persists via
  `ScheduleAutosave`, and rebuilds the palette. It is absent from
  `StyleDesignerControls`' button list (`:5228`), hence unstyled.
- Palette search row is custom-painted, 48px (`:1077`); the edit reserves
  78px on the right (`BorderSpacing.Right`, `:1097`) for the count label.
  Palette width is 280px, 240px under 1100px window content, 0 when hidden
  (`:3271`, `:3049`).
- Zoom state lives in the canvas (`mangohud_next_designer_canvas.pas`):
  `FZoomFit` + `FZoomScale` clamped 0.1–4.0 (`:94-96`, `:677`), mouse wheel
  steps ×1.1/÷1.1 internally (`:769-774`), public `SetFitZoom`/
  `SetPercentZoom` (`:664-680`), read-only `ZoomScale` (`:187`). The UI
  already reflects zoom through `OnZoomChanged` →
  `UpdateSegmentStates`, whose `StylePill` (`:5126`) supports left/middle/
  right segment radii. The `%` caption lives in `FZoomLbl` on the bottom
  status bar (`:1676`, updated `:2837`), and Fit/100% pills are styled at
  `:5189-5190` — with 100% active for *any* non-Fit zoom.
- Autosave: `ScheduleAutosave` sets `FHasPendingSave` and arms a 280ms
  timer (`:2957`); `AutosaveTimerTick`/`FlushPendingAutosave` call
  `SaveConfig` (`:2964-2982`).

## Goals / Non-Goals

**Goals:**

- Implement proposal C exactly as simulated: palette-mode control in the
  palette search row; toolbar = document/history left, canvas-ref + zoom
  centered over the canvas, autosave status right; truthful zoom segment.
- No persistence-format change: `PaletteGridMode`, zoom state semantics and
  layout JSON are untouched.

**Non-Goals:**

- Grid toggle, export PNG, snap-to-grid, undo-history UI, Labels/Values
  relocation (see proposal follow-ups).
- Button hold-to-repeat on zoom steppers; keyboard zoom shortcuts.
- Changing palette list/grid rendering itself (fixed in `40d55ed`).

## Decisions

### 1. Palette-mode control: segmented pair inside the search row

Replace the single toolbar toggle with two small buttons (list/glyph `☰`,
grid/glyph `⊞`) parented to `FPaletteSearchRow`, right-aligned after the
count label, sharing one tag-driven handler (Tag 0 = list, 1 = grid) that
sets `FPaletteGridMode` idempotently, persists on change only, and rebuilds
the palette. Active segment gets the accent pill style (same `StylePill`
machinery as Fit/100%); the inactive one stays neutral — state is shown by
highlight, replacing today's action-glyph convention in
`UpdatePaletteModeUI`.

Alternatives: (a) keep one toggle button showing the *current* mode —
rejected: still ambiguous, and one button cannot show both states;
(b) second row under the search field — rejected: eats palette height for a
2-state control and breaks the simulated layout at 240px width.

The search edit's right reservation grows from 78px to ~142px (count 46px +
segment ~64px + gaps); at the 240px minimum palette width the edit still
fits (hint text truncates first, which is acceptable).

### 2. Toolbar layout: three zones computed in `LayoutDesignerToolbar`

Controls stay children of `FToolbarPanel` with absolute bounds; the layout
pass computes three groups:

- **Left**: Save Preset, undo, redo — packed from x=8 as today.
- **Center**: `Canvas:` label, resolution combo, zoom stepper `−`, segment
  `[Fit | <pct>% | 100%]`, stepper `+` — positioned at
  `paletteWidth + (canvasAreaWidth − groupWidth) div 2`, where
  `paletteWidth` is `FPalettePanel.Width` when visible else 0. The group
  therefore slides smoothly while the palette panel animates
  (panel-anim ticks already reflow) and re-centers when the palette is
  hidden.
- **Right**: autosave status label, right-aligned.

Responsive priority when width is scarce, in order: hide steppers, then the
`Canvas:` label, then the autosave label; clamp the center group to start
after the left group + 12px rather than overlapping it. Primary controls
(Save, undo/redo, combo, zoom segment) never hide. This replaces the
current single rule (combo vanishes <760px) which made the viewport group
jump without explanation.

### 3. Zoom segment and steppers

- One percent segment button after Fit (gap 0; `StylePill` positions 0/2
  give joined radii), doubling as the jump-to-100% action — a separate
  literal `100%` segment next to a live percentage reads as two zoom
  readouts. Clicking it sets scale 1.0 in percent mode
  (`SetZoomPercent(1.0)`).
- Active rules in `UpdateSegmentStates`: Fit ⇔ `FZoomFit`; percent ⇔ not
  Fit (including exactly 100%). Caption is the rounded real percentage in
  percent mode and `100%` in Fit, refreshed on every `OnZoomChanged`
  (wheel, steppers, Fit/percent clicks all funnel there).
- New canvas method `ZoomStep(ADirection)` mirroring the wheel code
  (`FZoomScale ×1.1` or `÷1.1`, clamped 0.1–4.0, clears Fit, fires
  `OnZoomChanged`). Extracting the wheel body into it keeps one source of
  truth for the step factor.
- `FZoomLbl` is removed from the status bar along with its caption/theme
  updates (`:1676`, `:2837`, `:3131`); Labels/Values and the live message
  stay. One readout, no divergence (defect D3).

### 4. Autosave status label

New right-anchored `TLabel` in the toolbar. `ScheduleAutosave` sets it to
the pending state (muted, "Salvando…"); both save completions
(`AutosaveTimerTick`, `FlushPendingAutosave`) set the saved state
(accent-colored, `● salvo HH:MM` with current time). Under Custom YAML the
Designer does not autosave layouts, so the label simply stays in its last
state while the existing status-bar message explains why — no special
casing in this change.

### 5. Visual cohesion without new widget types

- Bottom border: paint a 1px `Tok.Border` line via the toolbar's `OnPaint`
  (precedent: `PaletteSearchRowPaint`), avoiding an extra aligned child
  panel's lifetime/layout interactions.
- Toolbar buttons/segmented controls use token-based QSS in the
  `StylePill` style (already token-derived in `UpdateSegmentStates`)
  instead of the generic `StyleBitBtnTheme`, whose stylesheet ignores the
  passed colors (`themeunit.pas:977-986`). Undo/redo remain icon-only
  (mock fidelity, space at narrow widths) but grow to 34px wide targets;
  hints keep the shortcut text.
- New controls are created in `BuildDesignerTab` and styled through the
  existing `ApplyTheme` → `StyleDesignerControls` pass; respect the
  existing rule there of not forcing handle allocation during construction
  (`:5223`).

## Risks / Trade-offs

- [Search row crowding at 240px palette width] → Edit shrinks first (hint
  truncates); count label keeps priority over edit width. Verify visually
  at minimum width during implementation.
- [Center group overlapping left group on narrow windows] → Clamp +
  staged hiding (§2); worst case the group sits right of the left group
  instead of perfectly centered — acceptable degradation.
- [Qt handle/QSS quirks from reparenting the palette-mode button] →
  Controls are created directly under their final parent (no runtime
  reparenting), styled in the same pass as all other designer controls.
- [Zoom caption flicker between wheel events] → Caption updates only in
  `OnZoomChanged`, once per wheel tick, same event that already refreshes
  segment states.
- [Private-field renames breaking tests] → Grep showed no test references
  to toolbar fields; reconfirm in `tests/gui/gui_test_cases.pas` before
  removing `FPaletteModeBtn`. Handler name `PaletteModeBtnClick` is kept
  (tag-driven).

## Migration Plan

No data migration: `PaletteGridMode` INI key, layout JSON and zoom
semantics unchanged. Rollback is a plain revert of the implementing
commit; persisted settings remain valid for the older build.
