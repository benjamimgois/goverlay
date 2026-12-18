# Proposal

## Why

Issue #521: with gamepad navigation on by default, the `/dev/input/js*` fallback accepts non-gamepad HID devices (reported: ASRock LED Controller, USB `26ce:01a2`) whose axes rest at `-32767`. Goverlay reads those axes as a deflected right stick, pins the pointer to the top-left corner via XTest on every poll tick, and — on KDE Wayland, where each XTest call re-triggers KWin's "control input devices" permission prompt — loops that prompt when denied. The `IsJsGamepad` filter added for #512 (virtual absolute mouse) only requires any button in `BTN_JOYSTICK..BTN_DIGI` (`$120..$13F`), which the ASRock device satisfies via `BTN_TOP2` (`$124`) even though it has no gamepad face buttons. This is a gap in the #512 fix, not a new code path.

## What Changes

- **BREAKING (narrowing):** the `js*` fallback now requires at least one true gamepad button code (`$130..$13F`, e.g. `BTN_SOUTH`), matching the evdev path's existing `BTN_SOUTH` requirement. Legacy joystick-only devices exposing only `BTN_TRIGGER` (`$120`) no longer qualify for the js fallback.
- **Rest-position probe on js open:** before accepting a `js*` device, Goverlay drains the initial axis state (kernel-queued `JS_EVENT_INIT` values) into a temporary state and rejects the device — continuing the scan to the next `js*` node — when any stick axis Goverlay consumes (axes 0, 1, 3, 4) rests near the rail (`abs >= 30000`). A device rejected this way blocks no later device, and the periodic hotplug re-scan naturally accepts a real gamepad once its sticks return near centre.
- Accepted js devices seed their live state from the probe snapshot instead of re-reading the init batch as live input on the first poll.
- Tests updated: js button-matching expectations (ASRock's `$124` and `$120`-only now rejected, `$130` accepted) plus rest-position probe cases.

Non-goals: Wayland XTest behaviour is unchanged in this change (no implicit-XTest-on-Wayland policy); that hardening is a separate UX decision, since it does not fix false-positive device detection. SDL2 and evdev backends are unchanged.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `gamepad-ui-navigation`: the Hybrid Gamepad Input Backend requirement gains sub-requirements for js fallback device qualification — gamepad face-button matching and rest-position rejection — so non-gamepad HID devices exposing a `js` node stay idle instead of driving navigation or the virtual mouse.

## Impact

- Code: `gamepad_input.pas` (`HasGamepadButtons` range, `IsJsGamepad`, `OpenJsController` probe). No changes to `gamepad_nav.pas`, configuration keys, or SDL2/evdev paths.
- Tests: `tests/gui/gui_test_cases.pas` (`TestGamepadJsFallbackRejectsMouse`, extends with #521 cases) and logic tests for the rest-position check.
- User-visible: systems with non-gamepad `js*` devices (e.g. motherboard RGB controllers) no longer get cursor movement or repeated input-permission prompts with no gamepad connected. Closes #521.
