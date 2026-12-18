# Design

## Context

See proposal.md. Current state:

- `MockTextForChip` (`mangohud_next_designer_canvas.pas:244-300`) maps metric keys to example values and applies `FormatStr` heuristics (`GPU…` → `GPU 68%`); `MeasureDesignerChip` (`:302-344`) sizes chips from that text. Both are used by the editor render and by `RenderPreviewPng`, which shares `RenderDocToCanvas`.
- Identity already exists: `TMhChip.DisplayLabel` (`mangohud_next_designer_model.pas:858-882`) returns the catalog title for metric chips and kind-based labels otherwise; the status footer breadcrumb already displays it.
- Canvas interaction state lives in `TMhDesignerCanvas` (selection tuple, drag flags); `PaintBoxMouseMove` currently handles only drag branches, and hit boxes from the last paint are cached (`FChipBoxes` etc.), making hover hit-testing free.
- Precedents from `designer-shell-refresh`: token-based canvas painting (`DesignerTokens`), dimension label painting (`DrawDimLabel`), segmented pill styling (`UpdateSegmentStates` in `mangohud_next_ui.pas`), zoom change event (`OnZoomChanged`) as the template for mode-change notification, and footer controls (zoom label) as the placement pattern.
- Anchored recalculation (`RecalculateAnchoredWindows`, canvas) calls the Measure functions and mutates window positions on resolution change — it must stay mock-based regardless of editor mode.

## Goals / Non-Goals

**Goals:**
- Metric chips identifiable at a glance in the editor (Labels default), with one-click return to mock values (Values) via a persisted footer toggle.
- Hover tag: name + example value, no layout shift, suppressed during drags and when both texts are equal.
- Zero effect on saved documents, preview PNGs, anchor positions, and shipped YAML.

**Non-Goals:**
- Per-chip modes, real telemetry, format-string redesign, or changes to non-metric chip rendering (graph/progress visuals stay identical; they only gain hover identity via DisplayLabel).

## Decisions

**D1 — Mode lives on the canvas, persisted in config.**
`TMhDesignerCanvas` gains `TCanvasTextMode = (ctmLabels, ctmValues)`, property `CanvasTextMode`, setter that invalidates + fires `OnTextModeChanged` (mirroring `OnZoomChanged`). UI persists it in a new `TMangoHudNextConfig` field (`DesignerCanvasTextMode`, INI `Visual` section, default Labels) following the panel-visibility pattern from `designer-beginner-canvas-first`.

**D2 — One text-source function; measure follows display in editor only.**
Add `CanvasTextForChip(AChip, AMode)`: Labels+metric → `DisplayLabel`; Values → `MockTextForChip`; non-metric kinds → `MockTextForChip` (unchanged in both modes). Thread an `AMode` parameter through `MeasureDesignerChip/Section/Window` (call sites are canvas-internal; audit before changing signatures). Editor render passes the current mode; `RecalculateAnchoredWindows` always passes Values; `RenderPreviewPng` always passes Values (explicit parameter, not the `ACaptureHitBoxes` overload trick). Chip widths therefore differ per mode in the editor only — expected and accepted.

**D3 — Footer segmented toggle reuses pill styling.**
`Labels|Values` two-button pill in the status footer next to the zoom label, styled/active-synced by the same mechanism as zoom pills (`UpdateSegmentStates` extension or sibling routine). Clicking either side calls the canvas setter; the change event re-syncs pills + canvas.

**D4 — Hover state on canvas, tag drawn in render.**
Add hover tuple fields (win/sec/row/chip, -1 = none). `PaintBoxMouseMove` no-drag branch hit-tests and updates hover only on change (invalidate then); drag start/end clears hover. Render draws the tag last (above overlays): text = `Name · Example` with the inactive representation emphasized after the separator; position clamped inside the viewport (reuse `DrawDimLabel` generalized to arbitrary text/anchor rect). Equal texts suppress the tag. A public `HoverAt(X, Y): Boolean` wrapper (same code path as mouse move) makes the behavior GUI-testable.

**D5 — FormatStr applies only in Values mode.**
In Labels mode metric chips show the catalog title regardless of `FormatStr` (identity), losing the format preview in the editor; Values mode and preview PNG keep today's `FormatStr` heuristics untouched.

## Risks / Trade-offs

- [Measure signature threading touches many call sites] → Audit all callers first (canvas-internal per current grep); anchor recalc and preview pinned to Values by explicit argument.
- [Hover invalidations on every mouse move] → Only invalidate when the hover tuple changes; hit boxes are already cached from paint.
- [Label widths overflow viewport in Labels mode for mock-sized windows] → Editor-only presentation; positions unchanged, toggling back restores. Accept transient overflow (canvas already clips viewport content by design).
- [Mode default change surprises existing users] → Labels is the approved beginner-first default; Values is one click away and persisted.
