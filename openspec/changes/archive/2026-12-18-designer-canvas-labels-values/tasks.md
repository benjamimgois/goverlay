# Tasks

## 1. Canvas Text Modes

- [x] 1.1 Add `TCanvasTextMode` (Labels default) + `CanvasTextMode` property/setter + `OnTextModeChanged` event to `TMhDesignerCanvas`; verify the setter invalidates and fires the event with a test double or GUI-test probe.
- [x] 1.2 Add `CanvasTextForChip(AChip, AMode)` (Labels+metric → `DisplayLabel`, otherwise `MockTextForChip`) and thread the mode through `MeasureDesignerChip/Section/Window` after auditing all call sites; editor render passes the current mode, `RecalculateAnchoredWindows` and `RenderPreviewPng` always pass Values; verify a `GPU.POWER` chip measures/displays `GPU Power` in Labels and `185 W` in Values, and document positions do not change when toggling.

## 2. UI Toggle and Persistence

- [x] 2.1 Add the persisted `DesignerCanvasTextMode` config field (INI `Visual`, default Labels; defaults/assign/load/save wired like panel visibility) and apply it in `LoadConfig`; verify the mode survives a save/load round-trip.
- [x] 2.2 Add the `Labels|Values` segmented pill to the status footer beside the zoom label, synced via the canvas change event and the existing pill-row styling; verify click switches mode + active pill, and wheel/zoom sync routines do not disturb it.

## 3. Hover Chip Tag

- [x] 3.1 Track hover chip state in `PaintBoxMouseMove` (no-drag branch, invalidate only on tuple change, cleared on drag start/end and mouse leave) with a public `HoverAt(X, Y)` entry sharing the same code path; verify via GUI test that hovering a chip rect sets state and moving off clears it.
- [x] 3.2 Paint the floating hover tag (generalized dimension-label painter): `Name · Example` clamped inside the viewport, hidden when name == value and during drags; verify visually on a metric chip (tag shows the inactive representation) and on a text chip (no tag).

## 4. Verification

- [x] 4.1 Build (`lazbuild goverlay.lpi --ws=qt6`) and run the GUI test project with new asserts (default Labels mode, toggle switch, hover state); verify all tests pass including prior zoom/keyboard asserts.
- [x] 4.2 Visual pass: screenshot the Designer in Labels (default) and Values modes plus a hover state; save a preset preview and verify `preview.png` still shows mock values, and confirm anchored windows did not move across toggles.
