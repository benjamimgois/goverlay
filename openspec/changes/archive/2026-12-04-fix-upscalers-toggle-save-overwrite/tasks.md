# Tasks

## 1. OptiScaler Save Path

- [x] 1.1 Add `AToolEnabled: Boolean = True` parameter to `SaveOptiScalerConfigCore` in `overlay_config.pas` so `GOVERLAY_OPTISCALER=1` is written only when `AToolEnabled and (Settings.UpscalerTypeItemIndex <> 2)`, and update `TOptiScalerTabHelper.SaveOptiScalerConfig` in `optiscaler_tab.pas` to pass `FNavToolEnabled[2]`. Verify with unit tests in `tests/logic/logic_test_cases.pas` covering `AToolEnabled = False` and `AToolEnabled = True`.

## 2. Lossless Scaling / Frame Interpolation Save Path

- [x] 2.1 Update `TLosslessScalingTabHelper.SaveLosslessConfig` in `lossless_scaling_tab.pas` to read `Tgoverlayform(FForm).FNavToolEnabled[2]` (defaulting to `True` when `FForm` is not a `Tgoverlayform`) and write `GOVERLAY_LOSSLESS=0` when disabled, even for `imAfmf` or `IsEnabled = True`. Verify with GUI tests in `tests/gui/gui_test_cases.pas` covering saving AFMF/MAKO while `FNavToolEnabled[2]` is `False` (and ensuring existing tests that expect `GOVERLAY_LOSSLESS=1` have `FNavToolEnabled[2] = True`).

## 3. Full Verification

- [x] 3.1 Build GOverlay and run the logic and GUI test suites (`lazbuild` + test runners) to confirm all existing and new tests pass with zero regressions.
