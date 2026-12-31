# Spec Delta

## ADDED Requirements

### Requirement: Selective Startup Auto-Update Policy
During application startup, the system SHALL automatically download and install missing mandatory libraries for enabled modules and SHALL automatically update ONLY **OptiPatcher** and **OptiScaler Nightly** (edge builds). All other installed enabled modules (`DLSS-NR`, `OptiScaler Stable`, `DLSS Enabler`, `HelixSR`, `ReShade`, `vkSumi`, `vkPost`, `vkNemu`, `MAKO`, `lsfg-vk`, and `AFMF`) SHALL only be checked in the background for newer versions and SHALL NOT trigger automatic startup downloads or boot splash delays.

#### Scenario: Only OptiPatcher or OptiScaler Nightly has an update
- **WHEN** GOverlay launches and `OptiPatcher` or `OptiScaler Nightly` has a newer version available
- **THEN** the system updates it automatically during startup as before.

#### Scenario: DLSS-NR or another non-automatic module has an update
- **WHEN** GOverlay launches and `DLSS-NR`, `OptiScaler Stable`, `MAKO`, `ReShade`, or another non-automatic module has a newer version available (while mandatory libraries already exist)
- **THEN** the system does NOT auto-download it at startup and does NOT show the boot splash
- **AND** queues the update for display in the global blue update notification banner.

### Requirement: Global Blue Update Notification Banner
The system SHALL display a single global update notification banner anchored at the top of the main content area (above the tab strip) whenever one or more non-automatic modules have an undismissed newer version available. The banner SHALL use blue/cyan accent styling (distinct from amber missing-dependency alerts) in both Dark and Light themes, group multiple updates into a single bar (`Update` for one item, `Update All` for multiple items), provide inline download progress when updating, and provide a `Dismiss` action that permanently suppresses the banner for those module+version pairs while keeping manual updates available in the **Home** tab.

#### Scenario: Single update available
- **WHEN** exactly one non-automatic module (e.g., `DLSS-NR`) has a newer undismissed version available
- **THEN** the global blue banner displays the module name and target version alongside `Update` and `Dismiss` buttons.

#### Scenario: Multiple updates available
- **WHEN** two or more non-automatic modules have newer undismissed versions available
- **THEN** the system groups them into a single global blue banner showing the count and module list alongside `Update All` and `Dismiss` buttons.

#### Scenario: User clicks Update or Update All
- **WHEN** the user clicks `Update` or `Update All` on the global banner
- **THEN** the system downloads and installs the pending updates in a background thread
- **AND** replaces the banner actions with an inline progress bar and current status label
- **AND** hides the banner, shows a success toast notification, and refreshes the **Home** tab status upon completion.

#### Scenario: User clicks Dismiss
- **WHEN** the user clicks `Dismiss` on the global banner
- **THEN** the system hides the banner immediately and persists each shown module's dismissed version string in configuration
- **AND** does not show the banner again for those same versions on subsequent launches, while keeping manual updates available anytime in the **Home** tab.

#### Scenario: Newer version released after dismissal
- **WHEN** a previously dismissed module releases a newer version than the persisted dismissed version
- **THEN** the global blue banner appears again offering the new version.
