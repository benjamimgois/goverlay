# Spec Delta

## ADDED Requirements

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
