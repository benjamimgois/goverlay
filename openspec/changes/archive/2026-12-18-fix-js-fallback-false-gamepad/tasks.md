# Tasks

## 1. Strict js button matching

- [x] 1.1 Narrow `HasGamepadButtons` in `gamepad_input.pas` to accept only `$130..$13F` (update the range constants/comments) — verify `make test-gui` compiles and the updated expectations in 1.2 pass
- [x] 1.2 Update `TestGamepadJsFallbackRejectsMouse` in `tests/gui/gui_test_cases.pas`: mouse-only rejected, `$124` (ASRock `BTN_TOP2`) rejected, `$120`-only rejected, `$130/$131` accepted — verify `make test-gui` passes

## 2. Rest-position probe on js open

- [x] 2.1 Add pure helper `JsRestPositionAtRail(const AState: TGamepadState): Boolean` (>=30000 on LeftX/LeftY/RightX/RightY only) and export it in the interface — verify logic tests in 2.3 compile against it
- [x] 2.2 In `OpenJsController`, after `IsJsGamepad`, drain the fd non-blocking until `EAGAIN` (bounded) into a temporary state via `ApplyJsEventToState`; reject (close, continue scan) when the helper fires, otherwise seed `FState` from the snapshot — verify acceptance paths unchanged for centred devices (logic tests + build)
- [x] 2.3 Add logic tests for the helper: rail on any consumed stick axis rejects, centred accepts, trigger/unused-axis extremes alone do not reject — verify `make test-logic` passes

## 3. Integration verification

- [x] 3.1 Run `make test` (logic + gui layers) and confirm both suites pass with the new expectations (logic ran under `unshare -rm` with tmpfs over `/usr/share/steam/compatibilitytools.d` — plain env has one pre-existing, unrelated failure in `TestBgmodDlssNr32BitDx8FindsDxvkD3D8` caused by the system-wide `proton-cachyos-slr` d3d8.dll being "newest"; gui passes plain)
- [x] 3.2 Run `openspec validate fix-js-fallback-false-gamepad` and confirm it passes
- [ ] 3.3 Manual check if hardware available: ASRock-only system shows no prompt/cursor movement with navigation enabled; a real gamepad (SDL, evdev, or js-only) still navigates — record result on issue #521 when closing it
