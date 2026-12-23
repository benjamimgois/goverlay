# Tasks

## 1. Core Animator Unit

- [x] 1.1 Create `tab_anim.pas` implementing `TTabEntranceAnimator` with mural motion constants (`ANIM_MS = 180`, `INTERVAL_MS = 16`, `RISE_PX = 16`, `STAGGER_MS = 15`, `MAX_STAGGER_IDX = 4`, cubic ease-out), `StartForCards` (viewport filtering, `(Top, Left)` sorting, `Align = alNone` guard), `StartForPaintBox` (vertical offset callback + `Invalidate`), `CancelAndSnap`, and `GOVERLAY_TEST=1` instant-snap bypass. Verify `tab_anim.pas` compiles cleanly in the project build.
- [x] 1.2 Register `tab_anim.pas` in `goverlay.lpi` (and `uses` clauses as needed) and verify the project compiles cleanly with `lazbuild`.

## 2. Tab Integration

- [x] 2.1 Integrate `FTabAnimator` and `FLastAnimatedTab` into `overlayunit.pas`: create/destroy with `Tgoverlayform`, call `CancelAndSnap` on `FormResize` and at the top of `goverlayPageControlChange`, and trigger the entrance animation after each tab's `OnShow`/`Reflow*` finishes only when `ActivePage` changed. Verify card-based tabs (Home, Games, MangoHud Classic tabs, MangoHud Next Settings, vkBasalt, ReShade, vkSumi, OptiScaler, Lossless Scaling) animate on switch and do not re-animate on same-tab context reloads.
- [x] 2.2 Wire `TPaintBox` vertical entrance offset support in `tweaks_md3.pas` (`TweaksMD3Paint` and `ArgsMD3Paint`) and connect `tweaksTabSheet` / `launchArgsTabSheet` to `FTabAnimator.StartForPaintBox`. Verify both tabs rise smoothly by 16 px over 180 ms and snap cleanly to offset 0.
- [x] 2.3 Coordinate `nextPresetTabSheet` with `FMuralAnimTimer` in `mangohud_next_ui.pas` / `overlayunit.pas` so timers never compete, and explicitly skip `nextDesignerTabSheet`. Verify switching to Designer renders immediately and switching to Themes causes no conflicting card bounds updates.
- [x] 2.4 Trigger `TriggerTabEntranceAnimation` explicitly after programmatic tab activation in `gamesLabelClick` (with width-change guard in `GamesScrollBoxResize`) and `home_tab.pas`, and add `AnimateTabMethodChange` (`StartForTab` with `AExcludeCtrl`) on ReShade, OptiScaler, and Frame Interpolation method switches keeping each Method card stationary. Verify `lazbuild` compiles cleanly and `openspec validate --strict` passes.

## 3. Verification

- [x] 3.1 Build and run existing logic/GUI test suites with `GOVERLAY_TEST=1` to confirm instant-snap bypass keeps all GUI tests passing without regressions.
- [x] 3.2 Manually inspect rapid tab switching, window resize mid-animation, Games tab scrolling/switching, Tweaks/Launch Options paint offsets, Themes mural coordination, and Designer exclusion to verify zero stuck offsets or layout glitches.
