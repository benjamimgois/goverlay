# Design

## Context

See `proposal.md` for motivation. Currently, `Tgoverlayform.CaptureFormKeyDown` (`overlayunit.pas:9290-9298`) handles `FCaptureBtn.Tag = 5` (OptiScaler toggle) by updating `shortcutkeyComboBox.Text` and `FOsShortcutCaptureBtn.Caption`, then closing the modal capture form without saving. Because `optiscalerTabSheetShow` reloads `OptiScaler.ini` via `LoadOptiScalerConfig` on every tab activation, any unsaved shortcut change is overwritten back to `0x2d` (`Insert`) as soon as the user navigates away and returns.

## Goals / Non-Goals

**Goals:**
- Persist the captured OptiScaler toggle key to `OptiScaler.ini` immediately when captured in `CaptureFormKeyDown` (`Tag = 5`).
- Ensure any valid VK hex string (e.g. `0x21` for `PageUp`, `0x6a` for `Numpad*`) is preserved across save/load and tab switches.
- Add automated GUI test coverage for the capture-and-tab-switch round trip.

**Non-Goals:**
- Refactoring `shortcutkeyComboBox` out of `overlayunit.lfm` or redesigning the OptiScaler UI layout.
- Changing how `OptiScaler` itself interprets Windows VK codes.

## Decisions

- **Immediate `SaveOptiScalerConfig(True)` + `ShowSavedStatus` in `CaptureFormKeyDown` (`Tag = 5`)**:
  - *Rationale*: Using `StartAutoSaveTimer` alone introduces a 300 ms window where switching tabs before the timer fires would still reload the stale `OptiScaler.ini`, and `TriggerAutoSave` also exits early if `MANGOHUDCFGFILE = ''`. Calling `SaveOptiScalerConfig(True)` (guarded by `not FLoadingConfig`) followed by `ShowSavedStatus` matches `TReshadeTabHelper.ApplyCapturedKey` (`reshade_tab.pas:353-355`) and guarantees immediate disk persistence.
  - *Alternative considered*: Adding `OnChange` to `shortcutkeyComboBox` wired to `StartAutoSaveTimer` — rejected as sole mechanism because of the 300 ms race on fast tab switching and the `MANGOHUDCFGFILE = ''` guard in `TriggerAutoSave`.
- **Keep `shortcutkeyComboBox` writable programmatically**:
  - *Rationale*: `overlayunit.lfm` has `ReadOnly = True` on `shortcutkeyComboBox` with only 5 items (`0x2d`, `0x70`–`0x73`). While Qt6 `QLineEdit.setReadOnly(True)` still allows `setText()`, ensuring `ReadOnly = False` (while `Visible = False`) avoids widgetset-specific `csDropDownList` / `ReadOnly` rejections of arbitrary hex strings.

## Risks / Trade-offs

- **Risk**: `CopyOptiScalerGameFiles` inside `SaveOptiScalerConfig` runs synchronously when `FActiveGameName <> ''` → *Mitigation*: This is already the standard path for every OptiScaler setting change (`SaveOptiScalerConfig(True)`), and `CopyOptiScalerGameFiles` does not overwrite an existing `OptiScaler.ini`.
