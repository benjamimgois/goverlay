# Design

## Context

See `proposal.md`. Current implementation (`mangohud_next_ui.pas`):

- `FStatusPanel` (28px, alBottom in `FCanvasPanel`) children are placed
  once with `SetBounds`: breadcrumb labels `8+i*118` w112, mode buttons
  at x478/536, live label at x676 w300, restore button alRight. Nothing
  repositions them on resize; `Reflow` only handles presets tab.
- Save state has two writers: `ShowSaveState` updates the toolbar
  `FSaveStateLbl` (hidden below 560px toolbar width in
  `LayoutDesignerToolbar`), while `UpdateStatusFooter` writes a static
  caption into the footer live label on every selection change.
- `UpdateStatusFooter` already runs on selection/mutation via canvas
  callbacks, making it the natural home for counts and breadcrumb state.
- The floating dock (Preview/Apply, `floating_dock.pas`) is a separate
  layer of the main form, not part of the footer; untouched.

## Goals / Non-Goals

**Goals:** responsive footer with no clipped controls; footer as the
single autosave indicator; document counts; honest breadcrumb.

**Non-Goals:** duplicating zoom/resolution/undo/preview in the footer;
changing dock behaviour; changing canvas interactions beyond Ctrl+T.

## Decisions

### LayoutStatusBar owns all footer geometry

New `LayoutStatusBar` method computes positions from
`FStatusPanel.ClientWidth` and is called from `Reflow` (resize/tab
enter), `UpdateStatusFooter` (visibility changes), and after
restore-button visibility flips. Left-to-right budget: breadcrumb
segs share the elastic remainder (only visible segs count; each clamped
64–150px), then `Canvas text:` micro-label (~66px) + Labels/Values
buttons (fixed 56/58), then live label flexible (clamped 110–240px),
then counts label (fixed ~176px, hidden below a width threshold), then
restore button (alRight, 170px when visible — layout reserves its space
only when visible). Overflow order when shrinking: breadcrumb seg
widths, then live label, then counts hidden; toggle and restore never
hide. Labels get `Hint` = full text wherever truncation is possible.

### Single-source save state in the footer

`ShowSaveState(caption, saved)` stores the last args in fields and
repaints the **footer** live label (accent when saved, muted when
pending); the toolbar `FSaveStateLbl` is hidden permanently (creation
sets `Visible=False`, toolbar layout stops showing it). Default caption
before any save: `● Autosave` muted. `UpdateStatusFooter` no longer
writes the live caption except to re-assert the Custom YAML warning
state; a small `UpdateStatusLiveLabel` centralises: CustomYaml →
short warning `⚠ Custom YAML — edits not saved to HUD` (hint:
`Custom YAML active — Designer edits are not saved to the HUD.`)
with amber/muted styling, else last save-state caption. Settings'
Custom YAML status text adopts the same canonical short wording.

### Counts and breadcrumb in UpdateStatusFooter

Counts iterate the designer doc (windows→sections→rows→chips), format
`%d win · %d sec · %d rows · %d chips`. Breadcrumb: segments beyond the
populated depth get `Visible=False` and empty caption; populated ones
`Visible=True`, `Hint` = full segment text, font bold+accent colour for
the active level (tokens accent), muted otherwise. `StatusSegClick`
early-exits on empty caption. `ApplyTheme` re-runs
`UpdateStatusFooter` so seg colours follow the theme.

### Ctrl+T in AppKeyDownHook

In the existing hook (Designer page active, text-entry guard already
present): `Key = Ord('T')` with `ssCtrl` toggles via the same path as
`TextModeBtnClick` (delegate to the opposite button's handler), consumes
the key. No canvas-unit changes.

### Divider

`FStatusPanel.OnPaint` draws a 1px top line in the token border colour
(matching toolbar painting), panel colour unchanged.

## Risks / Trade-offs

- [Toolbar save label removed: muscle memory / narrow-window density]
  → Footer is always visible under the canvas; strictly more stable.
- [LayoutStatusBar called from multiple paths could fight `Reflow`]
  → Single writer for footer geometry; `Reflow` only calls it.
- [Counts iteration cost per selection change] → Documents are small
  (hundreds of chips max); negligible.
- [Ctrl+T conflicts] → Guarded by active-page + text-entry checks;
  falls through to previous handler first, matching existing keys.

## Migration Plan

Palette/footer-local change; no persisted format changes. Rollback =
revert; toolbar label logic is additive-hidden, not deleted, easing
revert of `ShowSaveState` routing.

## Open Questions

- None blocking. Whether counts belong in the footer vs. Presets tab is
  settled by the proposal (footer, read-only).
