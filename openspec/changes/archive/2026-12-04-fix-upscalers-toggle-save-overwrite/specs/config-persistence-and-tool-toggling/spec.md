# Spec Delta

## ADDED Requirements

### Requirement: Upscalers tab saves respect sidebar tool toggle state
When saving OptiScaler or Frame Interpolation / Lossless Scaling settings while the Upscalers tool is disabled in the sidebar, the system SHALL persist the tab configuration values in `bgmod.conf` while keeping `GOVERLAY_OPTISCALER=0` and `GOVERLAY_LOSSLESS=0`.

#### Scenario: Saving OptiScaler settings while Upscalers tool is disabled
- **WHEN** the Upscalers tool is disabled in the sidebar (`GOVERLAY_OPTISCALER=0`) and OptiScaler configuration is saved with a non-None upscaler selected
- **THEN** system writes the selected `UPSCALER_TYPE` and related settings to `bgmod.conf`
- **THEN** system writes `GOVERLAY_OPTISCALER=0` in `bgmod.conf`

#### Scenario: Saving Frame Interpolation settings while Upscalers tool is disabled
- **WHEN** the Upscalers tool is disabled in the sidebar (`GOVERLAY_LOSSLESS=0`) and Frame Interpolation configuration is saved with AFMF, MAKO, or LSFG selected
- **THEN** system writes `INTERPOLATION_METHOD` and related settings to `bgmod.conf`
- **THEN** system writes `GOVERLAY_LOSSLESS=0` in `bgmod.conf`
