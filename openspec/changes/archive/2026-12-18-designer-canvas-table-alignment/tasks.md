# Tasks

## 1. Two-column aligned measurement and placement

- [x] 1.1 In `mangohud_next_designer_canvas.pas`, compute per-section column
  widths for eligible sections (max row column count ≤ 2 counting `ColSpan`):
  column 1 = widest measured first chip of two-chip rows, column 2 = widest
  measured second chip; verify with a GUI test that `MeasureDesignerSection`
  returns the aligned width for a label→value section whose single-chip name
  row is the widest row.
- [x] 1.2 Place two-chip rows on the aligned columns (first chip at the
  column-1 left edge with cell width, second chip's right edge flush at the
  section right inner edge, its text right-aligned inside its cell), and
  stretch single-chip rows (name/graph/divider) to the section inner width;
  verify in the Designer that GPU and CPU section values share one right
  edge per section (PasCube screenshot layout) and that a 3-column section
  is pixel-identical to the previous flow layout.
- [x] 1.3 Add GUI tests around the existing canvas text-mode tests
  (`tests/gui/gui_test_cases.pas`, CanvasCtrl block) covering: aligned
  section measurement, 3-column section unchanged, and anchored window
  still anchored after re-measurement; verify `make test-gui` passes.

## 2. Chip rectangle pieces and hover dimensions

- [x] 2.1 Draw every chip's cell rectangle in the editor (aligned column
  cells in eligible sections, measured boxes elsewhere), including spacer
  chips, under the piece stroke/fill before kind-specific painting and
  selection outlines; verify visually that spacers, graphs, and dividers
  show visible extents and that the selected chip remains distinguishable.
- [x] 2.2 Keep rectangles editor-only: verify a saved preset's
  `preview.png` contains no chip rectangles while the editor shows them.
- [x] 2.3 Append the hovered chip's rendered `W × H` to the hover floating
  tag (reusing `DrawDimLabel` formatting), hidden during drags as today;
  verify hovering a metric chip in Labels and Values modes shows name,
  example value, and dimensions, and that `make test-gui` still passes.

## 3. Empirical validation against the live engine

- [x] 3.3 Honour per-chip `align` for text inside aligned cells (left /
  center / right) instead of forcing second-column text flush-right;
  verify by toggling Alignment on a CPU value chip in the Designer and
  observing the text move inside its cell, and `make test-gui` passing.
- [x] 3.4 Add distinct `maDefault` align state to the model (engine
  `Default` ≠ explicit `Left`): JSON/YAML emit explicit align values and
  omit only Default, inspector offers Default/Left/Center/Right, canvas
  resolves Default per engine column rule; verify with logic test
  `TestChipAlignDefaultVsLeft` (round-trip + YAML emission/omission) and
  `make test-logic` passing.
- [x] 3.1 Compare the canvas against the PasCube live preview for the
  bundled vertical themes (vertical-neon-rail at minimum): section widths
  and value right edges match within mock-text estimation error; record any
  divergence as a follow-up refinement of the empirical rule.
- [x] 3.2 Run the full suite (`make test-logic` and `make test-gui`) and
  verify 0 failures before proposing archive.

## 4. Generalized engine table (scope A, after live validation)

- [x] 4.1 Generalize canvas measurement/placement from the two-column rule
  to the engine table model for any column count: span-1 column widths,
  spanning-cell deficit to the last spanned column, single-chip rows
  occupying only their column, `value_reserve` minimums (explicit value,
  else default 4 chars unless a column override exists), and effective
  align by starting column; verify with updated GUI measurement tests
  (aligned section width, 3-column section table width, single long chip
  inflating column 1) and `make test-gui` passing.
- [x] 4.2 Re-run `make test-logic` and `make test-gui` (0 failures) and
  re-validate the change with `openspec validate --strict`.
- [x] 4.3 Measure name-like metric chips by their mock value length in
  Labels mode (CPU_NAME realistic mock string) so long name rows inflate
  their column on canvas like the engine; verify with GUI test asserting
  the cpu_name chip width and `make test-gui` passing.
- [x] 4.4 Honour negative row gaps like the engine (canvas measure/paint
  no longer clamp RowGap to +2; step clamped at 0) and promote Row gap /
  Column gap from Section Advanced to the Section Basic group; verify
  with GUI test asserting section height under RowGap=-2 and
  `make test-gui` passing.
