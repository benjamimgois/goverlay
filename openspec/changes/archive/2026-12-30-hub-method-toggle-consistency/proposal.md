# Proposal

## Why

Currently, toggling **Upscaler**, **Frame Generation**, or **Reshade method** ON in the Profile Hub writes `GOVERLAY_*=1` without ensuring a non-`None` method is selected, creating an inconsistent "ON + None" ghost state (e.g., Upscaler displays `Active` in the Hub and a green dot in the sidebar while `NONE` is selected inside the Optiscaler tab). Making method selection the single source of truth keeps the Hub, sidebar dots, and configuration tabs strictly synchronized.

## What Changes

- **Real Method-Based Active State**:
  - **Upscaler** is enabled iff `GOVERLAY_OPTISCALER=1` AND `UPSCALER_TYPE <> 2` (`None`).
  - **Frame Generation** is enabled iff `GOVERLAY_LOSSLESS=1` AND `INTERPOLATION_METHOD <> 'none'` (and non-empty).
  - **Reshade method** is enabled iff `GOVERLAY_RESHADE=1` OR `GOVERLAY_VKBASALT=1` OR `GOVERLAY_VKPOST=1`.
  - Both the Profile Hub toggles (`ReadToolEnabled`) and passive sidebar dots (`GetGameToolEnabled`) enforce these rules.
- **Hub Toggle Selects First Method on ON / Clears to None on OFF**:
  - **Upscaler**: toggling ON when `None` sets `UPSCALER_TYPE=0` (`OptiScaler`) + `GOVERLAY_OPTISCALER=1`; toggling OFF sets `UPSCALER_TYPE=2` (`None`) + `GOVERLAY_OPTISCALER=0`.
  - **Frame Generation**: toggling ON when `none` sets `INTERPOLATION_METHOD=lsfg-vk` (`LSFG-VK`) + `GOVERLAY_LOSSLESS=1`; toggling OFF sets `INTERPOLATION_METHOD=none` + `GOVERLAY_LOSSLESS=0`.
  - **Reshade method**: toggling ON when all 3 flags are `0` sets `GOVERLAY_RESHADE=1` (`ReShade`); toggling OFF sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, `GOVERLAY_VKPOST=0` (`None`).
- **Tab Method Selection Controls Activation**:
  - Selecting any non-`None` method in `Optiscaler`, `Frame Interpolation`, or `Post processing` automatically sets the corresponding flag to `1` and refreshes `FNavToolEnabled` + sidebar dots.
  - Selecting `None` automatically sets the flag to `0` and refreshes `FNavToolEnabled` + sidebar dots.

## Capabilities

### New Capabilities

_(None — all requirements extend existing capabilities.)_

### Modified Capabilities

- `game-profile-hub`: Require method-backed Hub toggles to select the first method on ON, clear to `None` on OFF, and never display ON when the method is `None`.
- `config-persistence-and-tool-toggling`: Require method selection to drive activation state for Upscaler, Frame Generation, and Reshade method, with passive sidebar dots reflecting real method state.

## Impact

- **Affected units**: `game_hub.pas` (`ReadToolEnabled`, `WriteToolFlag`), `sidebar_nav.pas` (`GetGameToolEnabled`), `overlayunit.pas` (upscaler radio click handlers syncing `GOVERLAY_OPTISCALER` + `FNavToolEnabled`), `lossless_scaling_tab.pas` (method click syncing `GOVERLAY_LOSSLESS`), `reshade_tab.pas` (method click syncing post-processing flags).
- **No config file format changes**.
