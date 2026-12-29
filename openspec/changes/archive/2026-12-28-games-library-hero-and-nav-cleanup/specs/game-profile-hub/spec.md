# Spec Delta

## MODIFIED Requirements

### Requirement: Global Profile Hub via Top-Left Goverlay Logo
The system SHALL switch to the Global context and display the Profile Hub configured for the Global profile when the user clicks the top-left Goverlay logo in either expanded or collapsed sidebar mode. The Global Hub SHALL use Goverlay's bundled hero and cover artwork (`data/steam_grid/hero.png` and `data/steam_grid/cover.png`).

#### Scenario: User clicks the top-left Goverlay logo
- **WHEN** the user clicks the Goverlay logo at the top-left of the sidebar (expanded or collapsed)
- **THEN** the system clears any active game selection, switches to Global context, and opens the Profile Hub displaying the Global profile configuration and Goverlay hero/cover artwork.

#### Scenario: User clicks the bottom active-context thumbnail
- **WHEN** the user is on a tool configuration tab and clicks the bottom active-context thumbnail in the sidebar
- **THEN** the system navigates back to the Profile Hub for the currently active context (selected game or Global).

#### Scenario: User clicks Game Hub in the sidebar from a per-game tool tab
- **WHEN** the user is on a tool configuration tab while configuring a selected game and clicks sidebar item 0 (`Game Hub`)
- **THEN** the system navigates back to that game's Profile Hub without leaving game mode.

### Requirement: Granular Tool Summary Rows with Quick Toggles and Direct Navigation
The system SHALL serve as the primary ON/OFF control surface for profile tools, displaying section-grouped Hub rows: **Monitoring** (MangoHud), **Upscaling, Frame Gen & Limiter** (Upscaler, monochrome-icon Frame Generation, vkNemu Frame Limiter), **Post-Processing** (mutually exclusive ReShade/vkBasalt/vkPost plus independent vkSumi), and **System & Environment** (Environment Variables & Proton). Disabled modules SHALL be hidden, and passive sidebar status dots SHALL include `GOVERLAY_VKNEMU` (Upscalers) and `GOVERLAY_VKSUMI` (Post processing).

#### Scenario: User toggles a tool from the Hub
- **WHEN** the user clicks the quick toggle switch on a tool row (e.g., Frame Generation, Post-Processing, or vkSumi)
- **THEN** the system updates the corresponding flag in `bgmod.conf`, refreshes the row summary, synchronizes the passive sidebar status dot (including `GOVERLAY_VKNEMU` for Upscalers and `GOVERLAY_VKSUMI` for Post processing) and in-place card badge, and does NOT navigate away from the Hub.

#### Scenario: User clicks a tool row to customize it
- **WHEN** the user clicks the body of a tool row outside its quick toggle switch
- **THEN** the system navigates directly to that tool's configuration tab or sub-tab in the active context (selected game or Global).

#### Scenario: Disabled module is hidden
- **WHEN** a module is disabled in Goverlay's module configuration
- **THEN** the corresponding row(s) are omitted from the Profile Hub.

#### Scenario: User toggles vkSumi independently from Post-Processing
- **WHEN** the user toggles the **vkSumi** row in the Profile Hub
- **THEN** the system updates only `GOVERLAY_VKSUMI` without altering the active ReShade, vkBasalt, or vkPost selection, and clicking the **vkSumi** row body navigates to `vksumiTabSheet`.

#### Scenario: User opens vkNemu from the Hub
- **WHEN** the user clicks the **vkNemu (Frame Limiter)** row body under **Upscaling, Frame Gen & Limiter**
- **THEN** the system opens the **Upscalers** section with the **Frame Limiter** sub-tab active.
