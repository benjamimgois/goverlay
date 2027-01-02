# Tasks

## 1. Active-Window Guard and Startup Polling

- [x] 1.1 Update `TGamepadNavManager.IsApplicationActive` in `gamepad_nav.pas` so an active application whose visible main form has no focused native child still counts as active, while leaving `GetActiveTargetForm` and unfocused suppression intact. Verify by adding a GUI regression test covering the no-`Screen.ActiveForm` Library startup state and confirming the existing unfocused test still passes.
- [x] 1.2 Change `FGamepadPollTimer` initialization in `overlayunit.pas` to perform the first controller scan promptly (short initial interval) while preserving the existing connected/inactive/hotplug intervals in `GamepadPollTimerTick`. Verify with a GUI test that the initial timer interval is short and the tick still settles on `16 ms`, `500 ms`, or `2000 ms` based on connection/window state.
- [x] 1.3 Add a GUI regression test that activates the Library tab at startup with no focused native control, sends a direction action, and verifies focus and hint-bar visibility. Verify the test fails against the old `Screen.ActiveForm`-only guard and passes with the new guard.

## 2. Virtual Focus Target Infrastructure

- [x] 2.1 Add custom focus-target registration and lifecycle support to `TGamepadNavManager` in `gamepad_nav.pas` (anchor control, dynamic bounds, enabled predicate, activation callback, ensure-visible callback, visibility validation). Verify with a GUI test using a synthetic target: focus moves to it geometrically, confirm calls activation, and unregistering or hiding the anchor clears focus.
- [x] 2.2 Extend `TGamepadFocusRing` with rectangle-based attach/clipping so a virtual target anchored to a `TPaintBox` gets the same cyan/amber ring and clips to the paint-box viewport. Verify with a GUI test that the ring is visible around a synthetic target rectangle, follows updated bounds after scroll, and hides when clipped off-viewport.
- [x] 2.3 Ensure custom targets are only offered while their owning tab is active and their anchor is visible. Verify with a GUI test that switching away from the owning tab removes the target from traversal and hides its focus ring, and switching back restores it.

## 3. Tweaks and Launch Arguments Integration

- [x] 3.1 Extract or add shared row-layout enumeration in `tweaks_md3.pas` so paint, mouse hit-testing and virtual target bounds use the same geometry for one- and two-column layouts. Verify with GUI tests that target rectangles match row positions for both widths and remain aligned after scrolling.
- [x] 3.2 Implement the virtual target provider for the `Tweaks` tab covering predefined tweak rows and custom-variable rows, including activation through the same state updates as mouse toggling and disabled predicates for master OFF, missing gamemode and mutually exclusive latency options. Verify with GUI tests: D-Pad reaches every row, `A` toggles the focused row and triggers auto-save, master OFF leaves only the master toggle focusable, and disabled rows are skipped.
- [x] 3.3 Implement the virtual target provider for the `Launch Arguments` tab covering predefined argument rows, custom argument rows and ordered command sections, with confirm toggling the focused row. Verify with GUI tests that every row is reachable spatially and toggling persists the same state as mouse click.
- [x] 3.4 Wire ensure-visible behavior for both paint boxes: focusing a row updates `FTweaksScrollPos`/`FArgsScrollPos`, redraws the paint box and keeps the focus ring aligned; tab switches and rebuilds clear stale virtual focus. Verify with GUI tests that focusing an off-screen row scrolls it into view and that switching tabs or toggling the master switch invalidates stale focus.

## 4. Integration Verification

- [x] 4.1 Run the project test suite (`make test` or the relevant logic/GUI targets) and verify all existing and new tests pass, including `TestGamepadNavigationSpatialEditModeAndGuards` and the new Library/virtual-target cases.
- [x] 4.2 Perform a manual Steam Deck verification: launch Goverlay onto Library, press D-Pad before clicking anything and confirm the focus ring/hint bar appear; then navigate `Tweaks` and `Launch Arguments` rows with D-Pad/Left Stick and toggle rows with `A` while verifying scrolling and master-toggle OFF behavior.

## Workflow follow-up

- Archive the change after implementation and verification are complete.
- Validate the updated `openspec/specs/gamepad-ui-navigation/spec.md` after archiving.
