# Proposal

## Why

In issue #500, switching off the **Upscalers** tool in the sidebar (`FNavToolEnabled[2] = False`) sets `GOVERLAY_OPTISCALER=0` and `GOVERLAY_LOSSLESS=0` in `bgmod.conf`, but subsequent tab save routines (`SaveOptiScalerConfigCore` and `TLosslessScalingTabHelper.SaveLosslessConfig`) unconditionally write `GOVERLAY_OPTISCALER=1` or `GOVERLAY_LOSSLESS=1` based solely on tab selections (`UPSCALER_TYPE <> 2`, `imAfmf`, or `IsEnabled`). Whenever an autosave, tab switch, or profile reload triggers one of these save paths, the Upscalers tool is silently re-enabled.

## What Changes

- Gate writes of `GOVERLAY_OPTISCALER` in `SaveOptiScalerConfigCore` on the Upscalers tool toggle state (`FNavToolEnabled[2]`), writing `'0'` when the tool is disabled even if an upscaler type other than None is configured.
- Gate writes of `GOVERLAY_LOSSLESS` in `TLosslessScalingTabHelper.SaveLosslessConfig` on the Upscalers tool toggle state (`FNavToolEnabled[2]`), writing `'0'` when the tool is disabled even if AFMF, MAKO, or LSFG is configured.
- Ensure unit/GUI tests cover saving OptiScaler and Lossless Scaling configs while the Upscalers tool is disabled, verifying that `GOVERLAY_OPTISCALER` and `GOVERLAY_LOSSLESS` remain `'0'` while tab settings (`UPSCALER_TYPE`, `INTERPOLATION_METHOD`, etc.) are preserved.

## Capabilities

### New Capabilities

### Modified Capabilities
- `config-persistence-and-tool-toggling`: Tab save routines for OptiScaler and Frame Interpolation / Lossless Scaling must preserve disabled `GOVERLAY_OPTISCALER=0` and `GOVERLAY_LOSSLESS=0` flags in `bgmod.conf` when the Upscalers sidebar toggle (`FNavToolEnabled[2]`) is off.

## Impact

- `overlay_config.pas` (`SaveOptiScalerConfigCore` / `TOptiScalerSettings`)
- `optiscaler_tab.pas` (passing `FNavToolEnabled[2]` into `SaveOptiScalerConfigCore`)
- `lossless_scaling_tab.pas` (`TLosslessScalingTabHelper.SaveLosslessConfig`)
- `tests/gui/gui_test_cases.pas` and `tests/logic/logic_test_cases.pas`
