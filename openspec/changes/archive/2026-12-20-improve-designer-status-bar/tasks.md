# Tasks

## 1. Responsive footer layout

- [x] 1.1 Add `LayoutStatusBar` computing footer geometry from panel width (elastic breadcrumb over visible segs, Canvas text micro-label + toggle fixed, flexible live label, counts fixed/hideable, restore space reserved only when visible), called from `Reflow` and `UpdateStatusFooter`; add 1px top divider paint. Verify in GUI tests that at a reduced form width all footer controls remain visible/clickable and no sibling overlaps (via new public geometry accessors if needed).
- [x] 1.2 Remove fixed `SetBounds` dependence for footer children at creation (initial bounds may remain as placeholders until first layout); verify Designer opens correctly at default and narrow sizes in GUI tests.

## 2. Single-source autosave indicator

- [x] 2.1 Reroute `ShowSaveState` to the footer live label (store last caption/saved flag, accent when saved); hide toolbar `FSaveStateLbl` permanently and stop its layout visibility toggling. Verify in GUI tests: after a mutation + autosave flush, toolbar label is hidden and footer shows the saved caption with time.
- [x] 2.2 Replace static footer captions in `UpdateStatusFooter` with `UpdateStatusLiveLabel`: default `● Autosave`, pending/saved from stored state, Custom YAML short warning `⚠ Custom YAML — edits not saved to HUD` with full-text hint; align Settings Custom YAML status wording to the same canonical short text. Verify in GUI tests for both normal and Custom YAML modes.

## 3. Breadcrumb and counts

- [x] 3.1 Breadcrumb: hide empty segments, active segment accent+bold (others muted), Hint = full segment text, click guard on empty caption, re-assert colours in `ApplyTheme`. Verify in GUI tests: window-only selection shows exactly one visible segment; selecting a chip shows four.
- [x] 3.2 Add read-only counts label (`N win · N sec · N rows · N chips`) updated in `UpdateStatusFooter` on every mutation/selection refresh. Verify in GUI tests: counts increase by the inserted chip/row/window after `InsertPaletteChip` and decrease after delete.

## 4. Canvas text toggle affordances

- [x] 4.1 Add visible `Canvas text:` micro-label before Labels/Values in the footer (positioned by `LayoutStatusBar`). Verify visually via GUI test presence of the label component/caption.
- [x] 4.2 Add Ctrl+T handling in `AppKeyDownHook` (Designer page active, text-entry guard) toggling Labels/Values through the existing mode path. Verify in GUI tests: Ctrl+T flips `CanvasCtrl.CanvasTextMode` and the persisted `DesignerCanvasTextMode`.

## 5. Regression

- [x] 5.1 Run `make test-logic` and `make test-gui`; both must pass with 0 failures (existing Label/Values, autosave, dock and discovery tests included).
- [x] 5.2 Manual visual check at default and narrow widths: no clipped footer text, divider visible, counts readable, restore button only on empty document; YAML output for an existing layout unchanged. (Layout/counts/live-state asserted numerically in GUI tests; YAML covered by existing logic tests. Eyeball pass at narrow width left to the user — headless screenshot not feasible here.)

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Verify the archived result.
