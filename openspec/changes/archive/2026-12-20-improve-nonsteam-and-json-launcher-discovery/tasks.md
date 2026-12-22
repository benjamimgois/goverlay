# Tasks

## 1. Executable-Aware Non-Steam Folder Scanning & Classification

- [x] 1.1 Extend `TGameDiscoveryItem` in `games_tab.pas` with `TGameSource = (gsSteam, gsHeroic, gsFaugus, gsLocal)`, `IsNativeLinux: Boolean`, and `CoverPath: string`, and implement pure helpers (`InspectGameFolder`, `IsElfExecutable`) for executable presence and native Linux vs Windows classification.
- [x] 1.2 Update `DiscoverNonSteamGames` in `games_tab.pas` to detect single-game folders vs library roots, filter out subfolders without executables (e.g., `Save`, `Movies`, `EReg`, `widescreen_patch`), and deduplicate by normalized install path; update the Add Folder dialog title to clarify single game or library folder support.
- [x] 1.3 Add unit tests in `tests/logic/logic_test_cases.pas` verifying single-game folder detection, non-game subfolder filtering, and native Linux (ELF/AppImage) vs Windows (`.exe`) classification.

## 2. Heroic & Faugus JSON Auto-Discovery

- [x] 2.1 Implement pure JSON discovery helpers in `games_tab.pas` (`ParseHeroicLegendaryInstalled`, `ParseHeroicGogInstalled`, `ParseHeroicNileInstalled`, `ParseHeroicSideloadLibrary`, `ParseFaugusGamesJson`) and wire `DiscoverHeroicGames` / `DiscoverFaugusGames` into `LoadSteamGames` (native + Flatpak paths) with cross-source path deduplication.
- [x] 2.2 Use `CoverPath` from Faugus Launcher (`games.json`) in local cover resolution when present and valid.
- [x] 2.3 Add unit tests in `tests/logic/logic_test_cases.pas` covering Heroic (Legendary, GOG, Nile, Sideload, DLC/uninstalled filtering), Faugus (`games.json`, hidden/corrupt JSON handling), and Heroic+manual folder deduplication.

## 3. Platform & Launcher Card Badges and Verification

- [x] 3.1 Update card badge rendering in `games_tab.pas` (`LoadSteamGames`) to display source/platform-specific icons (`steam-icon.png`, `heroic-icon.png`, `faugus-icon.png`, `linux-badge.png`, Wine icon) with descriptive tooltips.
- [x] 3.2 Build `goverlay.lpi` with `lazbuild` and run `make test-logic` to verify zero compilation errors and all tests passing.
