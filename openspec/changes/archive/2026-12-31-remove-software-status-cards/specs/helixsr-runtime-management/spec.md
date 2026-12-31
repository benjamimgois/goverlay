# Spec Delta

## ADDED Requirements

### Requirement: HelixSR License Button in Options Header
The system SHALL relocate the HelixSR `View License` button (`FOsHelixLicenseBtn`) into the header of the HelixSR options card so it is visible exclusively when the `HelixSR` method is selected, without requiring `FOsStatusCard` to be visible.

#### Scenario: Viewing HelixSR method with License button in header
- **WHEN** the user selects `HelixSR` on the OptiScaler tab
- **THEN** `FOsStatusCard` is hidden
- **AND** `FOsHelixLicenseBtn` is visible in the HelixSR options card header and opens the HelixSR license dialog when clicked.

#### Scenario: Switching away from HelixSR method
- **WHEN** the user selects any other method or toggles OptiScaler OFF
- **THEN** `FOsHelixLicenseBtn` is hidden.
