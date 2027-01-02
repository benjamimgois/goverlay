# Spec Delta

## MODIFIED Requirements

### Requirement: Active-Window Guard and Settings Toggle
The system SHALL process gamepad input only when Goverlay's application window or one of its modal dialogs is active, and SHALL provide a persisted Settings toggle (`GamepadNavigation`, enabled by default) to disable gamepad handling. A visible, active Goverlay main window SHALL count as active even when no individual native control currently has keyboard focus.

#### Scenario: Goverlay unfocused while a game is running
- **WHEN** Goverlay is open in the background while another window or game has focus
- **THEN** gamepad inputs are ignored and do not change Goverlay controls or trigger actions

#### Scenario: User disables gamepad navigation in Settings
- **WHEN** the user unchecks `Gamepad navigation` in the Settings menu
- **THEN** `GamepadNavigation=0` is saved to `goverlay.conf` and gamepad polling stops immediately

#### Scenario: Initial Library tab without a focused control
- **WHEN** Goverlay launches onto the Library tab and no native control has received keyboard focus yet
- **THEN** gamepad input is accepted, the focus ring appears on the first focus target, and the contextual hint bar is shown

## ADDED Requirements

### Requirement: Prompt Gamepad Startup Discovery
When a controller is already connected at launch, the system SHALL perform the initial device scan without waiting for the first periodic timer interval so the first controller input is handled promptly after the window appears.

#### Scenario: Controller connected before application launch
- **WHEN** Goverlay starts with a controller already connected and the user presses a direction after the window appears
- **THEN** focus navigation and the hint bar respond without requiring a sidebar click or an initial polling delay

### Requirement: Custom-painted tab rows join spatial focus traversal
On tabs whose rows are custom-painted rather than implemented as native controls (`Tweaks` and `Launch Arguments`), visible and enabled rows SHALL be spatial-focus targets: D-Pad or Left Stick moves focus geometrically across rows, the focus ring frames the focused row, auto-scroll keeps it visible, and confirm toggles it. Rows SHALL NOT receive focus when their tab is inactive or when the Tweaks master toggle is OFF.

#### Scenario: D-Pad traverses and toggles tweak rows
- **WHEN** the `Tweaks` tab is active, the master toggle is ON, and the user moves with D-Pad or Left Stick across the tweak rows
- **THEN** the focus ring moves to the nearest row in that direction, scrolls the content so the row is visible, and pressing confirm toggles that row

#### Scenario: Launch Arguments rows are navigable
- **WHEN** the `Launch Arguments` tab is active and the user navigates with D-Pad or Left Stick
- **THEN** focus moves across the predefined and custom argument rows and pressing confirm toggles the focused row

#### Scenario: Master toggle OFF disables row focus
- **WHEN** the Tweaks master toggle is OFF on the `Tweaks` tab
- **THEN** tweak rows are not focusable or toggleable, and only the master toggle remains actionable

#### Scenario: Custom rows excluded outside their tab
- **WHEN** the user switches away from `Tweaks` or `Launch Arguments`
- **THEN** their custom rows no longer receive spatial focus and no focus ring is shown on them
