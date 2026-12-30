# Spec Delta

## ADDED Requirements

### Requirement: Consistent Method-Backed Hub Toggles
For method-based tools (**Upscaler**, **Frame Generation**, **Reshade method**), the Profile Hub SHALL report a tool as ON only when a non-`None` method is active. Toggling ON from `None` SHALL select the first available method (`OptiScaler`, `LSFG-VK`, or `ReShade`), and toggling OFF SHALL reset the tool's method to `None` and clear its flag.

#### Scenario: Toggling Upscaler ON from None selects OptiScaler
- **WHEN** Upscaler is set to `None` (`UPSCALER_TYPE=2`) and the user toggles Upscaler ON in the Profile Hub
- **THEN** the system sets `UPSCALER_TYPE=0` (`OptiScaler`) and `GOVERLAY_OPTISCALER=1`
- **THEN** the Hub row displays `OptiScaler` and the Optiscaler tab reflects `OptiScaler` selected

#### Scenario: Toggling Frame Generation ON from None selects LSFG-VK
- **WHEN** Frame Generation is set to `none` and the user toggles Frame Generation ON in the Profile Hub
- **THEN** the system sets `INTERPOLATION_METHOD=lsfg-vk` and `GOVERLAY_LOSSLESS=1`
- **THEN** the Hub row displays `LSFG-VK` and the Frame Interpolation tab reflects `LSFG-VK` selected

#### Scenario: Toggling Reshade method ON from None selects ReShade
- **WHEN** Reshade method has all three flags disabled (`GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, `GOVERLAY_VKPOST=0`) and the user toggles it ON in the Profile Hub
- **THEN** the system sets `GOVERLAY_RESHADE=1` and the Hub row displays `ReShade`

#### Scenario: Toggling a method-based tool OFF resets method to None
- **WHEN** the user toggles Upscaler, Frame Generation, or Reshade method OFF in the Profile Hub
- **THEN** the system clears the corresponding `GOVERLAY_*` flag(s) to `0` and sets the method to `None` (`UPSCALER_TYPE=2` or `INTERPOLATION_METHOD=none`)

#### Scenario: Tool with None method never displays as ON in Hub
- **WHEN** `bgmod.conf` contains `GOVERLAY_OPTISCALER=1` with `UPSCALER_TYPE=2` (or `GOVERLAY_LOSSLESS=1` with `INTERPOLATION_METHOD=none`)
- **THEN** the Profile Hub reports the tool as OFF / `Disabled` and does not show an `Active` ghost badge
