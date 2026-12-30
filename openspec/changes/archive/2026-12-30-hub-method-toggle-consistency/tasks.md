# Tasks

## 1. Real Method-Based Active State

- [x] 1.1 In `game_hub.pas` (`ReadToolEnabled`), require `UPSCALER_TYPE <> 2` for `htkUpscaler` and `INTERPOLATION_METHOD <> 'none'` for `htkFrameGen` so `None` methods never report as ON in the Hub.
- [x] 1.2 In `sidebar_nav.pas` (`GetGameToolEnabled`), apply the same real method checks for `AToolIdx = 2` (Upscalers aggregate dot) so a `None` method never lights up the sidebar dot.

## 2. Hub Toggle Selects First Method on ON / Clears to None on OFF

- [x] 2.1 In `game_hub.pas` (`WriteToolFlag`), update `htkUpscaler` (ON -> `UPSCALER_TYPE=0` if None + `GOVERLAY_OPTISCALER=1`; OFF -> `UPSCALER_TYPE=2` + `GOVERLAY_OPTISCALER=0`), `htkFrameGen` (ON -> `INTERPOLATION_METHOD=lsfg-vk` if none + `GOVERLAY_LOSSLESS=1`; OFF -> `INTERPOLATION_METHOD=none` + `GOVERLAY_LOSSLESS=0`), and `htkPostProc` (ON -> `GOVERLAY_RESHADE=1` if all 0; OFF -> all 0).
- [x] 2.2 Ensure `WriteToolFlag` refreshes `FForm.LoadGameToggleStates` so passive sidebar dots and Hub badges update immediately.

## 3. Config Tab Method Selection Sync

- [x] 3.1 In `overlayunit.pas`, ensure Optiscaler method radio clicks (`OptiScaler`, `DLSS Enabler`, `HelixSR`, `DLSS-NR`) activate `GOVERLAY_OPTISCALER=1`, `None` writes `GOVERLAY_OPTISCALER=0`, and both refresh `LoadGameToggleStates`.
- [x] 3.2 In `lossless_scaling_tab.pas` and `reshade_tab.pas`, ensure method changes (`LSFG-VK`/`MAKO`/`AFMF`/`None` and `ReShade`/`vkBasalt`/`vkPost`/`None`) immediately update `GOVERLAY_*` flags and refresh `LoadGameToggleStates`.

## 4. Build & Verification

- [x] 4.1 Build Goverlay (`lazbuild goverlay.lpi --bm=Release --ws=qt6`) with zero errors and confirm no new warnings.
- [x] 4.2 Confirm `openspec validate "hub-method-toggle-consistency"` passes and verify Hub toggles and config tabs stay 100% consistent in both directions.

## Workflow follow-up

- After implementation and verification complete, archive the change with `/openspec-archive-change`.
