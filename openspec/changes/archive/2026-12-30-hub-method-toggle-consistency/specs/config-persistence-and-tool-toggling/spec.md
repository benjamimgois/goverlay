# Spec Delta

## ADDED Requirements

### Requirement: Method Selection Controls Activation for Method-Based Tools
For **Upscaler**, **Frame Generation**, and **Reshade method**, selecting a non-`None` method inside the tool's configuration tab SHALL automatically enable that tool's `GOVERLAY_*` flag and passive sidebar dot, while selecting `None` SHALL disable it. Passive sidebar dots SHALL only light up when at least one tool in that category has a real active state (never for `None` methods).

#### Scenario: Selecting an upscaler method enables Upscalers
- **WHEN** the user selects `OptiScaler`, `DLSS Enabler`, `HelixSR`, or `DLSS-NR` on the Optiscaler tab
- **THEN** the system persists `GOVERLAY_OPTISCALER=1` and updates the Upscalers sidebar dot to active

#### Scenario: Selecting None upscaler disables Upscaler
- **WHEN** the user selects `None` on the Optiscaler tab
- **THEN** the system persists `GOVERLAY_OPTISCALER=0` and `UPSCALER_TYPE=2` and refreshes the Hub and sidebar dot state

#### Scenario: Selecting None frame interpolation disables Frame Generation
- **WHEN** the user selects `None` on the Frame Interpolation tab
- **THEN** the system persists `GOVERLAY_LOSSLESS=0` and `INTERPOLATION_METHOD=none` and refreshes the Hub and sidebar dot state
