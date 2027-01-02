# Tasks

## 1. Reapply Hub styles on every show

- [x] 1.1 Update `TGameHubHelper` so `ApplyTheme` runs on every Hub display after the Games tab handles are recreated (call from `ShowGameHub`/`ShowGlobalHub` or `RefreshHub` per design.md), and verify the project compiles with `make goverlay` (lazbuild).
- [x] 1.2 Confirm the re-application stays idempotent and lightweight for toggle-triggered `RefreshHub` calls (no duplicated style constants and no unnecessary hero recomposition), verified by code review and the Hub toggle behavior still working in the GUI test suite.

## 2. Regression coverage

- [x] 2.1 Add a GUI test in `tests/gui/gui_test_cases.pas` that opens the Game Hub, navigates to a sidebar tool tab and back (forcing `gamesTabSheet` hide/show handle recreation), and asserts the Apply button's native Qt stylesheet still contains the cyan accent rules; verify the test passes with `make test-gui`.
- [x] 2.2 Extend the regression test to cover the Global Hub return path and repeated Hub entries in the same session, asserting the Apply accent style persists each time; verify with `make test-gui`.

## 3. Integration verification

- [x] 3.1 Run `make test-logic` and `make test-gui` and confirm the full suites pass.
- [ ] 3.2 When a display is available, manually verify Hub → sidebar tool tab → Hub keeps the Apply button cyan in both Game and Global modes.

## Workflow follow-up

- Archive the change after implementation and tests are verified.
