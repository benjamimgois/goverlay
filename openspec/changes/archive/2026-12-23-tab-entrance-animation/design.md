# Design

## Context

See [proposal.md](proposal.md) for motivation and scope.

Goverlay's `goverlayPageControl` hosts tabs with three distinct structural patterns:
1. **ScrollBox -> inner wrapper -> `TPanel` cards (`Align = alNone`)**: Home, Games, MangoHud Classic (`preset`, `visual`, `performance`, `metrics`, `extras`), MangoHud Next Settings, vkBasalt, ReShade, vkSumi, OptiScaler, and Lossless Scaling (plus Benchmarks if card-based).
2. **Custom-painted `TPaintBox` (`Align = alClient`)**: `tweaksTabSheet` (`FTweaksPaintBox`) and `launchArgsTabSheet` (`FArgsPaintBox`) rendered in `tweaks_md3.pas`.
3. **Special tabs**:
   - `nextPresetTabSheet`: already owns `FMuralAnimTimer` (180 ms, 16 ms tick, 16 px rise-in, cubic ease-out, 15 ms stagger capped at index 4) inside `mangohud_next_ui.pas`.
   - `nextDesignerTabSheet`: interactive designer canvas with anchored side panels (`alClient`/`alLeft`/`alRight`).

In `overlayunit.pas`, `goverlayPageControlChange` triggers each tab's `OnShow` / `Reflow*` routine before presenting the page.

## Goals / Non-Goals

**Goals:**
- Centralize tab entrance animation in one small, reusable unit (`tab_anim.pas`) with zero duplicated `TTimer` instances across tab helpers.
- Reproduce the exact visual feel of the MangoHud Next Themes mural (`ANIM_MS = 180`, `INTERVAL_MS = 16`, `RISE_PX = 16`, `STAGGER_MS = 15`, `MAX_STAGGER_IDX = 4`, cubic ease-out).
- Keep rapid tab switching, window resizing, and automated GUI tests rock-solid via deterministic `CancelAndSnap` and `GOVERLAY_TEST=1` bypass.

**Non-Goals:**
- Exit animations (delaying `ActivePage` switch feels sluggish in desktop sidebar navigation).
- Animating `nextDesignerTabSheet`.
- Animating same-tab reloads (e.g., switching Global <-> per-game context while staying on the same tab).
- Adding FLIP filter/search animations to the `Games` tab (separate concern from tab-switch entrance).

## Decisions

1. **Single `TTabEntranceAnimator` unit (`tab_anim.pas`) vs. per-tab timers**
   - *Decision*: One `TTabEntranceAnimator` instance owned by `Tgoverlayform` in `tab_anim.pas`.
   - *Rationale*: Only one tab is ever entering at a time, so a single `TTimer` avoids overlapping animations, centralizes cleanup/snap logic, and keeps changes to individual tab units minimal.
   - *Alternative considered*: Adding a `TTimer` in each tab helper — rejected because it duplicates logic and risks competing timers during rapid switching.

2. **Hybrid animation target strategy (Option B)**
   - *Decision*:
     - For card-panel tabs: locate the tab's content container (`TScrollBox` inner wrapper panel, or the tab itself if none), collect visible direct child `TPanel` controls with `Align = alNone` whose bounds intersect the visible scroll viewport, sort by `(ToTop, ToLeft)`, and animate each panel's `Top` from `ToTop + 16` to `ToTop` with staggered `LocalElapsed`.
     - For `TPaintBox` tabs (`tweaksTabSheet`, `launchArgsTabSheet`): animate a single integer `OffsetY` (`16 -> 0`) via callback / property and call `PaintBox.Invalidate` each tick. `TweaksMD3Paint` / `ArgsMD3Paint` add `OffsetY` to their base vertical drawing origin.
     - For `nextPresetTabSheet`: avoid overlapping `FMuralAnimTimer` (either skip `TTabEntranceAnimator` when mural animation is already running, or let the mural handle its own card pool).
     - For `nextDesignerTabSheet`: skip entirely.
   - *Rationale*: Matches the mural's card-by-card stagger where real `TPanel` cards exist, gives smooth unified motion on custom-painted tabs, and avoids fighting LCL/Qt6 layout managers on aligned controls.

3. **Post-reflow trigger and `FLastAnimatedTab` guard**
   - *Decision*: In `Tgoverlayform.goverlayPageControlChange`, first run the tab's `OnShow`/`Reflow*` logic, then call `FTabAnimator.StartForTab(...)` only if `goverlayPageControl.ActivePage <> FLastAnimatedTab`, updating `FLastAnimatedTab := goverlayPageControl.ActivePage`. For tabs activated programmatically with `ShowTabs := False` (such as `gamesTabSheet` in `gamesLabelClick` and `FHomeTabSheet` in `home_tab.pas`), explicitly call `TriggerTabEntranceAnimation` after `ReflowGamesGrid` / dock updates.
   - *Rationale*: Ensures `ToTop` captures final post-reflow coordinates and prevents re-animating during same-tab data refreshes, while guaranteeing entrance animations fire even when LCL/Qt6 skips `OnChange` on programmatic `ActivePage` assignments.

4. **Method-switch re-animation on multi-method tabs (`AnimateTabMethodChange`)**
   - *Decision*: Expose `TTabEntranceAnimator.StartForTab(ATab, AExcludeCtrl)` and `Tgoverlayform.AnimateTabMethodChange(ATab, AExcludeCtrl)` to replay the staggered rise-in on ReShade (`FMethodCard` excluded), OptiScaler (`FOsUpscalerCard` excluded), and Frame Interpolation (`FLsMethodCard` excluded) after each method switch's `Reflow*`.
   - *Rationale*: Switching Method on those tabs swaps most visible cards and effectively redraws the view; excluding the Method selector card keeps the clicked control steady under the user's cursor.

4. **Deterministic cancellation & test bypass**
   - *Decision*: Call `FTabAnimator.CancelAndSnap` at the start of `goverlayPageControlChange` (before reflow), inside `FormResize`, and in `FormDestroy`. Short-circuit straight to snapped resting state when `GetEnvironmentVariable('GOVERLAY_TEST') = '1'`.
   - *Rationale*: Prevents drift or stuck `Top + 16` offsets after rapid switching/resizing and preserves deterministic layout assertions in GUI tests.

## Risks / Trade-offs

- **[Risk] A tab contains a decorative/header `TPanel` with `Align = alNone` alongside real cards** -> Mitigation: Only animate panels inside the tab's scrollable content wrapper (or explicit target list where needed), keeping the shift small (`16 px`) and snapping deterministically on completion/cancel.
- **[Risk] Qt6 scrollbars briefly jitter when a bottom-edge card starts at `ToTop + 16`** -> Mitigation: Limit to cards intersecting the viewport and snap cleanly on completion; keep `ScrollBox.VertScrollBar.Range` unaffected or accept only temporary 16 px shift inside existing wrapper height.
- **[Risk] Heavy `TPaintBox` repaint cost on `Tweaks` / `Launch Options`** -> Mitigation: `180 ms` is ~11 frames at 16 ms cadence, and both tabs already repaint on scroll/hover smoothly.
- **[Risk] Competing timers on `nextPresetTabSheet`** -> Mitigation: Explicitly check/coordinate with `FMuralAnimTimer` before starting generic tab animation.
