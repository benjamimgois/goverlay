# games-tab-navigation Specification

## Purpose
Manages the responsive navigation and lifecycle of the Games tab, ensuring instantaneous transitions between game configuration mode and the games library grid without redundant full-library reloads.

## Requirements

### Requirement: Games Library Hero Banner and Dynamic Filter Pills
The system SHALL display a compact hero banner at the top of the Games Library grid using Goverlay's bundled hero artwork (`data/steam_grid/hero.png`) with a theme-aware gradient overlay and a dynamic title/subtitle showing total discovered games and customized profiles counts. Directly below the hero banner, the system SHALL render a horizontal filter bar with dynamic pills: `All` (always visible, default active), launcher pills shown only when at least one discovered game matches that source (`Steam` grouping both Steam store games and Steam shortcuts, `Heroic`, `Faugus`, and `Local`), and `Customized` shown only when at least one game has an active custom profile.

#### Scenario: Hero banner displays bundled Goverlay artwork and library counts
- **WHEN** the user opens the Games Library tab
- **THEN** the system displays a compact hero banner rendered from `data/steam_grid/hero.png` with a readability gradient matching the active light or dark theme
- **THEN** the hero displays the total number of discovered games and the count of customized game profiles

#### Scenario: Dynamic filter pills hide empty launcher sources
- **WHEN** the discovered library contains Steam games and Local games but no Heroic or Faugus games
- **THEN** the filter bar displays `All`, `Steam`, and `Local` pills and hides the `Heroic` and `Faugus` pills

#### Scenario: Filtering cards happens in-place without rebuilding
- **WHEN** the user clicks a launcher filter pill (e.g., `Steam`) or the `Customized` pill
- **THEN** the system shows only matching cached game cards and reflows the grid immediately without destroying cards, rescanning disk, or re-downloading covers

#### Scenario: Active filter falls back to All when its category becomes empty
- **WHEN** the user is filtering by `Customized` and reverts the last customized game back to inheriting Global (or refreshes the library so the active launcher filter has zero games)
- **THEN** the system automatically hides the now-empty pill and switches the active filter back to `All`

#### Scenario: Library opens as the default initial tab on startup
- **WHEN** Goverlay finishes starting up and displays the main window
- **THEN** the `Library` tab is selected by default as the initial active view
- **THEN** game discovery runs asynchronously without spawning duplicate worker threads

### Requirement: Contextual Sidebar Item 0 (Library and Game Hub)
The system SHALL dynamically adapt the caption and click target of the first sidebar navigation item (index 0) based on the active context. When a game is selected and the user is viewing any tool configuration tab (`MangoHud`, `Post processing`, `Upscalers`, or `Tweaks`), item 0 SHALL display `Game Hub` and clicking it SHALL return to that game's Profile Hub without exiting game mode. When the user is on the Games Library, in Global mode, or already viewing the Game Profile Hub, item 0 SHALL display `Library` and clicking it SHALL return to the Games Library grid (exiting game mode if active).

#### Scenario: Item 0 changes to Game Hub in per-game tool tabs
- **WHEN** the user selects a game and navigates to a tool configuration tab (e.g., `Upscalers`)
- **THEN** sidebar item 0 displays `Game Hub` with a tooltip indicating it returns to the active game's Profile Hub

#### Scenario: Clicking Game Hub preserves active game context
- **WHEN** the user is configuring `Upscalers` for a selected game and clicks `Game Hub` in the sidebar
- **THEN** the system keeps the selected game active and opens that game's Profile Hub immediately
- **THEN** sidebar item 0 reverts its caption to `Library`

#### Scenario: Clicking Library from the Game Profile Hub returns to the Library
- **WHEN** the user is viewing the Game Profile Hub for a selected game (where sidebar item 0 displays `Library`) and clicks `Library`
- **THEN** the system exits game mode cleanly, hides the Hub, and displays the cached Games Library grid immediately without rebuilding game cards

### Requirement: Instantaneous Return to Games Tab
The system SHALL transition immediately to the Games tab, Game Profile Hub, or Games library grid without destroying, rescanning, or reconstructing game cards when navigating from per-game configuration mode or clicking the back-to-library control inside the Game Profile Hub.

#### Scenario: User clicks Games menu from per-game configuration
- **WHEN** the user is viewing a per-game configuration tab and clicks sidebar item 0 (displayed as `Game Hub`)
- **THEN** the system switches to that game's Profile Hub immediately while keeping the game selected and preserving existing card panels in memory.

#### Scenario: User clicks Games from the Game Profile Hub
- **WHEN** the user is viewing the Game Profile Hub and clicks sidebar item 0 (displayed as `Library`)
- **THEN** the system exits game mode and displays the existing library grid immediately using cached card panels in memory without freezing the user interface.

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
