# Tasks

## 1. Performance telemetry

- [x] 1.1 Add a cached `GOVERLAY_PERF=1` performance logger that appends timestamped phase/frame records to a dedicated file in the Goverlay config folder without using `DbgLog`; verify with a test that enabled runs write records and disabled runs perform no file I/O/logging
- [x] 1.2 Instrument sidebar section switches (state/header update, destination setup, layout, first idle/paint approximation) and sidebar/tab/hover animation tick intervals; verify telemetry lines appear only with `GOVERLAY_PERF=1` and that normal GUI/logic suites remain clean

## 2. Sidebar navigation and reflow

- [x] 2.1 Split sidebar width application into chrome-only updates and active-content reflow; remove the unconditional `ApplyNavWidth` call from `SetNavActive`, suppress resize-triggered reflows during sidebar width transitions, and reflow only the active tab on settle; verify with GUI tests that section switches and sidebar collapse do not reflow hidden tabs and still settle the active tab at the final width
- [x] 2.2 Consolidate sidebar section preparation so each destination's config reload/show/layout runs once per switch despite TabSheet `OnShow` callbacks; verify with GUI tests covering section switches, sub-tab switching, and per-game/global context changes

## 3. Motion timing and Game Mode bypass

- [x] 3.1 Convert sidebar collapse/expand animation to elapsed-time progress (~180 ms, 16 ms timer, skip delayed frames) with chrome-only updates per tick and one final active-tab reflow; verify with a GUI test simulating delayed ticks that the animation reaches its target in bounded elapsed time and does not reflow hidden tabs
- [x] 3.2 Add cached reduced-motion/Game Mode detection (`GOVERLAY_REDUCE_MOTION=1` or gamescope environment indicators) and bypass tab entrance and method-switch animations by snapping to final layouts; verify with GUI tests that reduced-motion and simulated gamescope runs start no entrance timer, while normal desktop runs keep the existing entrance behavior
- [x] 3.3 Ensure non-bypassed tab/method entrance animation uses elapsed time and frame skipping so delayed frames settle within the 180 ms nominal duration; verify with GUI tests/timing assertions

## 4. Paint and hover caching

- [x] 4.1 Remove the per-paint sidebar background bitmap allocation in `goverlayPaintBoxPaint`, paint background directly, and cache the scaled sidebar thumbnail keyed by source/size/collapsed state; verify repeated sidebar paints reuse cache and invalidate on thumbnail/size/collapse change via GUI test or paint-counter test
- [x] 4.2 Convert Library card hover to elapsed-time scale interpolation and remove per-frame `ApplyCardBrightness`/cover bitmap reconstruction from hover enter/leave and previous-card reset; verify GUI tests that hover ends in bounded time, reuses existing cover imagery, and restores exact resting bounds

## 5. Integration and Steam Deck validation

- [x] 5.1 Run `make test-logic` and `make test-gui` (zero failures/errors) and `openspec validate improve-game-mode-ui-performance --strict`; record any pre-existing unrelated `make test-tzguard` environment failure separately
- [x] 5.2 Build the final binary/AppImage and deploy it for manual testing on the Steam Deck; run Game Mode with `GOVERLAY_PERF=1`, verify sidebar tab switches display promptly without full-tab stall, animations no longer stretch at 3–4 fps, and Library hover stays responsive; capture the perf log for comparison

## Workflow follow-up

- Update the task checkboxes and archive the OpenSpec change after Steam Deck manual validation and any requested follow-up tuning.
