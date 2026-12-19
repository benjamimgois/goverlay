# Design

## Context

See proposal.md for motivation. Current state, all in
`mangohud_next_designer_canvas.pas` unless noted:

- Chips are laid out sequentially per row: `MeasureDesignerChip` estimates
  each chip's width from its text (`Length * FS * 0.58 + 8`, `:382`), rows in
  a section are placed left-to-right with `ColGap` (`:1124`), and text is
  drawn at `ChipR.Left + 2` (`:1109`). `Align`, `ColSpan`, and
  `ValueReserve` are never read by the canvas (zero references).
- `MeasureDesignerSection` (`:393-433`) sizes a section as the widest row
  sum; `MeasureDesignerWindow` (`:435-466`) derives window size and anchors
  from section sizes, so any measurement change cascades to anchors and
  hitboxes.
- Chip hitboxes (`FChipBoxes`) are captured from the same `ChipR` rects used
  for painting and selection (`:1050-1060`), and selection already draws a
  rectangle around the selected chip (`:1113-1122`).
- Hover tags and dimension labels already exist: `DrawTagLabel` /
  `DrawDimLabel` (`:805-834`), hover tag at `:1230-1258`.
- Preview PNG export renders with overlays off
  (`RenderDocToCanvas(..., False, False, ctmValues)`, `:1850`).
- The engine (external mangohud-next) treats each section as a table;
  empirically, in the reported GPU/CPU layout the value chips of a section
  end flush at that section's right edge, and the section width is driven by
  its widest row (a long single-chip name row widens the CPU section).
  Exact engine column-sizing rules are not in this repo.

## Goals / Non-Goals

**Goals:**

- Two-column label→value sections render with aligned columns on the
  canvas, matching the observed engine behaviour for the reported layout.
- Every chip is drawn as a rectangle piece in the editor (cell-sized), so
  widths, heights, gaps, and spacer chips are visible.
- Hover tag includes the hovered chip's `W × H`.
- No change to model, YAML export, themes, or preview export output.

**Non-Goals:**

- Replicating the engine's full table algorithm (arbitrary column counts,
  stretch distribution, `value_reserve` semantics). Alignment is an
  empirically derived approximation, refined later when previews diverge.
- Real font metrics: cell minimums still use the canvas text-width
  estimate, and graph/progress minimums stay simplified approximations.
  Per-chip `align` inside cells IS honoured
  (see Decisions) — added after empirical validation showed the forced
  flush-right text ignored the property the YAML export emits. Engine
  source (flightlessmango/MangoHud @86674f31, the installed
  v0.8.5-rc1-51) confirms the model: `CellAlign` has a distinct `Default`
  state resolving to Left in column 0 / Right in later columns
  (`render/imgui/hud_layout.cpp:197-200`), explicit values override it,
  and `value_reserve` defaults to 4 chars. The model therefore gained a
  `maDefault` state distinct from explicit `maLeft` (previously conflated,
  which made Align=Left inexpressible: the exporter dropped it).
- Changing measurement in Values mode beyond column placement: mock text
  and its width estimate stay as they are.

## Decisions

- **Generalized engine table (scope A, supersedes the shipped two-column
  rule after live validation).** Every section is a table: column count is
  the maximum row span sum (mirroring `MaxRowCols` in
  `mangohud_next_designer_model.pas:1630-1645` and the engine's
  `hud_layout.cpp` @86674f31). Column widths start as the widest span-1
  cell per column; a spanning cell's deficit is added to its last spanned
  column (`hud_layout.cpp:327`). Section width is the sum of column widths
  plus gaps. Single-chip rows occupy their first column only, so a long
  name row inflates column 1 exactly like the engine. Cell minimums honour
  `value_reserve` (explicit value, else default 4 chars for later-column
  metric cells unless any cell ending in that column carries an override),
  approximated with the canvas text-width estimate.
- **Chip rectangles are the cell rects.** In eligible sections each chip's
  rect is its column cell (uniform widths, text drawn inside the cell
  according to the chip's `align` property: left by default, center, or
  right — the same property exported to YAML, so the canvas reflects what
  the user set); elsewhere the rect is the measured chip box. Drawing reuses the existing `ChipR`, so
  hitboxes, drag, and selection automatically match what is painted.
  Rectangles render only when overlays are drawn (editor), keeping the
  `ADrawOverlays=False` preview export clean with no new flag. Unselected
  chips get a subtle stroke/fill; the selected chip keeps its existing
  accent outline, drawn after the piece rect.
- **Spacer/divider/graph chips keep their special painting**, but all gain
  the piece rectangle underneath so their extents are visible (spacer is
  currently invisible despite occupying measured width).
- **Hover dimensions appended to the existing tag**, reusing
  `DrawTagLabel`-style formatting (`W × H`, as `DrawDimLabel` already
  produces for sections/windows). No per-chip dimension labels when not
  hovering (legibility).
- **Measurement changes flow through the existing measure functions** so
  anchored windows, Fit zoom, and selection dimension labels pick up the
  new section sizes consistently, per the "Preview and anchoring keep
  mock-value semantics" requirement (anchoring still measures in Values
  mode; editor presentation changes only).

## Risks / Trade-offs

- [Engine algorithm differs from the empirical two-column rule] →
  Approximation is intentionally scoped (≤2 columns) and revisable;
  validate against live PasCube previews for the bundled vertical themes
  and refine the rule when a theme diverges. Confirmed divergence
  (empirical validation, task 3.1): a long single-chip row (e.g. CPU_NAME)
  inflates engine column 0 (span-1 cells size their column,
  `hud_layout.cpp:301-302`), pushing value cells right; the canvas B-rule
  instead stretches single-chip rows and sizes column 1 from pair rows
  only, so with such a row present only the right edges coincide.
  Accepted within B scope; full table replication is a follow-up.
  Update (scope A): column inflation is replicated, but canvas only shows
  it when the measured mock text is long — CPU_NAME now has a realistic
  long mock string and Labels-mode measurement uses the longer of
  label/mock, so long-name rows inflate their column on canvas too.
- [Wider sections move anchored windows via re-measurement] → Anchoring
  already re-measures on mode/scale changes; verify anchored windows after
  the change and keep Values-mode measurement for anchor math unchanged in
  structure (same functions, aligned widths).
- [Always-on rectangles add visual noise in dense themes] → Subtle styling
  for unselected pieces; selection remains the strong signal. No toggle in
  this change (can be added later following the text-mode pattern).
- [Text wider than its mock-measured cell in right-aligned column 2] →
  Mock text already overestimates some widths and underestimates others
  (see `:813` comment); right-aligned text may overflow leftwards in
  Values mode for long mock strings. Accept for now; same class of error
  as today's flow layout.

## Migration Plan

No file-format or data migration: layout JSON and YAML output are
unchanged. Rollback is a plain revert of the canvas change; saved layouts
render with the old flow layout again.

## Open Questions

- Exact engine semantics of `value_reserve` and column stretch remain
  unknown (engine source not in this repo); deliberately deferred — the
  empirical rule above does not depend on them.
- Whether rectangle borders should also show in the live editor for the
  selected section's ancestor row/chip highlights — resolved during
  implementation by keeping existing highlight order (piece rect first,
  selection outlines after).
