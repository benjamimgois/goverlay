# Tasks

## 1. Menu Button Pulse Container & Animation

- [x] 1.1 Wrap or back `popupBitBtn` in `overlayunit.pas` with a `TPaintBox`/`TPanel` pulse container and `TTimer` (~30-40ms interval) that paints a 2-cycle cyan/green border pulse around the menu button, verifying `lazbuild --bm=Release goverlay.lpi` compiles cleanly.
- [x] 1.2 Update `Tgoverlayform.ShowSavedStatus` and `savedStatusTimerTimer` in `overlayunit.pas` to transition `popupBitBtn` to `✓ Saved` with the animated pulse for 1800ms instead of calling `FFloatingToast.ShowToast('Settings saved')`, restoring `☰` cleanly on timer expiry and restarting cleanly on consecutive saves; verify `FFloatingToast` still works for `ntWarning` calls.

## 2. GUI Tests & Verification

- [x] 2.1 Add/update GUI test coverage in `tests/gui/gui_test_cases.pas` verifying that `ShowSavedStatus` transitions `popupBitBtn` to `✓ Saved` without showing `FFloatingToast`, and that `savedStatusTimerTimer` restores the default `☰` state; verify `lazbuild --ws=qt6 tests/gui/gui_tests.lpi` and the new test pass.
