# Tasks

## 1. Frame Limiter Sub-Tab & vkNemu Migration

- [x] 1.1 Dynamically create `frameLimiterTabSheet: TTabSheet` (`Caption := 'Frame Limiter'`) on `goverlayPageControl` positioned after `losslessScalingTabSheet`; show it in `optiscalerLabelClick` and hide it in all other top-level navigation handlers (`gamesLabelClick`, `mangohudLabelClick`, `vkbasaltLabelClick`, `tweaksLabelClick`, `GlobalLogoClick`, `goverlayPaintBoxMouseUp`, `ShowHomeTab`).
- [x] 1.2 Reparent `FVkNemuSec` (all vkNemu controls and `FVkNemuFlowCard`) from MangoHud Classic's `performanceTabSheet` into `frameLimiterTabSheet` with theme background (`AddNavyBgToTab`), scroll/resize support, and remove vkNemu spacing from `performanceTabSheet`; verify vkNemu is visible and editable even when MangoHud Next is active.
- [x] 1.3 Ensure `TriggerTabEntranceAnimation` / `FTabAnimator.StartForTab` animates `frameLimiterTabSheet` when selected and confirm `FVkNemuSec` dimming/flow updates continue working identically.

## 2. Sidebar Aggregate Synchronization

- [x] 2.1 Update `TSidebarNavHelper.GetGameToolEnabled` and `SetGameToolEnabled` in `sidebar_nav.pas` so **Post processing** (`AToolIdx = 1`) includes `GOVERLAY_VKSUMI` and **Upscalers** (`AToolIdx = 2`) includes `GOVERLAY_VKNEMU`.

## 3. Monochrome Frame Generation Icon

- [x] 3.1 Create a crisp 64×64 white-on-transparent monochrome PNG icon at `assets/icons/framegen-active.png` matching the style and weight of `mango-active.png`, `speedometer.png`, and `scale-up2-active.png`.

## 4. Profile Hub Refactor

- [x] 4.1 Update `goverlay_strings.pas` with updated section titles (`Monitoring`, `Upscaling, Frame Gen & Limiter`) and row labels (`Post-Processing`, `vkSumi`).
- [x] 4.2 Refactor `game_hub.pas` (`THubToolKey`, sections, icons, summary readers, quick toggles, and direct navigation):
  - Use `framegen-active.png` for Frame Generation.
  - Move `vkNemu (Frame Limiter)` into `Upscaling, Frame Gen & Limiter` and navigate row clicks to `optiscalerLabelClick(nil)` + `frameLimiterTabSheet`.
  - Merge ReShade/vkBasalt/vkPost into a single mutually exclusive `Post-Processing` row (showing active method badge & summary; quick toggle enables/disables active method; row click navigates to active sub-tab).
  - Add an independent `vkSumi` row bound to `GOVERLAY_VKSUMI` (row click navigates to `vkbasaltLabelClick(nil)` + `vksumiTabSheet`).

## 5. Verification

- [x] 5.1 Build Goverlay (`lazbuild goverlay.lpi --bm=Release --ws=qt6`) and confirm exit code 0 with zero new compilation errors.
- [x] 5.2 Manually verify: `Upscalers → Frame Limiter` works in both MangoHud Classic and Next; sidebar indicators reflect `GOVERLAY_VKNEMU` and `GOVERLAY_VKSUMI`; Frame Generation uses the new monochrome icon in the Hub; Post-Processing toggles ReShade/vkBasalt/vkPost together while `vkSumi` toggles independently.
