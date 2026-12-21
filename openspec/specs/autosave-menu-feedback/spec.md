# autosave-menu-feedback Specification

## Purpose

Provide non-intrusive auto-save confirmation directly on the bottom bar menu button (`popupBitBtn`) with an animated border pulse so tab content is never obscured by floating save toasts.

## Requirements

### Requirement: Menu button indicates auto-save completion with animated pulse
The system SHALL display auto-save completion directly on the bottom bar menu button (`popupBitBtn`) by transitioning it to a `✓ Saved` state with an animated border pulse for approximately 1.8 seconds before restoring the default menu appearance (`☰`).

#### Scenario: Auto-save completes after user changes a setting
- **WHEN** an auto-save operation completes and triggers `ShowSavedStatus`
- **THEN** the floating auto-save toast SHALL NOT be displayed for routine auto-save confirmation
- **THEN** the bottom bar menu button SHALL display `✓ Saved` and play a border pulse animation for ~1.8 seconds
- **THEN** the menu button SHALL restore its default `☰` caption and styling when the timer expires

#### Scenario: Consecutive auto-saves restart the pulse cleanly
- **WHEN** a new auto-save completes while the previous `✓ Saved` pulse animation is still active
- **THEN** the pulse animation and reset timer SHALL restart from the beginning without visual glitches or stuck state
### Requirement: Floating toast remains reserved for warning and error notifications
The system SHALL continue using `FFloatingToast` for explicit warning or error alerts that require user attention.

#### Scenario: Warning alert is triggered
- **WHEN** `FFloatingToast.ShowToast(ntWarning, ...)` is called
- **THEN** the floating warning toast SHALL still be shown as before
