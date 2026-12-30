# Design

## Context

See `proposal.md`. Root cause found in `game_hub.pas`:
- `TGameHubHelper.ReadToolEnabled` checks only `GOVERLAY_OPTISCALER=1` and `GOVERLAY_LOSSLESS=1`, ignoring `UPSCALER_TYPE=2` (`None`) and `INTERPOLATION_METHOD=none`.
- `TGameHubHelper.WriteToolFlag` writes `GOVERLAY_OPTISCALER=1/0` and `GOVERLAY_LOSSLESS=1/0` without updating `UPSCALER_TYPE` or `INTERPOLATION_METHOD`.
- `TSidebarNavHelper.GetGameToolEnabled` (`sidebar_nav.pas`) similarly checks only the raw `GOVERLAY_*` flags for the passive sidebar dots.

## Decisions

### 1. Shared Active-State Check (`game_hub.pas` & `sidebar_nav.pas`)
- In `ReadToolEnabled` (`game_hub.pas`) and `GetGameToolEnabled` (`sidebar_nav.pas`):
  - **Upscaler** active iff `(GOVERLAY_OPTISCALER = '1') and (UPSCALER_TYPE <> 2)`.
  - **Frame Generation** active iff `(GOVERLAY_LOSSLESS = '1') and (Trim(INTERPOLATION_METHOD) <> '') and (LowerCase(Trim(INTERPOLATION_METHOD)) <> 'none')`.
  - **Reshade method** active iff any of `GOVERLAY_RESHADE`, `GOVERLAY_VKBASALT`, `GOVERLAY_VKPOST` is `'1'`.
- For `TSidebarNavHelper.GetGameToolEnabled(AToolIdx = 2)` (Upscalers category dot), aggregate `(Upscaler active) or (FrameGen active) or (GOVERLAY_VKNEMU = '1')`.

### 2. Hub Toggle Writes Method + Flag Atomically (`game_hub.pas`, `WriteToolFlag`)
- `htkUpscaler`:
  - `AEnabled = True`: write `GOVERLAY_OPTISCALER='1'`; if `UPSCALER_TYPE = 2` (or missing) write `UPSCALER_TYPE=0` (`OptiScaler`).
  - `AEnabled = False`: write `GOVERLAY_OPTISCALER='0'` and `UPSCALER_TYPE=2` (`None`).
- `htkFrameGen`:
  - `AEnabled = True`: write `GOVERLAY_LOSSLESS='1'`; if `INTERPOLATION_METHOD` is empty or `'none'`, write `INTERPOLATION_METHOD='lsfg-vk'` (`LSFG-VK`).
  - `AEnabled = False`: write `GOVERLAY_LOSSLESS='0'` and `INTERPOLATION_METHOD='none'`.
- `htkPostProc`:
  - `AEnabled = True`: if none of `GOVERLAY_RESHADE`, `GOVERLAY_VKBASALT`, `GOVERLAY_VKPOST` is `'1'`, write `GOVERLAY_RESHADE='1'`.
  - `AEnabled = False`: write `'0'` to all three flags.
- After updating `bgmod.conf`, call `FForm.LoadGameToggleStates` (updates passive sidebar dots) and reload the affected tab helper when navigating to it (`optiscalerTabSheetShow`, `losslessScalingTabSheetShow`, `vkbasaltTabSheetShow` already reload from disk).

### 3. Config Tab Method Selection Sync (`overlayunit.pas`, `lossless_scaling_tab.pas`, `reshade_tab.pas`)
- On Optiscaler method radio clicks (`optiscalerRadioButtonClick`, `dlssenablerRadioButtonClick`, `helixsrRadioButtonClick`, `dlssnrRadioButtonClick`): ensure `FNavToolEnabled[2] := True` before saving so `SaveOptiScalerConfigCore` writes `GOVERLAY_OPTISCALER=1`; on `noneUpscalerRadioButtonClick`, `SaveOptiScalerConfigCore` writes `GOVERLAY_OPTISCALER=0` and `UPSCALER_TYPE=2` — then call `LoadGameToggleStates` to refresh sidebar dots.
- On Frame Interpolation method selection: ensure `GOVERLAY_LOSSLESS=1` for non-`none` methods and `GOVERLAY_LOSSLESS=0` for `none`, then call `LoadGameToggleStates`.
- On ReShade/vkBasalt/vkPost method selection: ensure `LoadGameToggleStates` refreshes the passive Post processing dot immediately.

## Risks / Trade-offs
- **Risk**: `noneUpscalerRadioButtonClick` or Hub toggle OFF clears `UPSCALER_TYPE=2`, overwriting which upscaler was previously selected -> **Mitigation**: Intentional per user decision ("ao ligar vamos sempre selecionar o primeiro método. Cabe ao usuario selecionar o methodo desejado"). All other tuning options in `OptiScaler.ini` / `conf.toml` remain preserved.
