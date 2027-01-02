# game-profile-hub Specification

## Purpose

Provides a unified visual Profile Hub for both individual games and the Global profile, giving users an at-a-glance summary of active tools, hero artwork, quick granular toggles with automatic profile promotion, direct navigation to tool configuration tabs, and a details/actions sidebar.

## Requirements

### Requirement: Game Profile Hub on Card Selection
The system SHALL display the Game Profile Hub inside the Games tab when a user clicks a game card, replacing the library grid in-place without destroying the cached game card panels. The Hub SHALL include a back-to-library control, a hero banner, the game cover, the game title, the profile status badge (custom vs. inheriting Global), grouped granular tool summary rows, and a right-hand details and actions panel.

#### Scenario: User clicks a game card
- **WHEN** the user clicks any game card on the Games library grid
- **THEN** the system activates that game's context, hides the library grid without destroying its cards, and displays the Game Profile Hub for the selected game.

#### Scenario: User returns to the library from the Hub
- **WHEN** the user clicks the back-to-library button in the Game Profile Hub
- **THEN** the system hides the Hub and immediately shows the existing library grid in memory without rescanning or reconstructing game cards.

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

### Requirement: Hero Banner Artwork Resolution and Fallback
The system SHALL resolve hero banner artwork by context: bundled Goverlay artwork in Global mode, Steam `library_hero.jpg` (local cache, then CDN download) for Steam games, and for non-Steam games a local-first cascade (Goverlay hero cache, launcher artwork, and game folder) followed by an async remote fallback cached to disk. When no hero is available, the system SHALL render a zoomed, blurred cover backdrop with a dark gradient overlay.

#### Scenario: Steam game with local hero artwork
- **WHEN** the user opens the Game Profile Hub for a Steam game that has a local `library_hero.jpg` in Steam's cache
- **THEN** the system immediately displays that image in the hero banner with a readability gradient overlay.

#### Scenario: Non-Steam game or missing hero artwork
- **WHEN** the user opens the Game Profile Hub for a non-Steam game or a Steam game whose hero image cannot be found locally or fetched
- **THEN** the system renders a zoomed, blurred backdrop generated from the game's cover artwork with a dark gradient overlay.

#### Scenario: Heroic game with cached launcher hero artwork
- **WHEN** the user opens the Game Profile Hub for a Heroic game whose `art_background` or `art_cover` URL has a matching SHA-256 entry in Heroic's `images-cache/`
- **THEN** the system immediately displays that cached widescreen image in the hero banner with a readability gradient overlay without making any network request.

#### Scenario: Non-Steam game with local Faugus, Lutris, shortcut, or folder hero
- **WHEN** the user opens the Game Profile Hub for a non-Steam game with a matching banner or hero file in Faugus `banners/`, Lutris `banners/`, Steam `userdata/<uid>/config/grid/<id>_hero.*`, or the game install folder (`hero.*`, `banner.*`, `background.*`)
- **THEN** the system immediately displays that local image in the hero banner with a readability gradient overlay.

#### Scenario: Non-Steam game without local hero uses async remote fallback
- **WHEN** the user opens the Game Profile Hub for a non-Steam game with no cached or local hero artwork
- **THEN** the system immediately displays the zoomed, blurred cover backdrop while asynchronously attempting the Heroic artwork URL (if known) and then a validated Steam Store `library_hero.jpg` lookup, caching any valid result (`> 2048` bytes) under Goverlay's hero cache directory and updating the banner when ready.

#### Scenario: Offline or failed remote download falls back cleanly
- **WHEN** remote hero fetching fails, returns a file of `2048` bytes or less, or runs under `GOVERLAY_TEST=1`
- **THEN** the system discards any temporary file without retaining corrupt cache entries and keeps displaying the zoomed, blurred cover backdrop.

#### Scenario: User switches games during async hero download
- **WHEN** an asynchronous hero download completes after the user has already opened a different game or returned to the library
- **THEN** the system ignores the stale download result and does not overwrite the currently displayed hero banner.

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

### Requirement: Automatic Profile Promotion on Quick Toggle
The system SHALL automatically promote a game from inheriting the Global profile to using its own custom profile when the user toggles any quick switch inside that game's Profile Hub.

#### Scenario: Quick toggle clicked on a game inheriting Global
- **WHEN** the user clicks a quick toggle switch in the Game Profile Hub for a game that does not yet have an enabled custom profile
- **THEN** the system creates/clones the game's custom profile directory and `bgmod.conf`, applies the toggled state to the new profile, updates the Hub status badge to indicate a custom profile, and recomputes the active launch command.

### Requirement: Right-Hand Details, Files, and Profile Actions Sidebar
The system SHALL display a context-aware details and actions sidebar inside the Hub. In Game mode it SHALL show source/AppID, install path (`Open Folder`), Proton/Wine prefix (`Open Prefix`), installed mods status (`Uninstall Mods`), launch command (`Copy`), and profile actions (`Clone Global` / `Revert to Global`). In Global mode it SHALL show scope, global launch command (`Copy`), config directory (`Open Config Folder`), and customized games count.

#### Scenario: User copies the launch command from the Hub
- **WHEN** the user clicks the copy action for the launch command in the Hub sidebar
- **THEN** the system copies the currently computed launch command to the clipboard and provides feedback.

#### Scenario: User reverts a custom game profile to Global
- **WHEN** the user clicks the action to revert a custom game profile back to inheriting Global
- **THEN** the system updates the game's profile state to inherit Global, refreshes the Hub status badge and tool rows to reflect Global values, and updates the active launch command.

### Requirement: Hub Entrance Animation
The system SHALL trigger Goverlay's standard tab/card entrance animation when transitioning into the Profile Hub view.

#### Scenario: Entering the Game or Global Profile Hub
- **WHEN** the user opens the Profile Hub from a game card, the top-left Goverlay logo, or the bottom context thumbnail
- **THEN** the Hub animates its entrance using the application's standard tab entrance animator.

### Requirement: Consistent Method-Backed Hub Toggles
For method-based tools (**Upscaler**, **Frame Generation**, **Reshade method**), the Profile Hub SHALL report a tool as ON only when a non-`None` method is active. Toggling ON from `None` SHALL select the first available method (`OptiScaler`, `LSFG-VK`, or `ReShade`), and toggling OFF SHALL reset the tool's method to `None` and clear its flag.

#### Scenario: Toggling Upscaler ON from None selects OptiScaler
- **WHEN** Upscaler is set to `None` (`UPSCALER_TYPE=2`) and the user toggles Upscaler ON in the Profile Hub
- **THEN** the system sets `UPSCALER_TYPE=0` (`OptiScaler`) and `GOVERLAY_OPTISCALER=1`
- **THEN** the Hub row displays `OptiScaler` and the Optiscaler tab reflects `OptiScaler` selected

#### Scenario: Toggling Frame Generation ON from None selects LSFG-VK
- **WHEN** Frame Generation is set to `none` and the user toggles Frame Generation ON in the Profile Hub
- **THEN** the system sets `INTERPOLATION_METHOD=lsfg-vk` and `GOVERLAY_LOSSLESS=1`
- **THEN** the Hub row displays `LSFG-VK` and the Frame Interpolation tab reflects `LSFG-VK` selected

#### Scenario: Toggling Reshade method ON from None selects ReShade
- **WHEN** Reshade method has all three flags disabled (`GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, `GOVERLAY_VKPOST=0`) and the user toggles it ON in the Profile Hub
- **THEN** the system sets `GOVERLAY_RESHADE=1` and the Hub row displays `ReShade`

#### Scenario: Toggling a method-based tool OFF resets method to None
- **WHEN** the user toggles Upscaler, Frame Generation, or Reshade method OFF in the Profile Hub
- **THEN** the system clears the corresponding `GOVERLAY_*` flag(s) to `0` and sets the method to `None` (`UPSCALER_TYPE=2` or `INTERPOLATION_METHOD=none`)

#### Scenario: Tool with None method never displays as ON in Hub
- **WHEN** `bgmod.conf` contains `GOVERLAY_OPTISCALER=1` with `UPSCALER_TYPE=2` (or `GOVERLAY_LOSSLESS=1` with `INTERPOLATION_METHOD=none`)
- **THEN** the Profile Hub reports the tool as OFF / `Disabled` and does not show an `Active` ghost badge

### Requirement: Hub Accent Styling Persists Across Navigation

The Profile Hub SHALL render the **Apply** button with Goverlay's cyan accent styling on every visit, and SHALL reapply the Hub's custom widget styles whenever the Hub becomes visible after another tab has been shown.

#### Scenario: User returns to the Game Hub after visiting a sidebar tool tab
- **WHEN** the user opens a Game Profile Hub, navigates to any sidebar tool tab, and returns to the Game Profile Hub from the sidebar or the active-context thumbnail
- **THEN** the **Apply** button is displayed with the cyan accent styling and the Hub's card, badge, and sidebar styles match the initial Hub appearance.

#### Scenario: User returns to the Global Hub after visiting a sidebar tool tab
- **WHEN** the user opens the Global Profile Hub, navigates to any sidebar tool tab, and returns to the Global Profile Hub from the sidebar or the active-context thumbnail
- **THEN** the **Apply** button is displayed with the cyan accent styling and the Hub's card, badge, and sidebar styles match the initial Hub appearance.

#### Scenario: Hub styling persists across repeated Hub entries
- **WHEN** the user switches between the Game Hub, Global Hub, and tool tabs multiple times in the same session
- **THEN** the **Apply** button retains the cyan accent styling on every Hub display without requiring an application restart or theme toggle.
