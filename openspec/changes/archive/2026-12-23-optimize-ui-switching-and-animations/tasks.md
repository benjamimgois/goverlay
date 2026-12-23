# Tasks

## 1. Non-blocking cube preview and sidebar icon caching

- [x] 1.1 Remove the redundant `ExecuteGUICommand('killall vkcube ...')` call from `vkbasaltLabelClick` in `overlayunit.pas` (relying on `StopCube` already called by `SetNavActive(2)`), and verify switching to Post Processing no longer triggers a 200 ms `Sleep`.
- [x] 1.2 Add a non-blocking launch path in `apputils.pas` (without `Sleep(200)`) and switch `StartCube` in `overlayunit.pas` to use it, verifying MangoHud auto-launch still spawns PasCube/vkcube without blocking the UI thread.
- [x] 1.3 Cache active and inactive sidebar PNG icon pictures in `TSidebarNavHelper` (`sidebar_nav.pas`) so `SetNavActive` does not call `Picture.LoadFromFile` on every click, and verify sidebar icons still toggle active/inactive states correctly.

## 2. Single-pass sidebar navigation

- [x] 2.1 Add a `FSwitchingNavSection: Boolean` guard on `Tgoverlayform` and check it at the top of `goverlayPageControlChange` in `overlayunit.pas` (still cancelling any active animation), verifying `OnChange` does not fire redundantly during programmatic `TabVisible` updates.
- [x] 2.2 Wrap `TabVisible` updates and `ActivePage` assignments in `mangohudLabelClick`, `vkbasaltLabelClick`, `optiscalerLabelClick`, `tweaksLabelClick`, and `gamesLabelClick` with `FSwitchingNavSection := True ... finally FSwitchingNavSection := False`, run each target tab's load/reflow/banner update once, and call `TriggerTabEntranceAnimation` once at the end; verify each sidebar click switches sections cleanly and triggers a single entrance animation.

## 3. First-frame-safe animator and scrollbox resize guard

- [x] 3.1 Update `TTabEntranceAnimator.SortAndStart` and `StartForPaintBox` in `tab_anim.pas` to initialize `FStartTick := 0` and capture `FStartTick := GetTickCount64` on the first `OnTick` (returning immediately so the initial `+16 px` frame renders first), verifying `GOVERLAY_TEST=1` still snaps immediately and rapid switching still cancels cleanly.
- [x] 3.2 Guard `OsScrollBoxResize` (`optiscaler_tab.pas`) and `LsScrollBoxResize` (`lossless_scaling_tab.pas`) to skip reflow when `FTabAnimator.Active` is true and `ClientWidth` has not meaningfully changed (cancelling/snapping and reflowing on real width changes), and add `TAB_ANIM_RISE_PX` bottom headroom on `BgPanel` height; verify scrollbar toggling mid-animation does not snap animating cards back to resting positions.

## 4. Batched layout updates and deduplicated method switches

- [x] 4.1 Wrap `ReflowOptiScalerTabNew` (`optiscaler_tab.pas`), `ReflowLosslessScalingTab` (`lossless_scaling_tab.pas`), and `ReflowReShadeTab` (`reshade_tab.pas`) with `DisableAutoSizing`/`EnableAutoSizing` and `QWidget_setUpdatesEnabled(False/True)` inside `try..finally` blocks (guarded by `HandleAllocated`), verifying all three tabs render cleanly with no stuck repaint suspension.
- [x] 4.2 Deduplicate `optiscalerRadioButtonClick` (`overlayunit.pas`) to run `ReflowOptiScalerTabNew(0)` once, skip redundant `StyleBitBtnTheme` calls inside `ReflowOptiScalerTabNew` (`optiscaler_tab.pas`) when style/theme is unchanged, rely on `StartAutoSaveTimer` instead of synchronous `SaveOptiScalerConfig(True)` before animating, and eliminate the duplicate `CheckForUpdatesOnClick` between `optiscalerLabelClick` and `optiscalerTabSheetShow`; verify OptiScaler method switching persists config and updates UI correctly.
- [x] 4.3 Deduplicate `SetInterpolationMethod` and `Method*Click` (`lossless_scaling_tab.pas`) by removing the redundant `UpdateStatusCard` call after `UpdateDllStatus`, skipping redundant `QWidget_setStyleSheet` calls when validity/theme is unchanged, and triggering `AnimateTabMethodChange` after `ControlStateChange` (deferring synchronous `SaveLosslessConfig` via auto-save or post-animation); verify Frame Interpolation method switching updates status/UI and persists config correctly.

## 5. Build and integration verification

- [x] 5.1 Build Goverlay (`make` or `lazbuild`) with zero compilation errors and run the automated GUI test suite with `GOVERLAY_TEST=1`, verifying all animation-bypass and tab/method switch assertions pass.
- [x] 5.2 Manually verify in the running app that switching sidebar items (Games, MangoHud, Post Processing, Upscalers, Tweaks) and switching Methods in OptiScaler, Frame Interpolation, and ReShade displays the full smooth 180 ms staggered card rise-in animation.

## Workflow follow-up

- Review and implement this change via `/openspec-apply-change optimize-ui-switching-and-animations`.
- Archive the change after implementation and verification are complete.
