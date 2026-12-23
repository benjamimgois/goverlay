# Proposal

## Why

Switching between tabs within a section displays Goverlay's 180 ms staggered card rise-in animation clearly, but clicking sidebar navigation items (MangoHud, Post Processing, Upscalers, Tweaks) or switching Methods in OptiScaler and Frame Interpolation feels sluggish and skips the visible animation. Synchronous UI-thread stalls (including a 200 ms sleep), unbatched Qt layout/repaint churn, duplicate reflows/I/O, and starting the animation clock before the first frame paints cause the 180 ms animation to finish—or get overwritten by a resize reflow—before the user sees it.

## What Changes

- **Non-blocking sidebar section switches**: Remove synchronous `Sleep(200)` stalls during sidebar navigation (`vkbasaltLabelClick` and `StartCube`), suppress intermediate `PageControl.OnChange` callbacks while toggling `TabVisible`, perform target-tab load/reflow once, cache sidebar PNG icons in memory, and trigger the entrance animation once at the end of the switch.
- **Batched layout updates and deduplicated method switches**: Batch LCL/Qt layout and paint updates (`DisableAutoSizing`/`EnableAutoSizing` and `QWidget_setUpdatesEnabled(False/True)`) during `Reflow*` passes on OptiScaler, Frame Interpolation, and ReShade; eliminate duplicate reflow, status-update, update-check, stylesheet, and synchronous config-save work inside method/section click handlers.
- **First-frame-safe entrance animation and resize guard**: Defer `TTabEntranceAnimator`'s start timestamp (`FStartTick`) to the first timer tick after the initial `+16 px` frame is queued for Qt paint, and guard `ScrollBox.OnResize` reflows during active entrance animations so scrollbar toggling cannot snap animating cards back to their resting positions mid-animation.

## Capabilities

### New Capabilities

_(none)_

### Modified Capabilities

- `tab-entrance-animation`: Require the entrance animation clock to start on the first timer tick after initial paint queueing, require sidebar section switches to suppress intermediate `OnChange` churn and run non-blocking single-pass setup before animating, and require batched layout updates with resize-safe protection during card-based tab and method switches.

## Impact

- `tab_anim.pas`: Deferred `FStartTick` initialization on the first timer tick for both card-panel and `TPaintBox` animations.
- `overlayunit.pas`: `FSwitchingNavSection` guard in `goverlayPageControlChange`, single-pass sidebar click handlers, non-blocking `StartCube`, removal of redundant `ExecuteGUICommand` in `vkbasaltLabelClick`, and deduplicated `optiscalerRadioButtonClick` / `optiscalerLabelClick` / `optiscalerTabSheetShow` work.
- `sidebar_nav.pas`: In-memory caching of active/inactive sidebar PNG icons instead of repeated `LoadFromFile`.
- `apputils.pas`: Non-blocking launch path for cube preview (avoiding `ExecuteGUICommand`'s `Sleep(200)` on the UI thread).
- `optiscaler_tab.pas`, `lossless_scaling_tab.pas`, `reshade_tab.pas`: Layout/paint batching around `Reflow*`, deduplicated stylesheet/status/save work on method switches, and `ScrollBox.OnResize` guards while `FTabAnimator.Active` is true.
