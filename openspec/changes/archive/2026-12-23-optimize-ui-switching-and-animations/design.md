# Design

## Context

See [proposal.md](./proposal.md) for motivation. The investigation traced four root causes across Goverlay's LCL/Qt6 UI:

1. **Synchronous UI-thread stalls**: `ExecuteGUICommand` in `apputils.pas:349` executes `Sleep(200)` on the UI thread. `vkbasaltLabelClick` (`overlayunit.pas:2183`) calls `ExecuteGUICommand('killall vkcube ...')` right after setting `ActivePage := reshadeTabSheet` (even though `SetNavActive(2)` already calls non-blocking `StopCube`), and `StartCube` (`overlayunit.pas:5171`) also uses `ExecuteGUICommand`.
2. **Event cascades and late work on sidebar clicks**: `mangohudLabelClick`, `vkbasaltLabelClick`, `optiscalerLabelClick`, and `tweaksLabelClick` flip `TabVisible := False` across ~10–14 tabs without suppressing `goverlayPageControlChange`, perform heavy config load/reflow/banner updates after `ActivePage` changes, and do not call `TriggerTabEntranceAnimation` at the end. `SetNavActive` (`sidebar_nav.pas:1497`) also reloads sidebar PNG icons from disk via `LoadFromFile` on every click.
3. **Unbatched Qt updates and duplicate method-switch work**: None of the `Reflow*` routines use `DisableAutoSizing`/`EnableAutoSizing` or `QWidget_setUpdatesEnabled(False/True)`. `optiscalerRadioButtonClick` (`overlayunit.pas:6357-6393`) runs `ReflowOptiScalerTabNew(0)` twice and writes config synchronously before animating; `optiscalerLabelClick` (`overlayunit.pas:6855`) and `optiscalerTabSheetShow` (`overlayunit.pas:10340`) both call `CheckForUpdatesOnClick`; `ReflowOptiScalerTabNew` (`optiscaler_tab.pas:3432, 3447`) re-applies `StyleBitBtnTheme` on every reflow; `SetInterpolationMethod` (`lossless_scaling_tab.pas:1676-1683`) calls `UpdateStatusCard` twice (once via `UpdateDllStatus`) and starts animation before `ControlStateChange` / `SaveLosslessConfig`.
4. **Premature animation clock and resize collisions**: `TTabEntranceAnimator.SortAndStart` (`tab_anim.pas:154`) and `StartForPaintBox` (`tab_anim.pas:268`) record `FStartTick := GetTickCount64` synchronously before Qt paints the shifted frame, and `OsScrollBoxResize` / `LsScrollBoxResize` trigger full reflows that overwrite animated `Top` values if scrollbar visibility changes.

## Goals / Non-Goals

**Goals:**
- Make sidebar section switches (Games, MangoHud, Post Processing, Upscalers, Tweaks) non-blocking, single-pass, and consistently animated.
- Reduce Qt layout/repaint churn and eliminate duplicate work during OptiScaler, Frame Interpolation, and ReShade method switches.
- Guarantee the full 180 ms staggered rise-in animation is visible after heavy switches and protected from spurious scrollbox resize reflows.
- Preserve existing `GOVERLAY_TEST=1` instant-snap behavior, rapid-switch cancellation, and Designer tab exclusion.

**Non-Goals:**
- Redesigning the visual motion parameters (`TAB_ANIM_MS = 180`, `TAB_ANIM_RISE_PX = 16`, `TAB_ANIM_STAGGER_MS = 15`, cap 4).
- Replacing LCL/Qt widgets or changing configuration file formats.
- Changing non-animation functionality in `ExecuteGUICommand` for unrelated callers that may expect its behavior.

## Decisions

### 1. Non-blocking cube preview lifecycle (`overlayunit.pas`, `sidebar_nav.pas`, `apputils.pas`)
- Remove the redundant `ExecuteGUICommand('killall vkcube ...')` call in `vkbasaltLabelClick` (`overlayunit.pas:2183`), relying on `StopCube` already called by `SetNavActive(2)`.
- Update `StartCube` (`overlayunit.pas:5171`) to spawn cube preview processes asynchronously without `ExecuteGUICommand`'s `Sleep(200)` (e.g., via a dedicated non-blocking helper alongside `ExecuteGUICommand` using `TProcess` with no sleep).
- Cache loaded active/inactive sidebar PNG images in `TSidebarNavHelper` (`sidebar_nav.pas:1485-1498`) instead of calling `Picture.LoadFromFile` on every `SetNavActive`.
- *Alternative considered*: Removing `Sleep(200)` globally from `ExecuteGUICommand`. Rejected to avoid surprising unrelated callers outside navigation.

### 2. Single-pass sidebar switching with `FSwitchingNavSection` guard (`overlayunit.pas`)
- Add `FSwitchingNavSection: Boolean` on `Tgoverlayform` and return early from `goverlayPageControlChange` (`overlayunit.pas:10217`) when it is `True` (while still cancelling any prior animation).
- Wrap the `TabVisible` toggles and `ActivePage` assignments in `mangohudLabelClick`, `vkbasaltLabelClick`, `optiscalerLabelClick`, `tweaksLabelClick`, and `gamesLabelClick` in `FSwitchingNavSection := True; try ... finally FSwitchingNavSection := False; end;`.
- Perform target-tab setup, config loading, banner updates, and reflow once inside the handler, then call `TriggerTabEntranceAnimation` once at the very end.
- *Alternative considered*: Keeping implicit `OnChange` triggers and trying to reorder every `TabVisible` line. Rejected because LCL/Qt may still emit intermediate `OnChange` events depending on which tab was previously active.

### 3. Batched layout/paint updates and deduplicated method switches (`optiscaler_tab.pas`, `lossless_scaling_tab.pas`, `reshade_tab.pas`, `overlayunit.pas`)
- Wrap `ReflowOptiScalerTabNew` (`optiscaler_tab.pas:2554`), `ReflowLosslessScalingTab` (`lossless_scaling_tab.pas:4408`), and `ReflowReShadeTab` with `DisableAutoSizing`/`EnableAutoSizing` and `QWidget_setUpdatesEnabled(False/True)` on the scrollbox/background panel, guarded by `HandleAllocated` and `try..finally`.
- In `optiscalerRadioButtonClick` (`overlayunit.pas:6357-6393`), run `ReflowOptiScalerTabNew(0)` once after version/custom-build UI state is settled, skip re-applying `StyleBitBtnTheme` inside `ReflowOptiScalerTabNew` (`optiscaler_tab.pas:3432, 3447`) unless theme/style actually changed, and rely on `StartAutoSaveTimer` instead of synchronous `SaveOptiScalerConfig(True)` before animating.
- In `optiscalerLabelClick` (`overlayunit.pas:6855`) and `optiscalerTabSheetShow` (`overlayunit.pas:10340`), keep a single `CheckForUpdatesOnClick` trigger per switch.
- In `SetInterpolationMethod` (`lossless_scaling_tab.pas:1676-1683`) and `Method*Click` (`lossless_scaling_tab.pas:1377-1451`), remove the duplicate `UpdateStatusCard` call (already invoked by `UpdateDllStatus`), avoid redundant `QWidget_setStyleSheet` calls when validity/theme are unchanged, and trigger `AnimateTabMethodChange` after `ControlStateChange` (deferring synchronous `SaveLosslessConfig` via auto-save or post-animation).
- *Alternative considered*: Increasing `TAB_ANIM_MS` to hide the lag. Rejected because it makes fast tab switches feel sluggish without fixing the actual UI stalls and Qt repaint churn.

### 4. First-frame-safe `FStartTick` and `ScrollBox.OnResize` guard (`tab_anim.pas`, `optiscaler_tab.pas`, `lossless_scaling_tab.pas`)
- In `TTabEntranceAnimator.SortAndStart` and `StartForPaintBox` (`tab_anim.pas`), place controls/offset at `+TAB_ANIM_RISE_PX`, set `FStartTick := 0`, and on the first `OnTick` when `FStartTick = 0` set `FStartTick := GetTickCount64` and return immediately. This guarantees frame 0 renders shifted before elapsed time begins advancing.
- Track the last reflowed width on OptiScaler and Lossless scrollboxes and guard `OsScrollBoxResize` (`optiscaler_tab.pas:3457`) and `LsScrollBoxResize` (`lossless_scaling_tab.pas:4402`) so that when `FTabAnimator.Active` is `True` and `ClientWidth` has not meaningfully changed, reflow is skipped (or deferred until animation ends) instead of snapping animating cards back to resting positions. Adding `TAB_ANIM_RISE_PX` bottom headroom to `BgPanel` height avoids transient scrollbar churn during the rise-in.
- *Alternative considered*: Calling `Application.ProcessMessages` before starting the timer. Rejected because re-entrant message pumping during click handlers risks race conditions on rapid switching.

## Risks / Trade-offs

- **[Risk] Deferred `SaveOptiScalerConfig` / `SaveLosslessConfig` on method click might leave config unsaved if user exits within the auto-save window** → Mitigation: Ensure the existing `StartAutoSaveTimer` delay is short and that closing the app/switching context flushes pending saves as already handled by Goverlay's auto-save lifecycle.
- **[Risk] Suppressing `goverlayPageControlChange` via `FSwitchingNavSection` could accidentally skip a tab's `Show` initialization** → Mitigation: Explicitly invoke the target tab's setup/load/reflow helper once inside each sidebar click handler before calling `TriggerTabEntranceAnimation`, and always clear `FSwitchingNavSection` in a `try..finally` block.
- **[Risk] Leaving `QWidget_setUpdatesEnabled(False)` stuck if an exception occurs during reflow** → Mitigation: Always pair `setUpdatesEnabled(False)` and `DisableAutoSizing` inside `try..finally` blocks restoring both unconditionally.
- **[Risk] Skipping `OsScrollBoxResize`/`LsScrollBoxResize` during animation could delay layout response if the user actually resizes the window mid-animation** → Mitigation: Only skip when `ClientWidth` is unchanged (scrollbar height churn); if `ClientWidth` changes meaningfully, cancel/snap the animation and reflow immediately.
