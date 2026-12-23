# Proposal

## Why

The MangoHud Next Themes mural introduced a subtle 180 ms vertical rise-in animation with staggered card entrances that gives filtering and searching a refined, responsive desktop feel. Extending that same entrance-only motion language across Goverlay's tabs will unify the navigation polish without slowing down tab switching or introducing exit lag.

## What Changes

- Add a centralized, reusable tab entrance animator (`tab_anim.pas`) implementing the same motion parameters as the MangoHud Next Themes mural: `180 ms` duration, `16 ms` (~60 fps) timer cadence, `16 px` vertical rise-in (`ToTop + 16` to `ToTop`), cubic ease-out (`1 - (1 - t)^3`), and `15 ms` stagger capped at index `4` (max `+60 ms` delay).
- Apply a **hybrid entrance-only strategy** on tab changes (instant exit of the previous tab; animated entrance of the newly active tab):
  - **Card-panel tabs** (Home, Games, MangoHud Classic Preset/Visual/Performance/Metrics/Extras, MangoHud Next Settings, vkBasalt, ReShade, vkSumi, OptiScaler, Lossless Scaling, and Benchmarks where applicable): auto-discover visible `TPanel` cards with `Align = alNone` inside the tab's content wrapper (`TScrollBox` inner wrapper), filter to those intersecting the current viewport, sort by `Top` then `Left`, and stagger their rise-in.
  - **Custom-painted `TPaintBox` tabs** (`tweaksTabSheet` / `FTweaksPaintBox` and `launchArgsTabSheet` / `FArgsPaintBox` in `tweaks_md3.pas`): animate a shared vertical paint offset (`16` to `0`) and invalidate the paint box per frame.
  - **Special tabs**: coordinate `nextPresetTabSheet` with `FMuralAnimTimer` so the two timers never fight, and **exclude** `nextDesignerTabSheet` (instant switch, no animation) to avoid heavy interactive-canvas repaints.
- Trigger the entrance animation **only** when `goverlayPageControl.ActivePage` changes to a different tab (not on same-tab data reloads such as Global <-> per-game switches), and **after** the tab's `OnShow` / `Reflow*` finishes so target coordinates are final.
- Provide immediate `CancelAndSnap` cleanup on rapid tab switches, form resize, and form destruction, never mutating `Top` on controls with `Align <> alNone`.
- Bypass animations with instant snap when `GOVERLAY_TEST=1` so automated GUI tests remain deterministic.

## Capabilities

### New Capabilities
- `tab-entrance-animation`: Subtle, entrance-only rise-in tab transition animations across Goverlay's tabs, reusing the Themes mural's motion parameters with hybrid card-stagger and `TPaintBox` offset support, lifecycle cancellation/snap guarantees, and test-mode bypass.

### Modified Capabilities
<!-- No existing capability requirements are changing. -->

## Impact

- New unit: `tab_anim.pas` (registered in `goverlay.lpi`).
- Modified units: `overlayunit.pas` (hook `goverlayPageControlChange`, `FormResize`, destruction, and `FLastAnimatedTab` tracking), `tweaks_md3.pas` (apply animated vertical paint offset in `TweaksMD3Paint` / `ArgsMD3Paint`), and `mangohud_next_ui.pas` (coordinate with `FMuralAnimTimer` if needed).
- No breaking changes to configuration files, CLI flags, or existing specs.
- Automated GUI tests continue to snap instantly when `GOVERLAY_TEST=1`.
