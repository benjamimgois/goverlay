# gamepad-ui-navigation Specification

## Purpose

Provides full gamepad/joystick navigation for Goverlay's Qt6 UI in Gamescope/SteamOS and desktop Linux sessions, combining 2D spatial focus navigation, slider/dropdown edit mode, SteamOS virtual keyboard integration, and a right-stick virtual mouse fallback.

## Requirements

### Requirement: Hybrid Gamepad Input Backend
The system SHALL detect and read connected gamepads non-blockingly at runtime via dynamic loading of SDL2, falling back automatically to Linux evdev and joystick device interfaces when SDL2 is unavailable, with deadzone filtering, directional auto-repeat, and periodic hotplug re-scanning.

#### Scenario: SDL2 available at runtime
- **WHEN** the application runs on a system with `libSDL2-2.0.so.0` installed and a controller connected
- **THEN** the backend opens the controller via SDL2 without requiring compile-time SDL2 linkage and emits normalized directional and button actions

#### Scenario: SDL2 unavailable fallback to kernel input
- **WHEN** `libSDL2-2.0.so.0` cannot be loaded at runtime
- **THEN** the backend falls back to Linux `evdev` or `/dev/input/js*` devices without failing application startup

#### Scenario: No controller connected
- **WHEN** no gamepad is attached
- **THEN** the UI remains responsive and the backend periodically re-scans for newly connected controllers without blocking the UI thread

### Requirement: Active-Window Guard and Settings Toggle
The system SHALL process gamepad input only when Goverlay's application window or one of its modal dialogs is active, and SHALL provide a persisted Settings toggle (`GamepadNavigation`, enabled by default) to disable gamepad handling.

#### Scenario: Goverlay unfocused while a game is running
- **WHEN** Goverlay is open in the background while another window or game has focus
- **THEN** gamepad inputs are ignored and do not change Goverlay controls or trigger actions

#### Scenario: User disables gamepad navigation in Settings
- **WHEN** the user unchecks `Gamepad navigation` in the Settings menu
- **THEN** `GamepadNavigation=0` is saved to `goverlay.conf` and gamepad polling stops immediately

### Requirement: Spatial 2D Focus Navigation and Auto-Scroll
The system SHALL navigate focus spatially in 2D across visible, enabled controls on the active window or modal dialog using D-Pad or Left Stick, auto-scroll `TScrollBox` containers to keep focused controls visible, and support `LB`/`RB` sub-tab switching, `B` hierarchical back, `X` contextual tool toggle, `Y` context menu, and `Start` save.

#### Scenario: Navigating between controls and scrolling
- **WHEN** the user presses D-Pad or Left Stick directions on the active tab or modal dialog
- **THEN** focus moves to the nearest geometric neighbor in that direction and scrolls any enclosing `TScrollBox` so the focused control is fully visible

#### Scenario: Sub-tab switching and hierarchical back
- **WHEN** the user presses `LB` or `RB` while a multi-tab page control is visible
- **THEN** the active sub-tab cycles backward or forward, and pressing `B` exits edit mode, closes an active modal/popup, or returns focus to the sidebar / Games list

### Requirement: Edit Mode for TrackBars and ComboBoxes
The system SHALL toggle an inline Edit Mode when pressing `A` on a focused `TTrackBar` or `TComboBox`, allowing `Left`/`Right` or `Up`/`Down` to adjust the slider value or cycle dropdown items directly without opening native Qt6 popups, and exiting Edit Mode on `A` or `B`.

#### Scenario: Adjusting a slider in Edit Mode
- **WHEN** a `TTrackBar` is focused and the user presses `A` followed by `Right` or `Left`
- **THEN** Edit Mode activates, `Right`/`Left` steps the slider position, and pressing `A` or `B` exits Edit Mode back to spatial navigation

#### Scenario: Cycling a dropdown in Edit Mode
- **WHEN** a `TComboBox` is focused and the user presses `A` followed by `Right`/`Down` or `Left`/`Up`
- **THEN** Edit Mode cycles `ItemIndex` and fires `OnChange` without opening a native popup menu, and pressing `A` or `B` exits Edit Mode

### Requirement: SteamOS Virtual Keyboard on Text Inputs
The system SHALL focus a `TEdit` control when `A` is pressed on it and, when running inside a SteamOS or Gamescope session, request the SteamOS virtual keyboard non-blockingly; pressing `B` removes focus from the text field.

#### Scenario: Activating a text input in SteamOS/Gamescope
- **WHEN** a `TEdit` control is focused and the user presses `A` inside a SteamOS or Gamescope session
- **THEN** the text field receives keyboard focus and the system invokes `steam://open/keyboard` asynchronously without freezing the UI

### Requirement: Right Stick Virtual Mouse Fallback
The system SHALL switch to Virtual Mouse Mode when the Right Stick is deflected beyond its deadzone, moving the cursor smoothly and mapping `RT`/`R3` to left-click and `LT` to right-click, and SHALL return immediately to Spatial Focus Mode when D-Pad or Left Stick input occurs.

#### Scenario: Cursor movement and click fallback
- **WHEN** the user deflects the Right Stick beyond the deadzone and presses `RT` or `LT`
- **THEN** the pointer moves smoothly (via `XTest` on X11/XWayland or in-window fallback on pure Wayland) and dispatches a left-click (`RT`/`R3`) or right-click (`LT`)

#### Scenario: Returning to spatial focus
- **WHEN** the user is in Virtual Mouse Mode and presses any D-Pad or Left Stick direction
- **THEN** Virtual Mouse Mode deactivates and spatial focus navigation resumes

### Requirement: Universal Focus Ring and Contextual Hint Bar
The system SHALL render a high-contrast 4-edge focus ring around the currently focused native or custom control on the active window, and display a contextual bottom button-hint bar that stays hidden on desktop until gamepad input is received.

#### Scenario: Focus ring adapts to focus and edit states
- **WHEN** a native or custom control (`TToggleSwitch`, game card, sidebar item, button, slider, dropdown) receives gamepad focus
- **THEN** the focus ring frames the control in cyan during navigation and switches to amber while in Edit Mode

#### Scenario: Hint bar visibility and contextual labels
- **WHEN** Goverlay starts on a desktop session with no gamepad input yet
- **THEN** the bottom hint bar remains hidden until the first gamepad action arrives, after which it displays context-appropriate button prompts for the focused control
