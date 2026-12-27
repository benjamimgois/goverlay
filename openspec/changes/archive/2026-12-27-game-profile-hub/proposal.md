# Proposal

## Why

Clicking a game card in Goverlay (`games_tab.pas:GameCardClick`) currently jumps directly to the MangoHud tab (`mangohudLabelClick(nil)`), giving users no unified overview of what tools, shaders, upscalers, frame generation, or environment variables are active for that game. Meanwhile, essential per-game actions (open folder, open prefix, clone global, uninstall mods) are buried in the card context menu, and the Global profile has no visual overview hub at all.

## What Changes

- Introduce a unified **Profile Hub** (`game_hub.pas` / `TGameHubHelper`) hosted inside `gamesTabSheet` that displays a visual summary for either a **selected game** or the **Global profile**.
- **Game Card Selection**: Clicking a game card replaces the library grid in-place with the **Game Profile Hub**, including a `← Back to library` button that restores the grid immediately without destroying or rebuilding cards.
- **Global Profile Hub**: Clicking the top-left Goverlay logo (in both expanded and collapsed sidebar states) switches to the **Global context** and opens the same Hub using `data/steam_grid/hero.png` and `data/steam_grid/cover.png`.
- **Hero Banner Artwork**: Steam games display `library_hero.jpg` (resolved from local Steam `appcache/librarycache/` first, then Steam CDN with disk cache); non-Steam/Heroic/Faugus/local games and missing-hero fallbacks render a zoomed, blurred, dark-gradient wide backdrop from the game's cover art.
- **Granular (Desmembrado) Tool Summary Rows** grouped into sections to avoid duplicating the 4 aggregate sidebar toggles:
  - *Monitoring & Frame Limiting*: **MangoHud** (`GOVERLAY_MANGOHUD`, engine Classic/Next + active summary) and **vkNemu** (`vknemu_enabled`, FPS/idle limit summary).
  - *Upscaling & Frame Generation*: **Upscaler** (`GOVERLAY_OPTISCALER`, OptiScaler / DLSS Enabler / HelixSR + active mode/DLL summary) and **Frame Generation** (`GOVERLAY_LOSSLESS`, LSFG-VK / MAKO / AFMF + multiplier/flow summary).
  - *Post-Processing*: **ReShade** (`GOVERLAY_RESHADE`, active shader count/names) and **vkBasalt / vkPost / vkSumi** (`GOVERLAY_VKBASALT` / `GOVERLAY_VKPOST`, active method/effects).
  - *System & Environment*: **Environment Variables & Proton** (`GOVERLAY_TWEAKS`, active env var count/preview).
- Hide disabled modules based on `TConfigManager` (`SECTION_MODULES`).
- Each row includes a **quick toggle switch** (persisted directly to `bgmod.conf`, synced with sidebar indicators and in-place card badges) and **clicking the row navigates directly to that tool's configuration tab or sub-tab**.
- **Automatic Profile Promotion**: Flipping any quick toggle on a game currently inheriting the Global profile (`IsGameProfileEnabled = False`) automatically promotes the game to a custom profile and applies the toggle immediately.
- **Right-Hand Details & Actions Panel**: Displays source/AppID, install path with `Open Folder`, Proton/Wine prefix with `Open Prefix`, installed mods/DLLs status with `Uninstall Mods`, active launch command (`bgmod` / global) with `Copy`, and quick profile actions (`Clone Global` / `Revert to Global`). In Global mode, displays scope, global launch command, config directory, and count of customized games.
- **Tab Entrance Animation**: Apply Goverlay's standard entrance animation (`TriggerTabEntranceAnimation` / `FTabAnimator.StartForTab`) when entering the Hub.

## Capabilities

### New Capabilities
- `game-profile-hub`: Unified visual Profile Hub for both individual games and the Global profile, featuring hero banner artwork, granular tool summary rows with quick toggles and direct tab navigation, automatic profile promotion from Global to custom, and a details/actions sidebar.

### Modified Capabilities
- `per-game-launch-options`: Clicking a game card still recomputes `FLaunchCommand` immediately, but now opens the Game Profile Hub instead of jumping straight to MangoHud; MangoHud tab visibility is restored when navigating to MangoHud from the Hub or sidebar.
- `games-tab-navigation`: Extends instantaneous return behavior to cover `← Back to library` inside the Game Profile Hub, and extends in-place card badge synchronization to reflect quick-toggle changes made inside the Hub.

## Impact

- New unit: `game_hub.pas` (`TGameHubHelper`)
- Modified units: `games_tab.pas`, `overlayunit.pas`, `sidebar_nav.pas`, `goverlay_strings.pas`
- Localization: `languages/` i18n resource strings
- No breaking changes to existing `bgmod.conf` format or per-game config directory layout.
