# optiscaler-shortcut-persistence Specification

## Purpose

Persists the OptiScaler overlay toggle shortcut key immediately upon key capture so custom keybindings survive tab switches, profile reloads, and in-game launches.

## Requirements

### Requirement: Immediate persistence of captured OptiScaler toggle key
The system SHALL persist the captured Windows virtual-key hex code (`0xNN`) to `OptiScaler.ini` (`[Menu]` `ShortcutKey`) immediately after the user assigns a key in the OptiScaler toggle capture dialog, and SHALL display the saved status feedback.

#### Scenario: Capturing a non-default key and switching tabs
- **WHEN** the user opens the OptiScaler toggle capture dialog, presses `PageUp` (`0x21`) or `Numpad*` (`0x6a`), switches to another tab (such as Frame Interpolation), and switches back to the OptiScaler tab
- **THEN** `OptiScaler.ini` contains `ShortcutKey=0x21` (or `ShortcutKey=0x6a`) under `[Menu]` and the OptiScaler toggle button continues to display `⌨ PageUp` (or `⌨ Numpad*`)

#### Scenario: Capturing a key while config is loading
- **WHEN** a key capture event occurs while configuration loading is in progress
- **THEN** the system SHALL NOT trigger an unintended save

#### Scenario: Capturing a key with Unmanaged INI enabled
- **WHEN** the user captures a new OptiScaler toggle key while Unmanaged INI mode is active
- **THEN** `SaveOptiScalerConfigCore` SHALL leave the user's unmanaged `OptiScaler.ini` unmodified on disk
### Requirement: Arbitrary virtual-key storage in OptiScaler shortcut control
The system SHALL store any valid captured Windows virtual-key hex code without restricting it to the predefined combo-box item list (`0x2d`, `0x70`–`0x73`).

#### Scenario: Non-predefined key survives save and reload
- **WHEN** a key outside the predefined combo-box list (e.g., `PageUp` / `0x21` or `Numpad*` / `0x6a`) is captured and saved
- **THEN** reloading the OptiScaler configuration populates the toggle button with the captured key rather than reverting to `Insert` (`0x2d`)
