# Design

## Context

See proposal.md for motivation (issue #521). Current state in `gamepad_input.pas`:

- `TryOpenController` (:600) tries SDL2, then evdev, then js. Only when backend is none does `Poll` re-scan, every `GAMEPAD_HOTPLUG_SCAN_MS` (2s, :738).
- evdev already gates on `BTN_SOUTH` (:564); SDL gates on its controller database (`FSDL_IsGameController`, :530). The js path is the loosest: `IsJsGamepad` (:267) + `HasGamepadButtons` (:254) accept any single button in `$120..$13F`.
- `PollJs` (:665) reads the kernel's `JS_EVENT_INIT` batch as live events because `ApplyJsEventToState` masks the type with `$7F` (:293), ignoring the `$80` init bit. A fake device's resting rails therefore become `TGamepadState` on the first poll, and `NormalizeStickAxis(-32767) = -1.0` sails past every deadzone downstream.
- `HasGamepadButtons` is an exported pure helper with an existing test (`tests/gui/gui_test_cases.pas:12393`, written for #512) asserting `$120` qualifies — that expectation is deliberately reversed here.

## Goals / Non-Goals

**Goals:**

- Reject non-gamepad `js*` devices before any input action can be generated from them.
- Keep the js fallback working for real gamepads SDL2/evdev miss, including the plug-in-while-tilted case (self-healing via re-scan).
- Keep the qualification logic in pure, unit-testable helpers, matching the existing style (`NormalizeStickAxis`, `ApplyJsEventToState` tests).

**Non-Goals:**

- No Wayland XTest policy change (separate UX decision; see proposal).
- No changes to SDL2/evdev qualification, `gamepad_nav.pas`, or config.
- No general "device sanity" framework — only the two gates below.

## Decisions

### 1. Face-button range `$130..$13F` instead of only `BTN_SOUTH`

`HasGamepadButtons` changes its accepted range from `$120..$140` to `$130..$140` (`BTN_SOUTH` through `BTN_THUMB`-area codes in the existing constants block). ASRock (`$124`) and mouse-only maps fail; any face/shoulder/thumb button passes.

Alternatives considered:

- Require exactly `BTN_SOUTH`: stricter, but pads mapping only e.g. `BTN_THUMBL`/`BTN_TL` in their js map would fail for no benefit — the discriminator that matters is "gamepad-range button", matching evdev's spirit without its single-code brittleness.
- Drop the js fallback entirely and rely on SDL2+evdev: evdev covers the same hardware when `BTN_SOUTH` exists, but js remains cheap insurance for devices where evdev nodes differ in permissions/mapping; narrowing it is less disruptive than removing it.

### 2. Reject-at-open on rest position, not an arming gate

`OpenJsController` probes the device and closes/rejects it if a consumed stick axis rests near the rail. Once accepted, polling proceeds exactly as today.

Alternatives considered:

- **Arming gate** (sticks/triggers inert until seen near centre): preserves buttons/D-pad on a tilted-at-plug pad, but the fake device stays `Connected` forever, occupying the backend so a real pad plugged in later (or on `js1`) is never tried, since re-scan only happens when backend is none. Rejection-at-open keeps the scan moving and self-heals: a held-tilted pad is rejected this scan and accepted on a later 2s re-scan once released, because each open re-queues fresh `JS_EVENT_INIT` values.
- **Gate only the analog outputs in `Poll`** (zero RX/RY and direction until centred): same backend-occupation problem as the arming gate, plus it leaves a permanently-fake device "connected" (poll timer at 16ms instead of 2s).

### 3. Probe by draining the fd into a temporary state

After `IsJsGamepad`, `OpenJsController` reads non-blocking events until `EAGAIN` (bounded loop), applying them to a zeroed temporary `TGamepadState` via the existing `ApplyJsEventToState`. Event-type bits are irrelevant for the probe: the snapshot is the device's current position whether events are init-synthesised or live. If accepted, `FState` seeds from the temp state, so the init batch is not re-interpreted as fresh input on first poll.

Alternatives considered:

- `EVIOCGABS` on the matching `/dev/input/event*` node: needs a js→event node mapping that does not reliably exist in `TGamepadInput` today; the drain reuses verified code and the same fd.
- Saving/restoring kernel buffer state: not possible; seeding is the correct equivalent because remaining queued events are simply consumed by subsequent polls.

### 4. Probe scope and threshold

- Axes judged: `LeftX`, `LeftY`, `RightX`, `RightY` only (js axes 0, 1, 3, 4 in the existing mapping, :313-317). Trigger axes and hat axes are excluded: trigger rest is conventionally negative on many pads, and unused axes resting at rails must not false-reject a real pad.
- Threshold: `abs >= 30000` (near-rail), not the navigation deadzone (8000). A pad with mild drift (~12000) still passes and is harmlessly filtered by existing deadzones (8000 stick, 0.45 direction, 0.25 right-stick); only rail-resting devices — the reported class, resting at exactly `-32767` — are rejected.
- The check is a pure helper over `TGamepadState` (e.g. `JsRestPositionAtRail(const AState: TGamepadState): Boolean`) so logic tests need no hardware/fd.

## Risks / Trade-offs

- [Legacy joystick-only device (`$120` only) loses js fallback] → Accepted per proposal (BREAKING note). Such a device has no face buttons for the positional A/B/X/Y js mapping anyway; SDL2/evdev coverage is unaffected.
- [Pad with a stick hardware-stuck at the rail is rejected via js] → SDL path (tried first) still accepts it; via js the stuck stick would have made navigation unusable regardless, and rejection leaves later devices scannable.
- [Init batch larger than one read, or delayed] → Drain loops until `EAGAIN` with a bound; anything unread stays queued and is consumed by normal polling after seeding, so no events are lost — worst case a borderline device is judged on a partial snapshot and corrected by the live stream.
- [Probe read catches the user moving the stick mid-open] → Same self-heal property as held-tilted plug-in: worst case one 2s scan cycle of rejection.
- [Trigger axis resting at `+32767` firing a spurious click on first poll] → Pre-existing edge (first-poll button edges use zeroed prev-state); not introduced or worsened here. Seeding `FPrevLTActive/FPrevRTActive` from the probe snapshot is a possible one-line hardening during implementation if it falls out naturally; otherwise follow-up.

## Migration Plan

No migration: behaviour change ships in the binary; `GamepadNavigation=0` workaround remains available until then. Rollback is reverting `gamepad_input.pas` qualification changes and the updated test expectations.

## Open Questions

None blocking. Whether to also seed prev-trigger state from the probe (risk above) is an implementation-time judgment that does not change the spec.
