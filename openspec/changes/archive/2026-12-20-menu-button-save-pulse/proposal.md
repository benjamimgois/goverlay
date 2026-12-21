# Proposal

## Why

The current floating auto-save toast (`TFloatingToast`) appears in the bottom-left corner of `goverlayPanel` over tab content, which can obscure controls and labels. Replacing the auto-save toast with an animated pulse and `✓ Saved` state directly on the bottom bar menu button (`popupBitBtn`) provides clear save confirmation without covering any UI content.

## What Changes

- Replace the auto-save `TFloatingToast.ShowToast('Settings saved')` trigger in `Tgoverlayform.ShowSavedStatus` with an animated pulse feedback on the bottom bar menu button (`popupBitBtn`).
- Wrap or pair `popupBitBtn` with a styled `TPanel`/`TPaintBox` and `TTimer` animation that transitions the button to `✓ Saved` with a pulsing cyan/green border (~1.8s total duration) before restoring the default `☰` menu state.
- Keep `FFloatingToast` intact for non-autosave warning/error notifications (e.g., `ntWarning` download/permission alerts).
- Ensure `savedStatusTimer` and rapid consecutive saves restart the pulse cleanly without visual glitches.

## Capabilities

### New Capabilities
- `autosave-menu-feedback`: Animated save-confirmation feedback on the bottom bar menu button (`popupBitBtn`) that replaces the floating auto-save toast.

### Modified Capabilities

## Impact

- [overlayunit.pas](file:///mnt/NVME/Software/goverlay/overlayunit.pas): `ShowSavedStatus`, `savedStatusTimerTimer`, and `popupBitBtn` setup in `goverlaybarPanel`.
- [floating_overlay.pas](file:///mnt/NVME/Software/goverlay/floating_overlay.pas): `TFloatingToast` remains available for warning/error notifications; no longer triggered on routine auto-saves.
- [tests/gui/gui_test_cases.pas](file:///mnt/NVME/Software/goverlay/tests/gui/gui_test_cases.pas): verify menu button transitions to `✓ Saved` and restores `☰` after timer completion.
