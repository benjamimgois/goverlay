# Proposal

## Why

The Designer status footer uses absolute coordinates for every control, so
at narrower canvas widths its labels clip (the autosave hint is cut off
mid-word), and it carries two divergent autosave indications: a static
"changes apply live" text in the footer that never reflects pending/saved
state, and the real state in the top toolbar, which disappears at narrow
widths. The breadcrumb wastes fixed slots on empty levels, conveys the
active level by bold only, and the Labels/Values toggle has no visible
label or keyboard shortcut.

## What Changes

- Status footer becomes responsive: elastic breadcrumb at left, Canvas
  text toggle anchored after it, flexible live-status label, document
  counts at right — no clipping at any width (overflow truncates with a
  full-text hint instead).
- Autosave state becomes a single dynamic indicator in the footer
  (pending → saving → saved with time, accent when saved); the toolbar
  autosave label is removed. Custom YAML shows one short canonical
  warning in footer and Settings.
- New read-only document counts in the footer (`N win · N sec · N rows ·
  N chips`), updated on every mutation/selection change.
- Breadcrumb: empty levels hidden, active level in accent bold, full
  path in hints, click only on populated segments.
- Labels/Values toggle gains a visible "Canvas text:" label and a
  Ctrl+T shortcut while the Designer is the active page.
- Footer gains a 1px top divider matching the toolbar. Zoom, canvas
  resolution, undo/redo and preview state stay where they are (toolbar /
  floating dock) — no duplication.
- **BREAKING** (minor): the autosave status moves from the top toolbar
  to the status footer; scripts/tests referencing the toolbar label must
  use the footer indicator.

## Capabilities

### New Capabilities

<!-- none -->

### Modified Capabilities

- `mangohud-next-config-and-ui`: WYSIWYG/toolbar requirement (autosave
  status leaves the toolbar), Live-change status disclosure (dynamic
  footer indicator as single source), Labels/Values text modes
  (visible label + Ctrl+T), plus an added footer-composition requirement
  (responsive layout, breadcrumb behaviour, document counts).

## Impact

- Affected code: `mangohud_next_ui.pas` only — `FStatusPanel` children
  layout (`LayoutStatusBar`, called from `Reflow`/`UpdateStatusFooter`),
  `ShowSaveState` rerouted to the footer label, `UpdateStatusFooter`
  (counts, breadcrumb visibility/colours), `AppKeyDownHook` (Ctrl+T),
  toolbar save label hidden/removed from layout.
- No model, persistence, YAML or canvas changes. Public helper
  properties and tab sheets unchanged; GUI tests gain footer assertions
  via new public read-only accessors.
