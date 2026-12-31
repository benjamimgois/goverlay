# Spec Delta

## ADDED Requirements

### Requirement: Compact Build Bar and Removal of OptiScaler Software Status Card
The OptiScaler tab SHALL hide the bottom `Software Status` card (`FOsStatusCard`, `Visible := False`) so passive version/status reporting remains centralized on the **Home** tab, and SHALL provide a compact `Build` bar card directly below `Method` when the `OptiScaler` method is active containing the build/channel combobox (`Stable` / `Nightly` / `Custom Build`), compact `Update` button, `In-game menu configuration only` toggle, inline update progress when updating, and the companion-library note when `Custom Build` is selected.

#### Scenario: Viewing OptiScaler method with compact Build bar
- **WHEN** the user selects the `OptiScaler` method on the OptiScaler tab
- **THEN** `FOsStatusCard` is hidden
- **AND** the compact `Build` bar card is displayed directly below the `Method` card with the build selector, compact `Update` button, and `In-game menu configuration only` toggle
- **AND** the `Options` card expands to reclaim the vertical space freed from `FOsStatusCard`.

#### Scenario: Selecting Custom Build in the Build bar
- **WHEN** the user selects `Custom Build` in the compact `Build` bar combobox
- **THEN** the companion-library inheritance note is shown inline inside the `Build` bar card.

#### Scenario: Switching away from OptiScaler method
- **WHEN** the user selects `DLSS Enabler`, `HelixSR`, `DLSS-NR`, or toggles the Method header switch OFF
- **THEN** the compact `Build` bar is hidden and `FOsStatusCard` remains hidden.
