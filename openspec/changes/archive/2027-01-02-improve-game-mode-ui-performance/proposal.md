# Proposal

## Why

In Steam Game Mode (`gamescope` / Xwayland), Goverlay's Qt6 widget UI renders through the software raster path and drops to roughly 3–4 fps during animations, while sidebar section changes can take 1–2 seconds to display the destination tab. The main causes are redundant full-application reflows on every navigation, widget-moving entrance animations that force broad repaints, per-tick rather than time-based animation progress, and per-frame cover bitmap reconstruction on Library hover. This makes gamepad and touch navigation feel unresponsive on Steam Deck.

## What Changes

- Add opt-in interaction performance telemetry (`GOVERLAY_PERF=1`) that reports phase timings for sidebar section switches and tab animation frame intervals, with zero overhead when disabled.
- Stop reflowing every tab when the sidebar width has not changed and stop reflowing hidden tabs during sidebar collapse/expand; perform a single active-tab layout pass when settling.
- Skip non-essential tab entrance animations in performance-constrained Game Mode and when reduced motion is requested; show the destination tab immediately at its final layout.
- Drive remaining animations (sidebar collapse/expand, card hover) from elapsed time rather than per-tick increments so their duration stays bounded when frames are dropped.
- Eliminate redundant config reload/show work and duplicate reflows on sidebar section switches, and avoid unnecessary per-frame Qt update churn.
- Cache sidebar background/thumbnail rendering instead of allocating a bitmap on each paint and remove per-frame cover bitmap reconstruction from Library card hover.

## Capabilities

### New Capabilities
- `ui-interaction-performance`: Bounded-cost sidebar navigation, tab activation, animation frame pacing, paint caching, and opt-in performance telemetry across the Goverlay UI.

### Modified Capabilities
- `tab-entrance-animation`: Entrance animations are bypassed in Game Mode / reduced-motion mode and remaining animation progress is time-based with frame skipping; sidebar section switches also avoid redundant all-tab reflow and duplicate setup work via the new interaction-performance capability.

## Impact

Affected code: `sidebar_nav.pas`, `tab_anim.pas`, `overlayunit.pas`, `games_tab.pas`, optionally `themeunit.pas` and GUI regression tests under `tests/gui`. No config format, gamepad mapping, or external tool integration behavior changes. Manual validation targets Steam Deck Game Mode, with desktop tests under `make test-logic` and `make test-gui`.
