# Proposal

## Why

Users cannot change the OptiScaler overlay toggle key from `Insert` (`0x2d`) via the **Optiscaler toggle** capture button (`FOsShortcutCaptureBtn`, GitHub issue #475). When a new key (e.g., `PageUp`, `Numpad*`) is captured in `CaptureFormKeyDown`, the UI updates locally but never persists the new `ShortcutKey` to `OptiScaler.ini`, so switching tabs (e.g., to Frame Interpolation and back) reloads `ShortcutKey=auto` (`Insert`) and the new key never works in-game.

## What Changes

- Persist the captured OptiScaler shortcut key immediately when `CaptureFormKeyDown` handles the OptiScaler capture button (`FCaptureBtn.Tag = 5`), calling `SaveOptiScalerConfig(True)` and `ShowSavedStatus` (aligned with immediate persistence in ReShade key capture and safe against rapid tab switching).
- Respect `FLoadingConfig` and unmanaged INI mode (`unmanagedIniCheckBox`) cleanly, and ensure `shortcutkeyComboBox` does not block or lose arbitrary captured VK hex values.
- Add GUI/logic test coverage verifying that capturing a non-default key (such as `PageUp` / `0x21` or `Numpad*` / `0x6a`) persists to `OptiScaler.ini` and survives tab switches (`optiscalerTabSheet` -> `losslessScalingTabSheet` -> `optiscalerTabSheet`).

## Capabilities

### New Capabilities
- `optiscaler-shortcut-persistence`: Capturing a new OptiScaler toggle key via the UI key-capture dialog immediately persists the Windows VK hex code to `OptiScaler.ini` (`[Menu] ShortcutKey`) and preserves the selection across tab switches and profile reloads.

### Modified Capabilities
<!-- None -->

## Impact

- `overlayunit.pas`: `Tgoverlayform.CaptureFormKeyDown` (`FCaptureBtn.Tag = 5` branch).
- `overlayunit.lfm` / `optiscaler_tab.pas`: `shortcutkeyComboBox` / `FOsShortcutCaptureBtn` state handling if needed.
- `tests/gui/gui_test_cases.pas`: New test case for OptiScaler shortcut capture persistence across tab switches.
