# Spec Delta

## ADDED Requirements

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
