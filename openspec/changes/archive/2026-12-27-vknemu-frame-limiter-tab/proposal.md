# Proposal

## Why

`vkNemu` (`FVkNemuSec`) currently lives inside MangoHud Classic's `performanceTabSheet`, which hides it whenever MangoHud Next is active and conflates an independent Vulkan frame-limiting layer with MangoHud. Meanwhile, the Profile Hub displays a colored duck icon (`lossless_scaling.png`) for Frame Generation that clashes with the monochrome white icon set, and splits ReShade vs. vkBasalt/vkPost/vkSumi inaccurately (ReShade, vkBasalt, and vkPost are mutually exclusive, whereas `vkSumi` is an independent layer).

## What Changes

- Migrate the `vkNemu` UI (`FVkNemuSec`, controls, and state transition flow diagram) out of `performanceTabSheet` into a new **Frame Limiter** (`frameLimiterTabSheet`) sub-tab inside the **Upscalers** section (`Upscalers` | `Frame Generation` | `Frame Limiter`), accessible regardless of MangoHud Classic vs. Next and using the standard tab entrance animation (`TriggerTabEntranceAnimation`).
- Update the sidebar aggregate toggles/indicators (`sidebar_nav.pas`):
  - **Upscalers** (`AToolIdx = 2`) includes `GOVERLAY_VKNEMU` alongside `GOVERLAY_OPTISCALER` and `GOVERLAY_LOSSLESS`.
  - **Post processing** (`AToolIdx = 1`) includes `GOVERLAY_VKSUMI` alongside `GOVERLAY_RESHADE`, `GOVERLAY_VKBASALT`, and `GOVERLAY_VKPOST`.
- Update the **Profile Hub** (`game_hub.pas`):
  - Add a new monochrome white icon (`assets/icons/framegen-active.png`) for the **Frame Generation** row.
  - Move the **vkNemu (Frame Limiter)** row into the **Upscaling, Frame Gen & Limiter** section (leaving **MangoHud** alone in **Monitoring**) and navigate row clicks directly to `Upscalers → Frame Limiter`.
  - Restructure **Post-Processing** into 2 rows:
    1. **Post-Processing** (mutually exclusive: `ReShade` / `vkBasalt` / `vkPost`, showing active method badge & summary; quick toggle enables/disables the active method).
    2. **vkSumi** (`GOVERLAY_VKSUMI`, independent layer; quick toggle writes `GOVERLAY_VKSUMI`, row click navigates to `vksumiTabSheet`).

## Capabilities

### Modified Capabilities
- `vknemu-idle-limiter`: Moves vkNemu UI integration from the MangoHud Performance tab into a dedicated **Frame Limiter** sub-tab under **Upscalers**, accessible under both MangoHud Classic and Next.
- `vknemu-flow-diagram-ui`: Relocates the interactive Idle Limiter state transition diagram from the Performance tab to the **Frame Limiter** sub-tab under **Upscalers**.
- `game-profile-hub`: Updates Hub section grouping, adds monochrome Frame Generation icon, navigates vkNemu to `Upscalers → Frame Limiter`, splits Post-Processing into mutually exclusive (`ReShade` / `vkBasalt` / `vkPost`) + independent `vkSumi` rows, and synchronizes sidebar aggregate indicators with `GOVERLAY_VKNEMU` and `GOVERLAY_VKSUMI`.

## Impact

- Modified units: `overlayunit.pas`, `sidebar_nav.pas`, `game_hub.pas`, `goverlay_strings.pas` (and `mangohud_ui.pas` if `FVkNemuSec` layout references remain there).
- New asset: `assets/icons/framegen-active.png` (monochrome white icon).
- No breaking changes to `bgmod.conf` keys or per-game config folder layout.
