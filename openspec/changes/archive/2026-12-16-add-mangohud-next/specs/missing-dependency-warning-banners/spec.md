# Spec Delta

## MODIFIED Requirements

### Requirement: MangoHud missing dependency banner and control deactivation
The system SHALL detect when the active MangoHud engine's binary or Flatpak extension runtime is not available on the system (`mangohud` / Classic runtime when `Classic` is active; `mangohud-next` or `libMangoHud-next.so` / `MangoHud-next.<arch>.json` when `Next` is active), display a warning banner at the top of the MangoHud tab view with engine-appropriate instructions, deactivate the active engine's configuration controls, and disable the Save button.

#### Scenario: MangoHud is not installed
- **WHEN** user opens the MangoHud tab and neither native `mangohud` nor the MangoHud Flatpak runtime extension is detected while `Classic` is active
- **THEN** the MangoHud warning banner is displayed, MangoHud configuration controls are disabled, and the Save button is disabled

#### Scenario: MangoHud is installed
- **WHEN** user opens the MangoHud tab and the active MangoHud engine (`Classic` or `Next`) is properly installed
- **THEN** no warning banner is displayed, configuration controls are enabled, and normal saving functionality is permitted

#### Scenario: MangoHud Next is selected and not installed
- **WHEN** user opens the MangoHud tab with `Next` active and neither native `mangohud-next` nor the `libMangoHud-next.so` / `MangoHud-next.<arch>.json` runtime is detected
- **THEN** the MangoHud warning banner is displayed for `mangohud-next`, Next configuration controls are disabled, and the Save button is disabled

#### Scenario: Switching engine re-evaluates dependency banner
- **WHEN** the user toggles the MangoHud engine pill between `Classic` and `Next`
- **THEN** the dependency banner visibility and control enabled state update immediately to match the newly selected engine
