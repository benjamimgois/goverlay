# Proposal

## Why

Gamepad navigation fails in two user-visible cases on Steam Deck / Gamescope:

1. On launch, while the Library tab is active, gamepad input is ignored and the focus ring and hint bar never appear. Clicking the `Library` sidebar item does not help because `Screen.ActiveForm` remains `nil` until a real focusable control receives focus; switching to another sidebar section fixes it.
2. On the custom-painted `Tweaks` tab, the gamepad can only focus the real master `TToggleSwitch`. The tweak rows and Launch Arguments rows are painted inside `TPaintBox` controls and are invisible to the native focus traversal, so users cannot navigate or toggle them with a controller.

## What Changes

- Make the active-window guard treat the visible active main form as valid even when `Screen.ActiveForm` is unset because no LCL control has focus yet, so gamepad input works on the initial Library tab.
- Start gamepad device scanning promptly after startup instead of waiting for the initial 2-second poll timer interval.
- Extend `TGamepadNavManager` with virtual/custom focus targets (bounds, activation, scope/visibility, and scroll-into-view) so custom-painted rows can participate in spatial focus navigation, focus-ring rendering, and auto-scroll.
- Expose all navigable `Tweaks` rows (predefined tweaks and custom variables) and `Launch Arguments` rows (predefined, custom and ordered command sections) as virtual focus targets, with `A` toggling the focused row and rows disabled when the master Tweaks toggle is OFF.
- Keep advanced row actions (edit, copy, reorder, delete, add) out of the first gamepad pass; they remain reachable by mouse/right-stick virtual mouse.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `gamepad-ui-navigation`: Gamepad input must work from the initial Library view even before any native control has focus, and custom-painted `Tweaks` / `Launch Arguments` rows must be focusable, toggleable and scroll-into-view targets in spatial navigation.

## Impact

- `gamepad_nav.pas`: active-window guard, virtual focus target support, focus ring for virtual targets, scroll-into-view.
- `overlayunit.pas`: startup gamepad polling kickoff.
- `tweaks_md3.pas`: register and activate virtual targets for Tweaks and Launch Arguments rows, synchronize focus with scroll and redraw.
- `tests/gui/gui_test_cases.pas` and `tests/logic/logic_test_cases.pas`: regression coverage for the Library active-state guard and virtual target navigation/toggling.
