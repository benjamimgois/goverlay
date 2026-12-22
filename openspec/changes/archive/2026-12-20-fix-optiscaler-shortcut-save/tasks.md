# Tasks

## 1. Persist Captured OptiScaler Shortcut Key

- [x] 1.1 In `overlayunit.pas` (`Tgoverlayform.CaptureFormKeyDown`, `FCaptureBtn.Tag = 5`), ensure `shortcutkeyComboBox.ReadOnly` does not block arbitrary VK hex values (`overlayunit.lfm` / `optiscaler_tab.pas`) and call `SaveOptiScalerConfig(True)` and `ShowSavedStatus` when `not FLoadingConfig` immediately after updating `shortcutkeyComboBox.Text` and `FCaptureBtn.Caption`. Verify by compiling with `lazbuild` and confirming `OptiScaler.ini` updates `[Menu] ShortcutKey` immediately on key capture.
- [x] 1.2 Add a GUI test in `tests/gui/gui_test_cases.pas` that simulates capturing a non-default key (e.g. `VK_PRIOR` / `0x21` and `VK_MULTIPLY` / `0x6a`) via `FOsShortcutCaptureBtn` / `CaptureFormKeyDown`, switches from `optiscalerTabSheet` to `losslessScalingTabSheet` and back to `optiscalerTabSheet`, and asserts both `OptiScaler.ini` (`ShortcutKey=0x21` / `0x6a`) and `FOsShortcutCaptureBtn.Caption` (`⌨ PageUp` / `⌨ Numpad*`) remain intact. Verify the GUI test suite compiles and passes.

## 2. Final Verification

- [x] 2.1 Run the full build and test suite (`lazbuild` + GUI/logic tests) to ensure no regressions in OptiScaler or key-capture behavior across tabs.
