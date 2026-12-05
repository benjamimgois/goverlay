# Design

## Context

See `proposal.md` for motivation. Currently, `TSidebarNavHelper.GetGameToolEnabled(..., 2)` derives the Upscalers sidebar toggle (`FNavToolEnabled[2]`) from `(GOVERLAY_OPTISCALER = '1') or (GOVERLAY_LOSSLESS = '1')` in `bgmod.conf`, and `SetGameToolEnabled(..., 2, False)` clears both flags to `'0'` while preserving `UPSCALER_TYPE` and `INTERPOLATION_METHOD`. However, `SaveOptiScalerConfigCore` (`overlay_config.pas`) and `TLosslessScalingTabHelper.SaveLosslessConfig` (`lossless_scaling_tab.pas`) ignore `FNavToolEnabled[2]` and unconditionally write `'1'` whenever an active upscaler or interpolation method is configured.

## Goals / Non-Goals

**Goals:**
- Gate `GOVERLAY_OPTISCALER=1` in `SaveOptiScalerConfigCore` on `FNavToolEnabled[2]` being `True`.
- Gate `GOVERLAY_LOSSLESS=1` in `TLosslessScalingTabHelper.SaveLosslessConfig` on `FNavToolEnabled[2]` being `True`.
- Preserve existing tab configuration persistence (`UPSCALER_TYPE`, `INTERPOLATION_METHOD`, `AFMF_*`, etc.) when saving with the tool disabled.
- Maintain compatibility with existing `logic_test_cases.pas` and `gui_test_cases.pas` callers.

**Non-Goals:**
- Introducing a separate `GOVERLAY_UPSCALERS` key in `bgmod.conf` (which would require updating `bgmod.lpr`, `fgmod`, `games_tab.pas`, and `tweaks_md3.pas`).
- Changing when `overlayunit.pas` (`GetActiveConfigPath`) triggers `SaveLosslessConfig` or `SaveOptiScalerConfig` on tab visits.

## Decisions

1. **Add `AToolEnabled: Boolean = True` parameter to `SaveOptiScalerConfigCore`**
   - *Rationale*: Existing callers in `tests/logic/logic_test_cases.pas` zero-initialize `TOptiScalerSettings` via `Default(TOptiScalerSettings)` / `FillChar`. Adding a `Boolean` field to `TOptiScalerSettings` would default to `False` and break existing tests expecting `GOVERLAY_OPTISCALER=1`. An optional parameter defaulting to `True` preserves existing test behavior while allowing `TOptiScalerTabHelper.SaveOptiScalerConfig` (`optiscaler_tab.pas`) to pass `Tgoverlayform(FForm).FNavToolEnabled[2]` (when `FForm is Tgoverlayform`).
   - *Behavior*: `SaveOptiScalerConfigCore` writes `GOVERLAY_OPTISCALER=1` only when `AToolEnabled and (Settings.UpscalerTypeItemIndex <> 2)`, otherwise `'0'`.

2. **Read `Tgoverlayform(FForm).FNavToolEnabled[2]` in `TLosslessScalingTabHelper.SaveLosslessConfig`**
   - *Rationale*: `SaveLosslessConfig` already checks `if Assigned(FForm) and (FForm is Tgoverlayform) then` for `EnsureActiveGameProfilePromoted`. Querying `Tgoverlayform(FForm).FNavToolEnabled[2]` (defaulting to `True` if `FForm` is not a `Tgoverlayform`) requires no signature change.
   - *Behavior*: `SaveLosslessConfig` writes `GOVERLAY_LOSSLESS=1` for `imAfmf` or `IsEnabled` only when `ToolEnabled` is `True`; otherwise it writes `'0'`.

## Risks / Trade-offs

- **GUI tests calling `SaveLosslessConfig` with `FNavToolEnabled[2] = False`** → Existing tests in `tests/gui/gui_test_cases.pas` that instantiate or access `FLosslessScalingHelper` and assert `GOVERLAY_LOSSLESS=1` must have `goverlayform.FNavToolEnabled[2] := True` if their setup leaves it `False`. Verify and update/add test coverage accordingly during implementation.
