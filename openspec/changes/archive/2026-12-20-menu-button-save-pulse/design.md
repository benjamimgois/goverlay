# Design

## Context

See `proposal.md` for motivation. Currently, `Tgoverlayform.ShowSavedStatus` ([overlayunit.pas](file:///mnt/NVME/Software/goverlay/overlayunit.pas#L8778-L8794)) calls `FFloatingToast.ShowToast('Settings saved')`, which renders a floating badge at the bottom-left of `goverlayPanel`, overlapping tab controls. Meanwhile, `popupBitBtn` (`☰`) sits in the fixed `goverlaybarPanel` bottom bar and `savedStatusTimer` already manages a ~1.8–2.0s reset window.

## Goals / Non-Goals

**Goals:**
- Replace the routine auto-save floating toast with an animated border pulse + `✓ Saved` state on `popupBitBtn`.
- Keep `popupBitBtn` clickable at all times (opening `popsaveMenu` works even during the pulse).
- Respect both light and dark themes cleanly.

**Non-Goals:**
- Removing `TFloatingToast` completely (still used for `ntWarning` alerts).
- Redesigning the `goverlaybarPanel` layout or moving `popupBitBtn`.

## Decisions

1. **Wrapper `TPanel` / `TPaintBox` + `TTimer` around `popupBitBtn`**:
   - Native Qt6 `TBitBtn` styling does not support smooth animated border opacity/glow transitions on its own.
   - Placing `popupBitBtn` inside a small borderless/custom-painted container (or painting the animated border on a `TPaintBox` behind/around `popupBitBtn` inside `goverlaybarPanel`) with a `TTimer` (~30–40ms step) allows smooth 2-cycle cyan/green border pulse animation without fighting Qt6 native button rendering.
2. **State management**:
   - `ShowSavedStatus` sets `popupBitBtn.Caption := '✓ Saved'` (and accent font color), resets the pulse phase to 0, starts the pulse `TTimer`, and restarts `savedStatusTimer` (1800ms).
   - `savedStatusTimerTimer` stops the pulse `TTimer`, clears the custom border highlight, and restores `popupBitBtn.Caption := '☰'` (or its original caption/glyph).

## Risks / Trade-offs

- **Button width jump when switching `☰` → `✓ Saved`** → Mitigation: Ensure `popupBitBtn` (or its wrapper) either uses a consistent minimum width or smoothly centers without shifting adjacent controls in `goverlaybarPanel`.
- **Qt6 native button background overriding text color** → Mitigation: Test in Qt6 build (`--ws=qt6`) and use `Font.Color` / custom-painted wrapper feedback so `✓ Saved` is clearly legible in both dark and light themes.
