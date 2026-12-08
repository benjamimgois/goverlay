# Tasks

## 1. Method Card Platform Subtitles, Tooltips & Contextual Notice (`reshade_tab.pas`)

- [x] 1.1 Add centered platform subtitles (`Disabled`, `Windows / Proton`, `Native & Proton`) and descriptive `Hint` tooltips to `None`, `ReShade`, and `vkBasalt` in `FMethodCard` (`BuildReShadeTab` and `ReflowReShadeTab`), adjusting `TOP_ROW_H` / `RadioY` and `UpdateReShadeTheme` for Light/Dark contrast without overlapping logos. Verify subtitles and tooltips render cleanly in both themes.
- [x] 1.2 Add a dedicated non-blocking contextual platform notice strip below `FMethodCard` (separate from `FProxyHintLbl` in `FConfigCard`), visible only when `FSelectedMethod = rmReshade` and accounted for in `ReflowReShadeTab`: subtle info message by default (mentioning Windows/Proton only and PasCube preview limitation), and amber warning message when a native Linux game is active. Verify notice visibility toggles on method switch and reflows cleanly.
- [x] 1.3 Detect native Linux game profiles in `TReshadeTabHelper.LoadConfig` when `MainForm.FActiveGameName <> ''` and `MainForm.FActiveGamePath <> ''` using `InspectGameFolder` + `FindMainGameExecutable(...) = ''` (avoiding false positives on dual-platform games with a Windows `.exe`). Verify with GUI tests in `tests/gui/gui_test_cases.pas` covering Global/Windows profile info notice vs Native Linux warning notice vs dual-platform game folder.

## 2. First-Run / Modules Dialog Descriptions (`first_run_dialog.pas`)

- [x] 2.1 Update `CreateLibraryCard` descriptions in `first_run_dialog.pas` so `vkBasalt` states Native Linux & Proton (Vulkan) support and `ReShade` states Windows / Proton games only. Verify the updated descriptions appear in the Component Setup / Manage Modules dialog.

## 3. PasCube Preview vkBasalt Activation Gating (`overlayunit.pas`)

- [x] 3.1 Add `Tgoverlayform.IsVkBasaltActive: Boolean` (mirroring `IsReshadeActive` and checking `FNavToolEnabled[1]`, `MODULE_VKBASALT` / `MODULE_POSTPROCESSING`, and `SelectedMethod = rmVkBasalt` with `bgmod.conf` fallback) and update `GetVkBasaltLaunchEnv` to return `'ENABLE_VKBASALT=0 DISABLE_VKBASALT=1 '` whenever vkBasalt is not active. Verify with unit/GUI tests in `tests/` that `GetVkBasaltLaunchEnv` outputs `DISABLE_VKBASALT=1` for `None` and `ReShade`, and `ENABLE_VKBASALT=1` only when `vkBasalt` is active and enabled.

## 4. User-Space vkBasalt Software Status Fix (`reshade_tab.pas`)

- [x] 4.1 Update `TReshadeTabHelper.RefreshStatus` to check `MainForm.IsVkBasaltInstalled` in addition to `GetVkBasaltVersion`, painting `FVkStatDot` green (`CLR_OK`) and displaying `VkVer` if non-empty or `'Installed'` fallback when installed in user space. Verify with GUI tests in `tests/gui/gui_test_cases.pas` using `FMockVkBasaltInstalled := 1` (with empty version) and `FMockVkBasaltInstalled := 0`.

## 5. Build & Test Suite Verification

- [x] 5.1 Build GOverlay and run the unit/GUI test suite (`make` and test runner) to confirm zero compilation errors and all existing and new tests pass.
