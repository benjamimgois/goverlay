# games-tab-navigation Specification

## Purpose
Manages the responsive navigation and lifecycle of the Games tab, ensuring instantaneous transitions between game configuration mode and the games library grid without redundant full-library reloads.

## Requirements

### Requirement: Instantaneous Return to Games Tab
The system SHALL transition immediately to the Games tab or Games library grid without destroying, rescanning, or reconstructing game cards when navigating from per-game configuration mode or clicking the back-to-library control inside the Game Profile Hub.

#### Scenario: User clicks Games menu from per-game configuration
- **WHEN** the user is viewing a per-game configuration tab and clicks the "Games" sidebar item
- **THEN** the system switches to the Games tab immediately using existing card panels in memory without freezing the user interface.

#### Scenario: User clicks Back to library from the Game Profile Hub
- **WHEN** the user is viewing the Game Profile Hub and clicks the back-to-library button
- **THEN** the system hides the Hub view and shows the existing game card grid immediately without rescanning or rebuilding any game cards.

### Requirement: In-Place Card Badge Synchronization
The system SHALL update the tool enablement badge and tooltip for the configured game in-place without rebuilding unaffected cards in the library, including when tools are toggled inside the Game Profile Hub.

#### Scenario: Configured game tools change
- **WHEN** user returns to the Games tab or toggles a tool inside the Game Profile Hub after modifying a game's tool configuration
- **THEN** the system updates only the target game's badge icon and hint to reflect the enabled tools, leaving all other game cards untouched.

#### Scenario: Configured game has all tools removed
- **WHEN** user returns to the Games tab or disables all tools for a game inside the Game Profile Hub
- **THEN** the system removes the badge icon from that game's card in-place and restores the default hint without rebuilding the grid.

### Requirement: Robust shell quoting for opening game and prefix folders
The system SHALL use POSIX-compliant single-quote escaping when invoking external file managers to open game install and wine prefix directories.

#### Scenario: Opening folder for game with apostrophes in directory name
- **WHEN** the user clicks "Open Folder" or "Open Prefix" for a game whose directory path contains an apostrophe or single quote
- **THEN** the path passed to `xdg-open` is escaped with POSIX single-quote escaping (`'\''`) so that the file manager correctly receives and opens the target directory.
