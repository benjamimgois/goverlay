# Tasks

## 1. Monitor Refresh Rate & MangoHud Sync Helpers

- [x] 1.1 In `overlayunit.pas`, add `GetPrimaryMonitorRefreshHz: Integer` using Qt6 `QScreen_refreshRate` with safe `30..360 Hz` validation and `60 Hz` fallback.
- [x] 1.2 Add helper methods to read/write the active MangoHud engine's primary FPS limit (`GetActiveMangoHudMaxFps` / `SetActiveMangoHudMaxFps`), supporting MangoHud Classic (`FFpsLimitEdit`, first comma-separated entry) and MangoHud Next (`FpsLimit` via `FMangoHudNextUi`).

## 2. Radeon Chill-Style Profile Cards

- [x] 2.1 In `overlayunit.pas`, replace `FVkNemuPresetBtns[0..4]` with 4 responsive icon-and-label profile cards (`Gaming`, `eSports`, `Mobile`, `Custom`) showing dynamic FPS range subtitles computed from `GetPrimaryMonitorRefreshHz`.
- [x] 2.2 Implement `ChillProfileCardClick`, `DetectChillProfile`, and `UpdateChillProfileHighlight` so clicking a preset sets Min FPS, Max FPS, Timeout, Delay, Wake input, and Unfocused cap, while manual edits automatically switch highlight to `Custom`.

## 3. Unified Min/Max FPS Sliders & Discrete Warning

- [x] 3.1 Add `FFrameLimiterLimitsCard` directly below the profile cards with coupled `Min FPS` (`10..300`, vkNemu `VKNEMU_IDLE_FPS`) and `Max FPS` (`0..300`, `0 = Unlimited`, MangoHud `fps_limit`) `TTrackBar` sliders and `TSpinEdit` numeric inputs guarded by `FUpdatingChillLimits`.
- [x] 3.2 Implement coupled Radeon Chill clamping (`Max > 0`: raising `Min` raises `Max`; lowering `Max` lowers `Min`) and trigger auto-save on edits.
- [x] 3.3 Add the discrete warning label beneath `Max FPS` visible when `GOVERLAY_MANGOHUD=0` (`not FNavToolEnabled[0]`) and `Max FPS > 0`, advising the user to enable MangoHud in the Profile Hub.

## 4. Parameters, Flow Diagram & Reflow

- [x] 4.1 Keep `FFrameLimiterParamsCard` (Timeout, Wake on input, Resume delay, Limit unfocused — without duplicating the Min FPS spin edit) and `FVkNemuFlowCard` positioned below `FFrameLimiterLimitsCard`, updating `ReflowFrameLimiterTab` and theme styling for both light and dark themes.
- [x] 4.2 Update `UpdateVkNemuFlowDiagram` to reflect the configured `Max FPS` (`<= <Max> FPS` or `Unlimited`) in the Active Gameplay node in real time alongside `Min FPS` and `Timeout`.

## 5. Build & Verification

- [x] 5.1 Build Goverlay (`lazbuild goverlay.lpi --bm=Release --ws=qt6`) with zero errors and confirm no new warnings in touched units.
- [x] 5.2 Confirm `openspec validate "frame-limiter-chill-redesign"` passes and verify presets, coupled Min/Max sliders, MangoHud Classic/Next sync, disabled warning, and Flow Diagram updates.

## Workflow follow-up

- After implementation and verification complete, archive the change with `/openspec-archive-change`.
