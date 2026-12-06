## MODIFIED Requirements

### Requirement: Automatic profile promotion on explicit edit in GOverlay
Selecting a game card in GOverlay SHALL NOT create `gameconfig/<Game>/` or write profile files via silent load/sync paths; any explicit user modification or save while a game card is selected SHALL automatically promote the game to an active custom profile.

#### Scenario: Clicking an unconfigured game card keeps it in Global mode
- **WHEN** the user clicks a game card that has no custom profile
- **THEN** GOverlay displays the Global settings with the segmented profile pill showing `Global` active, creates no `gameconfig/<Game>/` profile files, and leaves `has_custom_profile=0`

#### Scenario: Explicit user edit promotes game to a custom profile
- **WHEN** the user changes a toggle, option, or saves a configuration tab while an unconfigured game card is active
- **THEN** GOverlay clones the Global configuration into `gameconfig/<Game>/` (excluding any global `TARGET_EXE`/`GAME_DIR` cache), applies the user's change, writes `goverlay-profile.conf` with `ENABLED=1`, updates `games.index`, switches the segmented profile pill to active `Custom`, and updates the card badge

#### Scenario: Pausing a custom profile returns game to Global without deleting settings
- **WHEN** the user selects `Global` on the segmented profile pill (or unchecks "Use game-specific settings" in the card menu) on a game with a custom profile
- **THEN** GOverlay writes `ENABLED=0` to `goverlay-profile.conf`, preserves the saved configuration files in `gameconfig/<Game>/`, updates `games.index`, switches the segmented profile pill to `Global` with the paused-custom indicator, and updates the card badge to reflect that custom settings are inactive

## ADDED Requirements

### Requirement: Harmonized segmented game profile pill
GOverlay SHALL render the active game profile mode using a compact segmented `Global | Custom` pill in the top-right header that matches Goverlay's rounded pill design language and adapts to both Dark and Light themes.

#### Scenario: Pill adapts to Dark and Light themes without clobbering
- **WHEN** GOverlay is in Dark or Light theme or the user switches themes while a game is selected
- **THEN** the segmented profile pill renders with its theme-appropriate emerald `Custom` accent and neutral `Global` surface, and refreshes immediately on theme toggle without being overwritten by generic panel theming

#### Scenario: Pill visibility is scoped to tool configuration tabs
- **WHEN** a game is selected and runtime profile switching is enabled
- **THEN** the segmented profile pill is visible on tool configuration tabs and hidden on the Games tab and the Status/Home tab

#### Scenario: Compact pill avoids tab bar crowding
- **WHEN** MangoHud's six configuration tabs are displayed at minimum window width
- **THEN** the segmented profile pill occupies a compact top-right footprint without overlapping the `PasPlot` tab

### Requirement: Bidirectional profile switching via segmented pill
The segmented `Global | Custom` pill SHALL allow 1-click switching in both directions between Global settings and the selected game's custom profile.

#### Scenario: Switching from Custom to Global pauses the custom profile
- **WHEN** the user clicks `Global` on the pill while `Custom` is active
- **THEN** GOverlay sets `ENABLED=0` in `goverlay-profile.conf`, preserves existing files in `gameconfig/<Game>/`, updates `games.index` and the card badge, reloads Global settings and preview configuration, and displays `Global` active with the paused-custom indicator

#### Scenario: Switching from paused Global back to Custom resumes without overwriting
- **WHEN** the user clicks `Custom` on the pill while a paused custom profile exists (`ENABLED=0` and `bgmod.conf` exists)
- **THEN** GOverlay sets `ENABLED=1` in `goverlay-profile.conf` without cloning or overwriting the existing custom configuration files, updates `games.index` and the card badge, reloads the saved custom configuration and preview, and displays `Custom` active

#### Scenario: Switching from unconfigured Global to Custom clones Global settings
- **WHEN** the user clicks `Custom` on the pill while no custom profile exists (`bgmod.conf` is absent)
- **THEN** GOverlay clones Global configuration into `gameconfig/<Game>/` (excluding `TARGET_EXE`/`GAME_DIR`), writes `goverlay-profile.conf` with `ENABLED=1`, updates `games.index` and the card badge, reloads the active profile UI, and displays `Custom` active
