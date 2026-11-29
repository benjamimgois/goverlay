# Spec Delta

## MODIFIED Requirements

### Requirement: Dedicated Launch Arguments Card
The Tweaks section SHALL render launch-lifecycle cards within the `Launch options` sub-tab (`launchArgsTabSheet`) rather than on the EnvVars canvas, ordered in execution sequence with 4px horizontal margins and responsive layout: Pre-Launch Commands, Wrapper Commands (including `gamemoderun` and `game-performance` moved from EnvVars), Launch Arguments (Predefined and Custom), and Post-Launch Commands.

#### Scenario: Navigating to the EnvVars tab
- **WHEN** user scrolls through the EnvVars tab
- **THEN** only environment variable categories are displayed without `#gamemode` or `game-performance`, and wrappers, hooks, and arguments are accessed via the `Launch options` sub-tab.

#### Scenario: Navigating to the Arguments sub-tab
- **WHEN** user navigates to the `Launch options` sub-tab within Tweaks
- **THEN** cards for Pre-Launch Commands, Wrapper Commands, Launch Arguments (Predefined and Custom), and Post-Launch Commands are displayed in lifecycle execution order.

### Requirement: Automatic Input Routing for + Add Action
Each launch-lifecycle card on the `Launch options` sub-tab SHALL provide an inline `+` header button targeting that card directly, while the floating `+ Add` button SHALL route contextually to `KEY=VALUE` environment variables on `EnvVars` or `-`/`--`/`+` launch arguments on `Launch options`.

#### Scenario: Adding a wrapper command from its card header
- **WHEN** user clicks the inline `+` button on the Wrapper Commands card and enters `strangle 60`
- **THEN** `strangle 60` is added to Wrapper Commands with toggle ON.

#### Scenario: Adding a pre-launch or post-launch command from its card header
- **WHEN** user clicks the inline `+` button on Pre-Launch Commands or Post-Launch Commands and enters a non-empty command string
- **THEN** the command is added to that section with toggle ON.

#### Scenario: Adding a launch option argument
- **WHEN** user clicks `+ Add` (or the inline `+` on Launch Arguments) while on the `Launch options` sub-tab and enters `+fps_max 0`
- **THEN** `+fps_max 0` is added as a new row in the Custom Arguments card with toggle ON.

#### Scenario: Adding an environment variable
- **WHEN** user clicks `+ Add` while on the `EnvVars` sub-tab and enters `ENABLE_FEATURE=1`
- **THEN** `ENABLE_FEATURE=1` is added as a new row in the Custom Variables card with toggle ON.

### Requirement: Tweaks Sub-Tab Navigation for EnvVars and Arguments
Selecting Tweaks from the sidebar navigation rail SHALL display a secondary tab navigation bar with two sub-tabs: `EnvVars` and `Launch options`. The `EnvVars` sub-tab SHALL display the environment variable category cards, while the `Launch options` sub-tab SHALL display the launch-lifecycle cards.

#### Scenario: Navigating to Tweaks from sidebar
- **WHEN** user clicks on the "Tweaks" item in the sidebar navigation rail
- **THEN** the secondary tab control becomes visible with two sub-tabs labeled `EnvVars` and `Launch options`.

#### Scenario: Switching between EnvVars and Arguments sub-tabs
- **WHEN** user clicks on the `Launch options` sub-tab
- **THEN** the view switches to display the launch-lifecycle cards, and switching back to `EnvVars` displays the environment variables cards.

## ADDED Requirements

### Requirement: Reordering controls for ordered launch-lifecycle cards
The **Pre-Launch Commands**, **Wrapper Commands**, and **Post-Launch Commands** cards SHALL provide up (`↑`) and down (`↓`) reorder controls on each row so users can control exact execution order and persist that order to `bgmod.conf`.

#### Scenario: Reordering wrapper commands
- **WHEN** user clicks the up (`↑`) control on the second wrapper entry in Wrapper Commands
- **THEN** the entry swaps position with the first entry, the canvas updates immediately, and the new order is persisted to `[Wrappers]` in `bgmod.conf`.

### Requirement: Global catalog inheritance and deletion guard for wrappers and hooks
Custom entries created in Global mode in **Pre-Launch Commands**, **Wrapper Commands**, and **Post-Launch Commands** SHALL be persisted in `[CustomPreLaunch]`, `[CustomWrappers]`, and `[CustomPostLaunch]` regardless of toggle state, inherited into per-game profiles with toggle OFF by default and a `[Global]` badge chip, and protected from deletion (`×` suppressed) inside per-game profiles, while game-local entries display a `[Game]` badge chip and allow deletion.

#### Scenario: Viewing inherited global wrappers in a game profile
- **WHEN** user opens the `Launch options` sub-tab for a specific game profile after defining a custom wrapper in Global mode
- **THEN** the global custom wrapper appears in Wrapper Commands with toggle OFF, a `[Global]` badge chip, and no delete (`×`) button.

#### Scenario: Deleting a game-local hook command
- **WHEN** user clicks the delete (`×`) button on a `[Game]` entry in Pre-Launch Commands or Post-Launch Commands
- **THEN** the local entry is removed from that game profile's configuration and UI card without affecting Global mode.

### Requirement: Contextual Help Icons on Launch Options Card Headers
Each launch-lifecycle card header on the `Launch options` sub-tab (`Pre-Launch Commands`, `Wrapper Commands`, `Predefined Arguments`, `Custom Arguments`, and `Post-Launch Commands`) SHALL render a `?` help icon next to its title that displays a concise description of when and how that section's commands or arguments execute as a hover hint (tooltip).

#### Scenario: Inspecting execution help on a Launch options card
- **WHEN** user hovers over the `?` icon next to a Launch options card title
- **THEN** a hover hint explaining when and how those entries are executed is displayed.
