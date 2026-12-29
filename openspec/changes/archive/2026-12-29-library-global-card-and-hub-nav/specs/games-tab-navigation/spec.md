# Spec Delta

## ADDED Requirements

### Requirement: Pinned Global Profile Card in Games Library
The system SHALL render a dedicated `Global` profile card as the first card in the Games Library grid whenever the `All` filter is active, including when zero games are discovered. The card SHALL be hidden under specific launcher filters (`Steam`, `Heroic`, `Faugus`, `Local`) and `Customized`, excluded from game and launcher counts, styled with `data/steam_grid/cover.png` (no game-only actions), and open the Global Profile Hub on click with the card-to-sidebar fly animation.

#### Scenario: Global card appears first in the All filter
- **WHEN** the user views the Games Library with the `All` filter active
- **THEN** the `Global` profile card appears in slot #1 ahead of all discovered game cards
- **THEN** the total games count and launcher pill counts exclude the `Global` card

#### Scenario: Global card is hidden under launcher and Customized filters
- **WHEN** the user selects `Steam`, `Heroic`, `Faugus`, `Local`, or `Customized` in the filter bar
- **THEN** the `Global` card is hidden and only matching game cards are shown

#### Scenario: Global card remains visible when no games are discovered
- **WHEN** zero games are found in Steam or custom folders
- **THEN** the `Global` card is still displayed in slot #1 so the user can configure global settings

#### Scenario: Clicking Global card opens Global Profile Hub with fly animation
- **WHEN** the user clicks the `Global` card in the Games Library
- **THEN** the card animates smoothly into the sidebar Global thumbnail slot and the system opens the Global Profile Hub

#### Scenario: Global card omits game-specific menu actions
- **WHEN** the user hovers over or right-clicks the `Global` card
- **THEN** no game-specific `⋮` button, prefix, clone, custom cover, or uninstall-mods actions are shown

## MODIFIED Requirements

### Requirement: Contextual Sidebar Item 0 (Library and Game Hub)
The system SHALL dynamically adapt the caption and click target of the first sidebar navigation item (index 0) based on the active context. When viewing any tool configuration tab (`MangoHud`, `Post processing`, `Upscalers`, or `Tweaks`), item 0 SHALL display `Game Hub` if a game is selected or `Global Hub` if in Global mode, and clicking it SHALL return to that context's Profile Hub. When the user is on the Games Library or already viewing either Profile Hub, item 0 SHALL display `Library` and clicking it SHALL return to the Games Library grid (exiting game mode if active).

#### Scenario: Item 0 changes to Game Hub in per-game tool tabs
- **WHEN** the user selects a game and navigates to a tool configuration tab (e.g., `Upscalers`)
- **THEN** sidebar item 0 displays `Game Hub` with a tooltip indicating it returns to the active game's Profile Hub

#### Scenario: Clicking Game Hub preserves active game context
- **WHEN** the user is configuring `Upscalers` for a selected game and clicks `Game Hub` in the sidebar
- **THEN** the system keeps the selected game active and opens that game's Profile Hub immediately
- **THEN** sidebar item 0 reverts its caption to `Library`

#### Scenario: Item 0 changes to Global Hub in Global tool tabs
- **WHEN** the user is in Global mode and navigates to a tool configuration tab (e.g., `MangoHud`)
- **THEN** sidebar item 0 displays `Global Hub` with a tooltip indicating it returns to the Global Profile Hub

#### Scenario: Clicking Global Hub opens the Global Profile Hub
- **WHEN** the user is configuring a tool in Global mode and clicks `Global Hub` in the sidebar
- **THEN** the system opens the Global Profile Hub immediately
- **THEN** sidebar item 0 reverts its caption to `Library`

#### Scenario: Clicking Library from the Game Profile Hub returns to the Library
- **WHEN** the user is viewing the Game Profile Hub or Global Profile Hub (where sidebar item 0 displays `Library`) and clicks `Library`
- **THEN** the system exits game mode if active, hides the Hub, and displays the cached Games Library grid immediately without rebuilding game cards
