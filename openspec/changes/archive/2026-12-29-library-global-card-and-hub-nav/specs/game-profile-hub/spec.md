# Spec Delta

## MODIFIED Requirements

### Requirement: Global Profile Hub via Top-Left Goverlay Logo
The system SHALL switch to the Global context and display the Profile Hub configured for the Global profile when the user clicks the pinned `Global` card in the Games Library or the top-left Goverlay logo in either expanded or collapsed sidebar mode. The Global Hub SHALL use Goverlay's bundled hero and cover artwork (`data/steam_grid/hero.png` and `data/steam_grid/cover.png`).

#### Scenario: User clicks the pinned Global card in the Library
- **WHEN** the user clicks the `Global` card in slot #1 of the Games Library
- **THEN** the system clears any active game selection, switches to Global context, and opens the Global Profile Hub displaying the Global profile configuration and Goverlay hero/cover artwork.

#### Scenario: User clicks the top-left Goverlay logo
- **WHEN** the user clicks the Goverlay logo at the top-left of the sidebar (expanded or collapsed)
- **THEN** the system clears any active game selection, switches to Global context, and opens the Profile Hub displaying the Global profile configuration and Goverlay hero/cover artwork.

#### Scenario: User clicks the bottom active-context thumbnail
- **WHEN** the user is on a tool configuration tab and clicks the bottom active-context thumbnail in the sidebar
- **THEN** the system navigates back to the Profile Hub for the currently active context (selected game or Global).

#### Scenario: User clicks Game Hub in the sidebar from a per-game tool tab
- **WHEN** the user is on a tool configuration tab while configuring a selected game and clicks sidebar item 0 (`Game Hub`)
- **THEN** the system navigates back to that game's Profile Hub without leaving game mode.

#### Scenario: User clicks Global Hub in the sidebar from a Global tool tab
- **WHEN** the user is on a tool configuration tab in Global mode and clicks sidebar item 0 (`Global Hub`)
- **THEN** the system navigates back to the Global Profile Hub.
