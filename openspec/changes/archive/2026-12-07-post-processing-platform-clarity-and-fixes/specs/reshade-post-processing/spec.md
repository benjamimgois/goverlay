# Spec Delta

## ADDED Requirements

### Requirement: Method Platform Compatibility Indicators and Contextual Notice
The system SHALL display centered platform compatibility subtitles (`Disabled` under None, `Windows / Proton` under ReShade, `Native & Proton` under vkBasalt) and descriptive hover tooltips on the Post Processing Method card options, and SHALL display a non-blocking contextual notice strip below the Method card whenever ReShade is selected, adapting the message when a native Linux game profile is active.

#### Scenario: Viewing ReShade under Global profile or Windows/Proton game
- **WHEN** ReShade is the selected Post Processing method and the active profile is Global or a Windows/Proton game
- **THEN** the system displays a subtle informational notice below the Method card stating that ReShade only works with Windows/Proton games and will not appear in PasCube preview (suggesting vkBasalt for native Linux).

#### Scenario: Viewing ReShade under a Native Linux game profile
- **WHEN** ReShade is the selected Post Processing method and the active game's directory contains native Linux executables/scripts without a Windows `.exe` executable
- **THEN** the system displays a non-blocking warning notice below the Method card indicating that a native Linux game was detected and recommending switching to vkBasalt, while still allowing the user to keep ReShade selected if forcing Proton.

#### Scenario: Dual-platform game folder containing a Windows executable
- **WHEN** the active game's directory contains both Linux binaries/scripts and a Windows `.exe` executable
- **THEN** the system does NOT trigger the native-Linux warning notice and displays the standard Windows/Proton informational notice instead.

#### Scenario: Switching to vkBasalt or None
- **WHEN** the user selects `vkBasalt` or `None` in the Method card
- **THEN** the system hides the ReShade contextual platform notice strip and reflows the tab layout.

### Requirement: PasCube Preview vkBasalt Activation Gating
The system SHALL export `ENABLE_VKBASALT=1` for PasCube/vkcube preview launches only when the Post Processing sidebar toggle is enabled AND `vkBasalt` is the active Post Processing method; otherwise, the system SHALL explicitly disable vkBasalt in the preview launch environment (`ENABLE_VKBASALT=0 DISABLE_VKBASALT=1`).

#### Scenario: Launching PasCube preview with ReShade or None selected
- **WHEN** the user launches or reloads PasCube/vkcube preview while Post Processing is set to `None` or `ReShade` (or while Post Processing is toggled off)
- **THEN** the preview launch environment includes `ENABLE_VKBASALT=0` and `DISABLE_VKBASALT=1` and omits `ENABLE_VKBASALT=1`.

#### Scenario: Launching PasCube preview with vkBasalt selected and enabled
- **WHEN** the user launches or reloads PasCube/vkcube preview while Post Processing is toggled on AND `vkBasalt` is the selected method
- **THEN** the preview launch environment includes `VKBASALT_CONFIG_FILE` (when applicable) and `ENABLE_VKBASALT=1`.

### Requirement: User-Space vkBasalt Software Status Detection
The system SHALL detect vkBasalt installation in the Post Processing Software Status card using both package-manager version queries and user-space/system layer detection, displaying a green status indicator and `"Installed"` fallback when vkBasalt is installed without a distro package version.

#### Scenario: vkBasalt installed in user space without distro package version
- **WHEN** vkBasalt is installed in user space (such as AppImage auto-install) and package-manager version lookup returns empty
- **THEN** the Software Status card displays a green status dot for vkBasalt and `"Installed"` as the status label instead of a gray dot and `"—"`.

#### Scenario: vkBasalt not installed
- **WHEN** neither system/distro vkBasalt nor user-space vkBasalt is installed
- **THEN** the Software Status card displays a gray status dot and `"—"` for vkBasalt.

### Requirement: First-Run Post-Processing Module Platform Descriptions
The Component Setup (first-run / Manage Modules) dialog SHALL clearly state platform compatibility in the vkBasalt and ReShade module descriptions.

#### Scenario: Viewing Post-Processing modules in Component Setup
- **WHEN** the user opens the Component Setup or Manage Integrations & Modules dialog
- **THEN** the vkBasalt card description states support for Native Linux and Proton (Vulkan) games, and the ReShade card description states support for Windows / Proton games only.
