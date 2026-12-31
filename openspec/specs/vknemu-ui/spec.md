# vknemu-ui Specification

## Purpose
TBD - created by archiving change vknemu-onoff-toggle-disabled-state. Update Purpose after archive.

## Requirements

### Requirement: Explicit ON/OFF Pill Toggle for vkNemu
The Idle Limiter card shall use the sidebar-style ON/OFF pill button (`TSpeedButton` with `globalbuttonImageList`) positioned in the section header.

#### Scenario: User toggles vkNemu state
- GIVEN the application is running and the Performance tab is active
- WHEN the user clicks `FVkNemuToggleBtn`
- THEN `FVkNemuCheckBox.Checked` toggles between True and False
- AND `FVkNemuToggleBtn.ImageIndex` updates to 1 (green `ON`) when enabled and 0 (gray `OFF`) when disabled.

### Requirement: Visual Dimming when vkNemu is Disabled
When vkNemu is disabled, all child controls, labels, and the flow card inside `FVkNemuSec` shall be visually dormant and disabled.

#### Scenario: vkNemu is in disabled state
- GIVEN vkNemu is disabled
- THEN `FVkNemuIdleFpsSpin`, `FVkNemuTimeoutSpin`, `FVkNemuInputCombo`, `FVkNemuDelaySpin`, and `FVkNemuUnfocusedToggle` are disabled
- AND all control labels display in dimmed muted text color
- AND `FVkNemuFlowCard` renders with dimmed background and muted text and arrow colors.

### Requirement: Frame Limiter Profiles Header ON/OFF Toggle
The Frame Limiter `Profiles` card SHALL include an explicit ON/OFF toggle switch in the card header aligned on the same row as the `Profiles` title, governing the enabled state of the Frame Limiter presets (`Gaming`, `eSports`, `Mobile`, `Custom`). When toggled OFF, all four preset cards SHALL remain visible in an inactive/dimmed state (no accent border/fill), the last selected profile SHALL be remembered, and clicking any preset card directly while OFF SHALL automatically turn the toggle ON and activate that preset in a single click.

#### Scenario: User toggles Frame Limiter Profiles OFF
- **WHEN** the user switches the `Profiles` header toggle OFF
- **THEN** the system disables the active frame limiter state, keeps the four preset cards visible without active border/fill highlighting and with dimmed icon/text styling, and remembers the last selected profile.

#### Scenario: User toggles Frame Limiter Profiles back ON
- **WHEN** the user switches the `Profiles` header toggle ON after it was OFF
- **THEN** the system restores the last selected profile (defaulting to `Custom` if none was previously selected) and re-applies its active card highlight.

#### Scenario: One-click preset activation while toggled OFF
- **WHEN** the `Profiles` header toggle is OFF and the user clicks any preset card (e.g., `Gaming`)
- **THEN** the system turns the header toggle ON and activates the clicked preset in a single click.
