# Spec Delta

## MODIFIED Requirements

### Requirement: Software Status Version Reporting
The system SHALL display the installed DLSS-NR version, target architecture, and model readiness status in the **Home** tab's Software Status section (with `FOsStatusCard` hidden on the OptiScaler tab), and SHALL display a contextual `Model DLL` row (status dot, path/state, and `Select nvngx_dlssnr.dll...` button) at the top of the **DLSS-NR** options card only when the `DLSS-NR` method is active.

#### Scenario: Displaying DLSS-NR status when installed and ready
- **WHEN** DLSS-NR runtime is installed and valid model weights are cached
- **THEN** the Home tab displays "DLSS-NR" with the installed version tag, target architecture (RDNA3/RDNA4), and a green status indicator
- **AND** when `DLSS-NR` is selected on the OptiScaler tab, its `Model DLL` row displays a green readiness indicator alongside the `Select nvngx_dlssnr.dll...` button.

#### Scenario: Displaying DLSS-NR status when weights are missing
- **WHEN** DLSS-NR runtime is present but model weights have not yet been extracted
- **THEN** the Home tab displays "DLSS-NR" with an amber status indicator indicating that the model DLL needs to be provided
- **AND** when `DLSS-NR` is selected on the OptiScaler tab, its `Model DLL` row displays an amber indicator and the `Select nvngx_dlssnr.dll...` button while `FOsStatusCard` remains hidden.
