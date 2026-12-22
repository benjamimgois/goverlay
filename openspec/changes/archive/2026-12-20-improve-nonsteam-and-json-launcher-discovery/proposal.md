# Proposal

## Why

Users adding non-Steam game folders in GOverlay (GitHub issue #483) encounter two UX issues: selecting an individual game folder turns every internal subfolder (`Save`, `Movies`, `EReg`, `widescreen_patch`) into a separate game tile, and every non-Steam game receives the same generic icon regardless of whether it is a Heroic game, a Faugus Launcher game, or a native Linux build. Additionally, games installed through JSON-based launchers (Heroic Games Launcher and Faugus Launcher, including installs on secondary drives) require manual folder addition instead of being discovered automatically like Steam games.

## What Changes

- Improve manual non-Steam folder discovery (`DiscoverNonSteamGames`):
  - Detect whether a folder in `nonsteam_folders.txt` is itself a single game directory (containing a root-level executable) or a library directory containing multiple game folders.
  - Require candidate game subfolders to contain at least one game executable (`.exe`, `.AppImage`, executable ELF binary, or launch script `.sh`) within a shallow scan depth, skipping asset-only or save/patch subfolders.
- Add automatic JSON-based launcher discovery for **Heroic Games Launcher** (Legendary/Epic, GOG, Nile/Amazon, and Sideloaded apps; native and Flatpak) and **Faugus Launcher** (`games.json`; native and Flatpak), honoring installed paths across any mounted drive.
- Extend `TGameDiscoveryItem` with a `Source` (`gsSteam`, `gsHeroic`, `gsFaugus`, `gsLocal`), `IsNativeLinux` flag, and `CoverPath` so game cards display accurate platform/launcher badges (`steam-icon.png`, `heroic-icon.png`, `tux.png`, `game.png`, Wine icon) with descriptive tooltips, and deduplicate discovered games by normalized install path.
- Reuse Faugus Launcher local covers (`cover` field in `games.json`) when resolving local cover art.
- Add unit tests in `tests/logic/logic_test_cases.pas` covering single-game vs library-root folder detection, non-game subfolder filtering, native Linux vs Windows executable detection, Heroic/Faugus JSON parsing, and cross-source deduplication.

## Capabilities

### New Capabilities

- `nonsteam-game-discovery`: Automatic discovery of games from JSON-based launchers (Heroic Games Launcher and Faugus Launcher), intelligent single-game vs library-root folder scanning with executable filtering, native Linux vs Wine/Windows classification, deduplication, and accurate platform badge display.

### Modified Capabilities

_(None)_

## Impact

- Affected units: `games_tab.pas` (`TGameDiscoveryItem`, `DiscoverNonSteamGames`, new `DiscoverHeroicGames` / `DiscoverFaugusGames` and folder/executable classification helpers, `LoadSteamGames` badge rendering, `ResolveNonSteamLocalCover`) and `tests/logic/logic_test_cases.pas`.
- No new runtime dependencies (uses existing `fpjson`/`jsonparser` and POSIX `fpStat` / ELF magic inspection).
- Related issue: https://github.com/benjamimgois/goverlay/issues/483
