# Design

## Context

See `proposal.md` for motivation and `specs/ui-interaction-performance/spec.md` plus `specs/tab-entrance-animation/spec.md` for the behavior contract.

Constraints observed in the codebase and on Steam Deck:

- Steam Game Mode runs Goverlay under gamescope/Xwayland with Qt6 `xcb` and raster widget painting; there is no GPU-accelerated Qt Quick path to enable.
- `SetNavActive` unconditionally calls `ApplyNavWidth`, which reflows all tabs including hidden ones (`sidebar_nav.pas`). Sidebar animation calls it again from a 12 ms timer for every width step.
- `TTabEntranceAnimator` moves individual panel controls and toggles `QWidget_setUpdatesEnabled` on their parent each tick, causing broad repaints (`tab_anim.pas`).
- `goverlayPaintBoxPaint` allocates a new sidebar-sized `TBitmap` per paint (`overlayunit.pas`).
- `HoverTimerTick` advances by a fixed step per tick and calls `ApplyCardBrightness`, which rebuilds the full cover bitmap pixel-by-pixel every frame (`overlayunit.pas`, `games_tab.pas`).
- Steam Game Mode exposes environment hints such as `DESKTOP_SESSION=gamescope-wayland`, `GAMESCOPE_WAYLAND_DISPLAY`, and `GAMESCOPE_STATS`.

## Goals / Non-Goals

**Goals:**

- Make sidebar section switches and sidebar collapse/expand complete in bounded wall-clock time, with no hidden-tab reflow and no duplicate setup work.
- Eliminate per-frame full bitmap reconstruction and full-sidebar bitmap allocation from animation paths.
- Bypass non-essential tab entrance motion in Game Mode / reduced-motion mode while preserving existing desktop visuals.
- Provide `GOVERLAY_PERF=1` telemetry to verify phase and frame timings without adding overhead in normal runs.
- Keep changes local to UI navigation, animation, painting, and tests; no config schema or gamepad behavior changes.

**Non-Goals:**

- Replacing Qt Widgets with Qt Quick or another renderer.
- Redesigning tabs, visual themes, sidebar layout, or animation aesthetics on desktop.
- Lazy-creating every tab or refactoring all tab initialization in this change.
- Accelerating unrelated background work (game discovery, cover downloads, update checks).

## Decisions

### 1. Separate sidebar chrome from tab content reflow

Split `ApplyNavWidth` into two responsibilities:

- **Chrome update**: move/resize the nav rail, its items, content panel, and overlays. Safe to run per animation tick.
- **Content reflow**: reflow the active tab only, and only when width actually changes or the tab becomes visible. Hidden tabs are marked dirty by width and reflowed on next show.

`SetNavActive` stops calling `ApplyNavWidth` when width is unchanged. During sidebar collapse/expand, set a flag that suppresses resize-triggered reflows from tab/scrollbox `OnResize` handlers; those handlers mark the active tab dirty instead. On animation settle, run one reflow for the active tab. `FormResize` still reflows the active tab, while hidden tabs defer.

*Alternative considered:* keep reflowing all tabs but throttle to every few ticks. Rejected because hidden-tab layout work is unnecessary and still scales with tab count.

### 2. Single owner for sidebar section preparation

Choose one path for destination setup per section switch (central dispatcher in `goverlayPageControlChange` / explicit section activation) and prevent the paired TabSheet `OnShow` callback from repeating the same reload/layout. Add a reentrancy/prepared guard around section activation; preserve refresh behavior when switching sub-tabs within the same section or when the active game context changes. Remove explicit duplicate show calls from sidebar click handlers where the page `OnShow` already owns the work.

*Alternative considered:* keep both callbacks and rely on per-function idempotency. Rejected because double disk config loads and almost all controls being reassigned/refreshed still cost time.

### 3. Elapsed-time animations with frame skipping

Introduce shared timing helpers (ease-out interpolation and progress from `GetTickCount64`) used by sidebar width animation and card hover.

- Sidebar animation stores start tick, start width, and target width; each tick computes width from elapsed/180 ms and skips directly to final when elapsed exceeds duration. Timer interval becomes ~16 ms, not 12 ms.
- Hover animation stores start tick and current expansion; each tick computes expansion from elapsed/~160 ms, skipping intermediate frames if delayed. Re-entering mid-animation starts from the current expansion.

*Alternative considered:* keep per-tick STEP/EASE but increase timer resolution. Rejected because wall-clock duration still scales with frame rate.

### 4. Bypass tab entrance motion in Game Mode / reduced motion

Add a cached `IsReducedMotionMode` check: true when `GOVERLAY_REDUCE_MOTION=1`, or when a gamescope/Steam Game Mode environment is detected (`GAMESCOPE_WAYLAND_DISPLAY` or `GAMESCOPE_STATS` non-empty, or `DESKTOP_SESSION` contains `gamescope`). `GOVERLAY_REDUCE_MOTION=1` also provides an explicit override and a deterministic test hook.

When active, `TriggerTabEntranceAnimation` and method-switch animation paths call `CancelAndSnap` and leave paint offsets at 0; no animation timer starts. Desktop behavior keeps the existing 180 ms stagger. In normal mode, animation progress remains elapsed-time based and updates positions only for the current elapsed frame.

*Alternative considered:* animate only the first visit per tab. Rejected because it still injects a slow animation at unpredictable times; Game Mode wants predictable immediate navigation. Desktop visuals remain unchanged.

### 5. Cache sidebar paint assets

Replace the per-paint background `TBitmap` allocation with direct canvas fill/lines. Cache the scaled thumbnail in a `TBitmap` keyed by source image generation, destination size, and collapsed state; invalidate when the thumbnail changes or the sidebar resizes. Avoid full sidebar invalidation when only hover state changes if not needed.

### 6. Remove per-frame cover bitmap work from hover

Hover path should not call `ApplyCardBrightness`. Covers already render at full brightness at load; `ApplyCardBrightness(..., 100)` was regenerating an identical bitmap every tick. Card hover will animate only bounds/scale from elapsed time and restore exact resting bounds once when done. Load-time calls that are no-ops at 100 may be simplified to reuse the existing bitmap, but hover must not touch pixels.

*Alternative considered:* precompute a dim bitmap per card once and crossfade. Deferred; current hover visual is just scale, and this add memory for no required behavior change.

### 7. Opt-in performance telemetry

Add a small `PerfLog` helper (in existing logging/util layer or `overlayunit`) that checks `GOVERLAY_PERF=1` once and, when enabled, appends `[PERF]` lines with monotonic timestamp, phase name, and duration to a dedicated file in the Goverlay config folder (and optionally stderr). Do not route it through `DbgLog`, which always writes `benchmark_debug.log`.

Emit records for:

- Sidebar click: header/state update, destination setup, layout, first event-loop idle after invalidation (first-paint approximation).
- Animation ticks: interval and elapsed for tab entrance, sidebar width, and card hover.
- Zoom/cache counters where useful (e.g., reflow target, paint cache hit/miss) only under `GOVERLAY_PERF=1`.

Normal runs pay only a cached boolean check; no per-frame string formatting or file I/O.

## Risks / Trade-offs

- **[Resize reflow suppression could leave a tab at a stale width]** → Track dirty width per tab and reflow on show and on animation settle; keep `FormResize` reflowing the active tab. Add GUI regression tests switching tabs after resize.
- **[Removing duplicate show calls could drop a required refresh]** → Audit each sidebar handler and `OnShow` callback before removal; preserve context-change and per-game config reload semantics; cover with logic/GUI tests for tab activation.
- **[Game Mode detection misses a gamescope variant]** → Combine env checks and expose `GOVERLAY_REDUCE_MOTION=1`; telemetry logs the detected mode so the Deck run can confirm bypass. If detection fails, elapsed-time animations still bound duration.
- **[Skipping entrance animation in Game Mode changes expected visual polish]** → Intentional trade-off per user report; desktop retains existing animations, and Game Mode prioritizes navigation responsiveness.
- **[Cached thumbnail stale after cover change or theme/layout change]** → Include source identity/size/collapsed state in cache key and invalidate explicitly on thumbnail update, collapse, and resize.
- **[Telemetry file I/O perturbs measurements]** → Only enabled by explicit env var; keep logging to small buffered append lines outside hot loops (per animation tick is acceptable only when enabled).

## Migration Plan

No data/config migration required. The new `GOVERLAY_PERF` and `GOVERLAY_REDUCE_MOTION` environment variables are optional diagnostics/overrides. Rollback is a normal revert of the code and tests; no persistent user state is changed.
