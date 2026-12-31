# Tasks

## 1. OptiScaler Tab (`optiscaler_tab.pas` & `overlayunit.pas`)

- [x] 1.1 Create compact `FOsBuildCard` directly below `FOsUpscalerCard` (visible only when `OptiScaler` is active) and reparent `optversionComboBox`, `updateBitBtn`, `checkupdBitBtn`, `FUnmanagedIniToggle`, `FOsCustomInfoLbl`, `updateProgressBar`, and `updatestatusLabel` into it; verify `Custom Build` note displays inline and update progress does not clip.
- [x] 1.2 Reparent `FDlssNrModelDllBrowseBtn` (with compact readiness dot/label) into the top of the DLSS-NR options card (visible only when `DLSS-NR` is active) and `FOsHelixLicenseBtn` into the HelixSR options card header (visible only when `HelixSR` is active).
- [x] 1.3 Hide `FOsStatusCard` (`Visible := False`) across all modes, update `ReflowOptiScalerTabNew` to reclaim its vertical height for active options cards, and verify theme updates cover `FOsBuildCard` in Dark and Light themes.

## 2. Frame Interpolation Tab (`lossless_scaling_tab.pas`)

- [x] 2.1 Reparent `FLsDllPathEdit`, `FLsBrowseDllBtn`, `FLsDllStatusLabel`, and `FLsLsfgAssistantBtn` into `FLsFrameGenCard` (top inline row) and `FLsMakoNoteLabel` directly below for `MAKO`; show `FLsLsfgAssistantBtn` only under `lsfg-vk`, preserve optional-DLL semantics for `mako-fg` without `ls1` scaling, and hide all DLL/Assistant/note controls under `AFMF`.
- [x] 2.2 Hide `FLsStatusCard` (`Visible := False`) across all modes and update `ReflowLosslessScalingTab` to reclaim its vertical height for the active method's cards with bottom padding clearing the floating dock.

## 3. ReShade / Post-Processing Tab (`reshade_tab.pas`)

- [x] 3.1 Hide `FStatusCard` (`Visible := False`) across all modes (`rmNone`, `rmReshade`, `rmVkBasalt`, `rmVkPost`) and remove `STATUS_H` from `ReflowReShadeTab` vertical height reservations so `Shaders`, `vkBasalt`, and `vkPost` expand into the reclaimed ~126px space.

## 4. Tests & Verification

- [x] 4.1 Update affected GUI tests and add assertions verifying `FOsStatusCard`, `FLsStatusCard`, and `FStatusCard` are hidden while `FOsBuildCard`, `FDlssNrModelDllBrowseBtn`, `FOsHelixLicenseBtn`, `FLsDllPathEdit`, and `FLsLsfgAssistantBtn` appear only under their owning methods.
- [x] 4.2 Build with `lazbuild goverlay.lpi` and `lazbuild --ws=qt6 tests/gui/gui_tests.lpi`, run `make test-logic` and the targeted GUI tests (`--test=...`), and confirm 0 errors/failures.

## Workflow follow-up

- Visually inspect all 3 tabs in Dark and Light themes with the floating bottom-right dock.
- Archive `remove-software-status-cards` after verification passes.
