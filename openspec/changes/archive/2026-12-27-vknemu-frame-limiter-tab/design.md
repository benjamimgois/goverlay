# Design

## Context

See [proposal.md](proposal.md) for motivation and scope.

In the current codebase:
- `FVkNemuSec` (containing all vkNemu controls and `FVkNemuFlowCard`) is parented inside MangoHud Classic's `performanceTabSheet`. When `FMangoHudEngine = mheNext`, `performanceTabSheet` is hidden by `ApplyMangoHudEngineTabs`.
- `optiscalerLabelClick` (`overlayunit.pas`) shows `optiscalerTabSheet` and `losslessScalingTabSheet`.
- `sidebar_nav.pas` (`GetGameToolEnabled` / `SetGameToolEnabled`) currently checks `GOVERLAY_VKBASALT`, `GOVERLAY_VKPOST`, `GOVERLAY_RESHADE` for `AToolIdx = 1` (omitting `GOVERLAY_VKSUMI`) and `GOVERLAY_OPTISCALER`, `GOVERLAY_LOSSLESS` for `AToolIdx = 2` (omitting `GOVERLAY_VKNEMU`).
- `game_hub.pas` currently places `htkVkNemu` under Monitoring, uses the colored `lossless_scaling.png` icon for `htkFrameGen`, and splits Post-Processing into `htkReShade` vs. `htkVkBasalt` (grouping `vkSumi` under the latter).

## Goals / Non-Goals

**Goals:**
- Give `vkNemu` a first-class **Frame Limiter** sub-tab (`frameLimiterTabSheet`) inside **Upscalers**, accessible under both MangoHud Classic and MangoHud Next.
- Keep sidebar aggregate indicators (`Upscalers`, `Post processing`) accurate when `GOVERLAY_VKNEMU` or `GOVERLAY_VKSUMI` are enabled.
- Align the Profile Hub icon language (monochrome white icon for Frame Generation) and Post-Processing model (mutually exclusive `ReShade`/`vkBasalt`/`vkPost` + independent `vkSumi`).

**Non-Goals:**
- Changing vkNemu runtime provisioning, update checks, or environment variable injection logic.
- Redesigning the internal controls or flow diagram of `FVkNemuSec`.
- Changing `bgmod.conf` key names.

## Decisions

### 1. Dynamically create `frameLimiterTabSheet: TTabSheet` on `goverlayPageControl`
Create `frameLimiterTabSheet` in `overlayunit.pas` during initialization (`Caption := 'Frame Limiter'`, `PageControl := goverlayPageControl`), positioned right after `losslessScalingTabSheet`.
- Show it inside `optiscalerLabelClick` alongside `optiscalerTabSheet` and `losslessScalingTabSheet`.
- Hide it in all other top-level navigation handlers (`gamesLabelClick`, `mangohudLabelClick`, `vkbasaltLabelClick`, `tweaksLabelClick`, `GlobalLogoClick`, `goverlayPaintBoxMouseUp`, `ShowHomeTab`).
- Trigger `TriggerTabEntranceAnimation` / `FTabAnimator.StartForTab(frameLimiterTabSheet)` when opened.
- **Rationale**: Avoids risky manual edits to `overlayunit.lfm` while matching the exact pattern used by other dynamic tabs in Goverlay.

### 2. Reparent `FVkNemuSec` into `frameLimiterTabSheet`
Create a scroll-safe container (or centered panel) with theme background (`AddNavyBgToTab(frameLimiterTabSheet)`) and reparent `FVkNemuSec` into it. Remove vkNemu spacing/visibility logic from `performanceTabSheet` so the Classic Performance tab reflows cleanly without empty space.

### 3. Synchronize Sidebar Aggregate Flags (`sidebar_nav.pas`)
- `GetGameToolEnabled`:
  - `AToolIdx = 1` (Post processing): `(GOVERLAY_VKBASALT = '1') or (GOVERLAY_VKPOST = '1') or (GOVERLAY_RESHADE = '1') or (GOVERLAY_VKSUMI = '1')`
  - `AToolIdx = 2` (Upscalers): `(GOVERLAY_OPTISCALER = '1') or (GOVERLAY_LOSSLESS = '1') or (GOVERLAY_VKNEMU = '1')`
- `SetGameToolEnabled`:
  - When turning `AToolIdx = 1` OFF, also write `GOVERLAY_VKSUMI = '0'`.
  - When turning `AToolIdx = 2` OFF, also write `GOVERLAY_VKNEMU = '0'`.

### 4. Monochrome Frame Generation Icon (`assets/icons/framegen-active.png`)
Add a crisp 64×64 white-on-transparent monochrome PNG icon (e.g., overlapping film frames / motion-interpolation arrows) matching the visual weight of `mango-active.png`, `speedometer.png`, and `scale-up2-active.png`.

### 5. Profile Hub Row & Section Refactor (`game_hub.pas`)
Update `THubToolKey` to:
```pascal
THubToolKey = (
  htkMangoHud,
  htkUpscaler,
  htkFrameGen,
  htkVkNemu,
  htkPostProc,
  htkVkSumi,
  htkTweaks
);
```
Sections:
- `0`: `Monitoring` → `htkMangoHud`
- `1`: `Upscaling, Frame Gen & Limiter` → `htkUpscaler`, `htkFrameGen` (`framegen-active.png`), `htkVkNemu` (`speedometer.png`, navigates to `optiscalerLabelClick` + `frameLimiterTabSheet`)
- `2`: `Post-Processing` → `htkPostProc` (mutually exclusive `ReShade` / `vkBasalt` / `vkPost`), `htkVkSumi` (independent `GOVERLAY_VKSUMI`, navigates to `vkbasaltLabelClick` + `vksumiTabSheet`)
- `3`: `System & Environment` → `htkTweaks`

`htkPostProc` behavior:
- `ReadToolFlag`: true if any of `GOVERLAY_RESHADE`, `GOVERLAY_VKBASALT`, or `GOVERLAY_VKPOST` is `'1'`.
- `WriteToolFlag`: when disabling, sets all three to `'0'`; when enabling, re-enables the last active method stored in `bgmod.conf` (defaulting to `GOVERLAY_RESHADE = '1'`).
- `NavigateToTool`: calls `vkbasaltLabelClick(nil)` and activates `reshadeTabSheet` (if ReShade active) or `vkbasaltTabSheet` (if vkBasalt/vkPost active).

## Risks / Trade-offs

- **[Risk] Reparented `FVkNemuSec` losing tab-visibility/reflow calls from MangoHud** → **Mitigation**: Update resize and theme-refresh hooks so `FVkNemuSec` reflows on `frameLimiterTabSheet.OnResize` and updates colors on theme switch.
- **[Risk] Turning off `Post processing` or `Upscalers` from the sidebar unexpectedly disables `vkSumi` / `vkNemu`** → **Mitigation**: Intentional and consistent with the user's choice so sidebar master toggle matches the Hub state cleanly.
