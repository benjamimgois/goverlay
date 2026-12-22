# nonsteam-game-discovery Specification

## Purpose

Provides automatic discovery of installed games from JSON-based launchers (Heroic Games Launcher and Faugus Launcher), executable-aware scanning of manually added non-Steam folders, native Linux vs Wine/Windows platform classification, and accurate launcher/platform card badges.

## Requirements

### Requirement: Single-Game and Library Folder Detection
The system SHALL detect whether a manually added non-Steam folder is an individual game directory or a library root containing multiple games, without creating game tiles for non-game subfolders such as saves, movies, or patches.

#### Scenario: User adds an individual game folder
- **WHEN** a manually added folder contains a game executable at its root (such as `NOLF.exe` or a native Linux binary) alongside subfolders like `Save`, `Movies`, and `widescreen_patch`
- **THEN** system registers that folder itself as a single game card and does NOT create separate cards for its internal subfolders.

#### Scenario: User adds a library root folder containing multiple games
- **WHEN** a manually added folder contains multiple subdirectories, some containing game executables and others containing only non-executable assets (such as `Save` or `Patches`)
- **THEN** system creates game cards only for subdirectories containing a valid game executable (or `.AppImage` files at root) and skips non-executable subfolders.
### Requirement: Heroic Games Launcher Auto-Discovery
The system SHALL automatically discover installed games from Heroic Games Launcher JSON registries (Legendary/Epic, GOG, Nile/Amazon, and Sideloaded apps) across both native and Flatpak installations, including games installed on secondary drives.

#### Scenario: Heroic has installed Epic and Sideloaded games on a secondary drive
- **WHEN** `~/.config/heroic/legendaryConfig/legendary/installed.json` or `~/.config/heroic/sideload_apps/library.json` (or their Flatpak equivalents) contains installed non-DLC games whose install paths exist on disk
- **THEN** system discovers each installed game with its title, install path, Heroic source attribution, and platform classification (Linux vs Windows).

#### Scenario: Heroic DLC or missing install directory
- **WHEN** an entry in Heroic JSON is marked `is_dlc: true`, `is_installed: false`, or points to a non-existent directory
- **THEN** system skips that entry during discovery.
### Requirement: Faugus Launcher Auto-Discovery
The system SHALL automatically discover games registered in Faugus Launcher `games.json` across native (`~/.local/share/faugus-launcher/`, `~/.config/faugus-launcher/`) and Flatpak installations.

#### Scenario: Faugus Launcher has registered games
- **WHEN** `games.json` contains non-hidden game entries with a valid title and existing executable or game directory path
- **THEN** system discovers each game with its title, resolved game directory, Faugus source attribution, and optional cover image path.

#### Scenario: Faugus entry is hidden or missing path
- **WHEN** a `games.json` entry has `hidden: true` or its resolved path does not exist on disk
- **THEN** system skips that entry during discovery.
### Requirement: Cross-Source Deduplication
The system SHALL deduplicate discovered non-Steam games by normalized installation path so a game discovered from Heroic or Faugus Launcher is not duplicated when its parent folder is also listed in `nonsteam_folders.txt`.

#### Scenario: Heroic game also lives inside a manually added folder
- **WHEN** a game at `/mnt/NVME/Heroic/MyGame` is discovered from Heroic JSON and `/mnt/NVME/Heroic` is also added in `nonsteam_folders.txt`
- **THEN** system displays a single game card preserving the Heroic launcher attribution.
### Requirement: Platform and Launcher Card Badges
The system SHALL display a distinct top-left badge icon and tooltip on each game card reflecting its source launcher or runtime platform (Steam, Heroic, Faugus, Native Linux, or Wine/Windows).

#### Scenario: Native Linux non-Steam game card
- **WHEN** a manually added or launcher-discovered non-Steam game is classified as a native Linux build (ELF binary or Linux platform metadata)
- **THEN** system displays the Linux (`linux-badge.png`) badge icon with a descriptive tooltip instead of the Wine/Heroic badge.

#### Scenario: Heroic or Faugus game card
- **WHEN** a game is discovered from Heroic Games Launcher or Faugus Launcher
- **THEN** system displays the launcher's badge icon (`heroic-icon.png` for Heroic, `faugus-icon.png` for Faugus) with a tooltip naming the launcher.
