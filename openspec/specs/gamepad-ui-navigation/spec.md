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

### Requirement: Universal Focus Ring and Contextual Hint Bar
The system SHALL render a high-contrast 4-edge focus ring around the currently focused native or custom control on the active window, and display a contextual bottom button-hint bar that stays hidden on desktop until gamepad input is received.

#### Scenario: Focus ring adapts to focus and edit states
- **WHEN** a native or custom control (`TToggleSwitch`, game card, sidebar item, button, slider, dropdown) receives gamepad focus
- **THEN** the focus ring frames the control in cyan during navigation and switches to amber while in Edit Mode

#### Scenario: Hint bar visibility and contextual labels
- **WHEN** Goverlay starts on a desktop session with no gamepad input yet
- **THEN** the bottom hint bar remains hidden until the first gamepad action arrives, after which it displays context-appropriate button prompts for the focused control

### Requirement: Joystick Fallback Requires Gamepad Face Buttons

When SDL2 and evdev yield no controller, the system SHALL accept a `/dev/input/js*` device as a gamepad only if its button map contains at least one gamepad face-button code in the `BTN_SOUTH` range (`$130..$13F`). A device whose buttons are only in the wider joystick range (`$120..$12F`), mouse buttons, or other ranges SHALL NOT be opened as a gamepad.

#### Scenario: Non-gamepad HID device with a js node

- **WHEN** the only `/dev/input/js*` device is a non-gamepad HID device (e.g. a motherboard RGB controller) with a joystick-range button such as `BTN_TOP2` (`$124`) but no `BTN_SOUTH`-range button, and no real gamepad is connected
- **THEN** gamepad navigation stays idle: no input-control permission prompt, no cursor movement, and no focus navigation occurs

#### Scenario: Real gamepad reached only via the js fallback

- **WHEN** SDL2 and evdev find no controller but a connected gamepad exposes a `/dev/input/js*` node whose button map includes a `BTN_SOUTH`-range button
- **THEN** the js fallback opens it and directional, button, and right-stick actions work as with the other backends

#### Scenario: Virtual absolute mouse from a streaming host

- **WHEN** a `js*` device exposes only mouse buttons, as with the virtual absolute mouse reported in #512
- **THEN** the device is rejected and does not drive navigation or the virtual mouse

### Requirement: Joystick Fallback Rest-Position Check

Before accepting a `/dev/input/js*` device, the system SHALL inspect the initial resting position of the stick axes it consumes (left stick X/Y and right stick X/Y) and SHALL reject the device for this scan when any of those axes rests near the rail (`abs >= 30000` of the `[-32768, 32767]` range). Axes the navigation does not consume as sticks, including triggers, SHALL NOT by themselves cause rejection. Rejection SHALL NOT block later `js*` devices in the same scan.

#### Scenario: Device resting with a stick at the rail

- **WHEN** a qualifying `js*` device reports initial axis values with a consumed stick axis near `-32767` or `32767`
- **THEN** the device is skipped for this scan, scanning continues with the next `js*` node, and no cursor or focus movement is generated from its resting values

#### Scenario: Device resting centred

- **WHEN** a qualifying `js*` device reports initial stick axes near centre
- **THEN** the device is accepted and its initial state seeds live polling without a spurious first action

#### Scenario: Real gamepad opened while a stick is held tilted

- **WHEN** a real gamepad is first scanned while the user holds a stick fully deflected, and the user then releases it near centre
- **THEN** the tilted scan rejects the device, and a subsequent periodic hotplug re-scan accepts it once its sticks rest near centre

#### Scenario: Only non-stick axes rest at the rail

- **WHEN** a qualifying `js*` device has centred stick axes but an unconsumed or trigger axis resting at an extreme
- **THEN** the device is still accepted, because the rest-position check applies only to consumed stick axes

### Requirement: Themes mural cards join spatial focus traversal

While `Themes` is active, its visible cards and the pinned `Stock` hero
SHALL be spatial-focus targets like native controls: D-Pad/stick moves
focus geometrically (across sections), auto-scroll keeps the focused card
visible, and confirm activates it like a click. On other tabs, mural
cards SHALL NOT receive focus.

#### Scenario: D-Pad traverses mural cards and scrolls to focus

- **WHEN** the user presses D-Pad directions while the `Themes` tab is
  active and focus is on a mural card
- **THEN** focus moves to the nearest card in that direction across
  sections, and the mural scrolls so the focused card is fully visible

#### Scenario: Confirm on a focused card applies its theme

- **WHEN** a mural card holds gamepad focus and the user presses the
  confirm (south) button
- **THEN** the card's theme is applied with click semantics and the
  `Active` badge moves to it

#### Scenario: Mural excluded outside the Themes tab

- **WHEN** the user switches to `Designer` or `Settings` while navigating
  by gamepad
- **THEN** mural cards no longer receive traversal focus and no focus ring
  is shown on them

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

### Requirement: Right Stick Scroll
The system SHALL scroll the focused scrollable surface when the Right Stick is deflected beyond its deadzone, or the active tab's primary visible scrollable surface when focus is not inside one, using progressive speed and fractional pixel accumulation, while preserving spatial focus navigation and never entering a virtual-mouse mode.

#### Scenario: Right Stick scrolls the focused scrollable surface
- **WHEN** the user deflects the Right Stick vertically on a tab whose focused control is inside a scrollable surface
- **THEN** that surface scrolls smoothly in the matching direction without moving focus or showing a virtual cursor

#### Scenario: Right Stick scrolls the active tab without a focused scroller
- **WHEN** the user deflects the Right Stick while focus is outside a scrollable control (for example, on the sidebar)
- **THEN** the active tab's primary visible scrollable surface scrolls smoothly

#### Scenario: Right Stick up/down reverses smoothly
- **WHEN** the user deflects the Right Stick back in the opposite direction
- **THEN** fractional residue from the previous direction is discarded and scrolling reverses in the new direction

### Requirement: Floating click-through gamepad hint pill
The contextual gamepad button-hint bar SHALL render as a compact floating pill overlay positioned near the bottom-center with margins, SHALL NOT reserve layout space or obscure controls as a full-width bar, SHALL avoid colliding with the floating action dock, SHALL be click-through, and SHALL render controller button glyphs alongside labels.

#### Scenario: Hint pill visible while gamepad active
- **WHEN** the first gamepad action arrives and the contextual hint bar is shown
- **THEN** it appears as a rounded pill floating above the bottom content edge, sized to its hint content, without changing the main content's layout bounds

#### Scenario: Controller button glyphs rendered
- **WHEN** the hint text contains tokens such as `[A]`, `[B]`, `[X]`, `[Y]`, `[D-Pad]`, `[LB/RB]`, `[LT/RT]`, `[RS]`, `[Start]`, or `[Left/Right]`
- **THEN** the pill paints the matching button glyph/icon next to each contextual label instead of literal bracket text

#### Scenario: Pointer or wheel crosses the hint pill
- **WHEN** the pointer or touchpad/wheel interaction occurs over the hint pill area
- **THEN** the click or scroll is delivered to the underlying control and the pill does not consume it

#### Scenario: Hint pill and floating action dock are both visible
- **WHEN** the active tab shows both the floating action dock at the bottom-right and the gamepad hint pill
- **THEN** the hint pill repositions so the two overlays do not overlap
