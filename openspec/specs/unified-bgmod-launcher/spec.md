# unified-bgmod-launcher Specification

## Purpose

Provides a single static `bgmod/bgmod` launch command for all games and launchers, decoupling runtime game identity resolution from configuration selection so games default to Global settings while preserving per-game logs, isolated backups, and automatic profile promotion in GOverlay.

## Requirements

### Requirement: Single static short universal launch command
When automatic game profile selection is enabled, GOverlay SHALL present the canonical short launcher path `<host_data_dir>/goverlay/bgmod/bgmod` (e.g., `"~/.local/share/goverlay/bgmod/bgmod" %command%` for Steam, and `~/.local/share/goverlay/bgmod/bgmod` for Heroic, Lutris, Faugus, and other non-Steam launchers) as the launch command for every game, and the command string SHALL remain static regardless of per-game or global feature toggles.

#### Scenario: Steam game displays static short command
- **WHEN** automatic game profile selection is enabled and the user selects any Steam game card (or Global mode)
- **THEN** the launch command is `"<host_data_dir>/goverlay/bgmod/bgmod" %command%` without per-game `gamemoderun` or `/WineDetectionEnabled:False` suffixes

#### Scenario: Non-Steam game displays static short command without %command%
- **WHEN** automatic game profile selection is enabled and the user selects a Heroic, Faugus, or local non-Steam game card
- **THEN** the launch command is `<host_data_dir>/goverlay/bgmod/bgmod` (quoted only if the path contains spaces) without `%command%`

#### Scenario: Wrapper and launch-argument toggles persist in bgmod.conf
- **WHEN** the user enables GameMode (`gamemoderun`) or RE Engine RT (`/WineDetectionEnabled:False`) in GOverlay
- **THEN** the setting is persisted in the active `bgmod.conf` (`[Wrappers]` / `[Args]`) and applied by `bgmod` at launch rather than mutating the launch command string

### Requirement: Central game index generation
GOverlay SHALL maintain an atomically written central registry file (`gameconfig/games.index`) populated from discovered Steam, Heroic, Faugus, and manual non-Steam games as well as active profile state, recording each game's sanitized key, display name, source, launcher/UMU identifier, install path, pre-resolved real path, file-vs-directory indicator, and custom-profile status.

#### Scenario: Index includes all discovered games regardless of custom profile state
- **WHEN** GOverlay scans installed games on the Games tab
- **THEN** `gameconfig/games.index` contains entries for discovered Steam games (`steam:<appid>`), Heroic games (`heroic:<app_name>`), Faugus/UMU games (`umu:<gameid>` when non-generic), and manual non-Steam/AppImage entries, with `has_custom_profile=0` for games without an active custom profile

#### Scenario: Index updates when a custom profile is enabled, paused, or removed
- **WHEN** a game's custom profile is created, enabled, disabled, or uninstalled in GOverlay
- **THEN** GOverlay atomically updates `gameconfig/games.index` to reflect the current profile state

### Requirement: Multi-layer runtime game identity resolution
When `bgmod` is invoked from the unified global locations (`bgmod/bgmod` or `gameconfig/global/bgmod`), `bgmod` SHALL resolve the launched game's identity (`GameKey`) independently of its configuration source using an ordered cascade: Steam environment ID, Heroic environment ID, valid non-generic UMU `GAMEID`, in-memory path matching against `games.index`, and unknown-game fallback.

#### Scenario: Steam game identified by AppID across native and sandboxed containers
- **WHEN** `bgmod` is launched with `SteamAppId`, `STEAM_COMPAT_APP_ID`, or `SteamGameId` matching a `steam:<id>` entry in `games.index`
- **THEN** `bgmod` resolves `GameKey` from that index entry without requiring path matching against the host filesystem

#### Scenario: Heroic game identified by HEROIC_APP_NAME even when UMU GAMEID is generic
- **WHEN** `bgmod` is launched from Heroic with `HEROIC_APP_NAME` set and `GAMEID=umu-0` (or unset)
- **THEN** `bgmod` resolves `GameKey` via `heroic:<HEROIC_APP_NAME>` in `games.index`

#### Scenario: Non-Steam game identified by valid non-generic UMU GAMEID
- **WHEN** `bgmod` is launched from Faugus, Lutris, Bottles, or `umu-run` with a valid non-generic `GAMEID` (not empty, `0`, `umu-0`, `umu-default`, or `umu-none`) matching a `umu:<gameid>` entry in `games.index`
- **THEN** `bgmod` resolves `GameKey` from that index entry

#### Scenario: Generic UMU IDs do not collide across unrelated games
- **WHEN** `bgmod` is launched with `GAMEID=umu-0`, `GAMEID=0`, `GAMEID=umu-default`, or `GAMEID=umu-none` and no Steam or Heroic ID matches
- **THEN** `bgmod` ignores the generic `GAMEID` and falls back to path matching against `games.index`

#### Scenario: Path matching normalizes only the launched game without probing other games
- **WHEN** launcher/UMU IDs do not match and `bgmod` resolves the launched game's directory or executable
- **THEN** `bgmod` normalizes only the current game's path with `realpath`, matches it in memory against `games.index` using longest-prefix matching for directories and exact executable matching for file entries (AppImages), and rejects `/` and `$HOME`

#### Scenario: Unknown game not yet scanned by GOverlay
- **WHEN** a game is launched via the unified command before GOverlay has scanned it into `games.index`
- **THEN** `bgmod` derives a fallback `GameKey` from Steam's `appmanifest_<AppId>.acf` `"name"` (or cleaned game root folder / executable name), or falls back to `global` if no game directory can be determined

### Requirement: Decoupled configuration selection with global default
When `bgmod` is invoked from the unified global locations with automatic profile selection enabled, `bgmod` SHALL load `gameconfig/<GameKey>/` if an active custom profile exists for the resolved `GameKey` (either `goverlay-profile.conf` with `ENABLED=1` and `bgmod.conf`, or a legacy profile with cached `GAME_DIR` and no identity opt-out), and SHALL otherwise load `gameconfig/global/`, logging its decision in a `Profile:` line.

#### Scenario: Game without custom profile uses Global configuration
- **WHEN** `bgmod` resolves `GameKey` for a game that has no active custom profile
- **THEN** `bgmod` loads `gameconfig/global/bgmod.conf` and Global tool configs (`MangoHud.conf`, `vkBasalt.conf`, `vkSumi.conf`, `plugins/`, OptiScaler channel) while still identifying as `GameKey` for logs, splash title, and backups

#### Scenario: Game with active custom profile uses its custom configuration
- **WHEN** `bgmod` resolves `GameKey` for a game whose `gameconfig/<GameKey>/goverlay-profile.conf` has `ENABLED=1` and `gameconfig/<GameKey>/bgmod.conf` exists
- **THEN** `bgmod` loads `gameconfig/<GameKey>/bgmod.conf` and that profile's tool configs and logs the matched `GameKey` and profile path

#### Scenario: Paused custom profile falls back to Global configuration
- **WHEN** `gameconfig/<GameKey>/goverlay-profile.conf` contains `ENABLED=0`
- **THEN** `bgmod` ignores `gameconfig/<GameKey>/` (including any legacy cached `GAME_DIR`) and loads `gameconfig/global/`

#### Scenario: Opt-out disables runtime profile switching
- **WHEN** `RUNTIME_PROFILE=0` is set in `gameconfig/global/bgmod.conf`
- **THEN** `bgmod` always loads `gameconfig/global/` without switching to per-game configurations

### Requirement: Backward compatibility for legacy per-game invocations
`bgmod` invoked from a legacy per-game wrapper copy (`gameconfig/<Game>/bgmod`) SHALL continue using `gameconfig/<Game>/` directly without runtime profile switching.

#### Scenario: Existing per-game launch option unchanged
- **WHEN** a user launches a game with `gameconfig/<Game>/bgmod`
- **THEN** `bgmod` uses `gameconfig/<Game>/` as before

### Requirement: Isolated per-game backups and runtime state outside gameconfig
`bgmod` and `bgmod-uninstaller` SHALL store original DLL backups and cached target metadata (`TARGET_EXE`, `GAME_DIR`) per `GameKey` outside `gameconfig/` so games running with the Global configuration receive safe, non-colliding backups and `gameconfig/` remains reserved for active or paused custom profiles.

#### Scenario: Global-mode OptiScaler/ReShade launch creates isolated per-game backup
- **WHEN** a game without a custom profile is launched through the unified command with OptiScaler or ReShade enabled in Global settings
- **THEN** `bgmod` backs up any original game DLLs into the isolated backup directory for that `GameKey` rather than skipping backups or sharing a global backup folder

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

### Requirement: Steam non-Steam shortcut discovery and indexing
GOverlay SHALL parse Steam binary `userdata/*/config/shortcuts.vdf` files across native and Flatpak Steam userdata paths, surface valid non-Steam shortcuts as game cards in the Games tab (excluding GOverlay's own shortcut and deduplicating against already-discovered local entries), and record them in `gameconfig/games.index` with source `steam-shortcut`, their 32-bit `appid` as `LauncherId`, and their cleaned executable or start directory path.

#### Scenario: Non-Steam shortcut in shortcuts.vdf is indexed and shown in Games tab
- **WHEN** `userdata/<id>/config/shortcuts.vdf` contains a shortcut entry with `appid`, `AppName`, `Exe`, and `StartDir`
- **THEN** GOverlay displays a game card for `AppName` in the Games tab
- **THEN** `gameconfig/games.index` contains a `steam-shortcut` entry with `LauncherId=<appid>` and sanitized `GameKey`

#### Scenario: GOverlay's own Steam shortcut is excluded from discovery
- **WHEN** `shortcuts.vdf` contains an entry for `Goverlay` / `GOverlay`
- **THEN** GOverlay excludes that entry from the Games tab and `games.index`

### Requirement: Steam non-Steam shortcut AppId resolution at launch
When `bgmod` is launched via the unified command for a Steam non-Steam shortcut, `bgmod` SHALL extract the 32-bit shortcut `AppId` from `SteamAppId`, `STEAM_COMPAT_APP_ID`, a `AppId=<id>` launch argument, or a 64-bit `SteamGameId` shortcut ID, and match `steam-shortcut` entries in `games.index` before falling back to path matching.

#### Scenario: Shortcut launched with SteamLaunch AppId argument resolves by ID
- **WHEN** `bgmod` is launched with `SteamAppId=0` and command-line argument `AppId=2624475506` matching a `steam-shortcut` entry in `games.index`
- **THEN** `bgmod` resolves `GameKey` to that shortcut's `GameKey` without falling back to `DeriveFallbackGameKey`

#### Scenario: Shortcut launched with 64-bit SteamGameId resolves by decoded 32-bit AppId
- **WHEN** `bgmod` is launched with `SteamAppId=0` and `SteamGameId` encoding a 32-bit shortcut `appid` (`(SteamGameId shr 32)`) present in `games.index`
- **THEN** `bgmod` resolves `GameKey` to that shortcut's `GameKey`

### Requirement: Generic executable subdirectory fallback exclusion
`DeriveFallbackGameKey` SHALL treat `exe`, `system`, and `program` (case-insensitively) as generic subdirectories so unscanned games whose executables live in those folders resolve to their parent game folder rather than colliding on generic keys.

#### Scenario: Unscanned game inside EXE subdirectory resolves to parent folder
- **WHEN** an unscanned game is launched from `.../Games/Freelancer HD Edition/EXE/Freelancer.exe`
- **THEN** `DeriveFallbackGameKey` skips `EXE` and derives `GameKey` from `Freelancer HD Edition`

### Requirement: Heroic Steam shortcut deduplication
The system SHALL link a Steam non-Steam shortcut to a discovered Heroic game when the shortcut's launch options contain `heroic://launch?appName=<id>` for that game, show only one Games tab card for the pair, and keep the shortcut's AppId in `games.index` so launch-time identity resolution still succeeds.

#### Scenario: Heroic-created shortcut with matching Heroic game
- **WHEN** `shortcuts.vdf` contains a shortcut whose launch options reference a Heroic `appName` that Heroic discovery also found
- **THEN** the Games tab shows a single card for that game
- **AND** `games.index` still contains the `steam-shortcut` entry with the shortcut AppId, resolving to the same GameKey as the Heroic entry

#### Scenario: Heroic shortcut whose game is not discovered by Heroic
- **WHEN** a shortcut's launch options reference a Heroic `appName` that Heroic discovery did not find
- **THEN** the shortcut is shown as a regular Steam shortcut card

#### Scenario: Shortcut launched through Steam
- **WHEN** the linked shortcut is launched and Steam passes its `AppId=`
- **THEN** `bgmod` resolves the same GameKey as the Heroic entry

### Requirement: Launcher shortcuts carry no install path
The system SHALL NOT store an install path in `games.index` for a Steam shortcut whose `Exe` is a known game launcher (Heroic, Lutris, Steam, Flatpak).

#### Scenario: Shortcut pointing to Heroic
- **WHEN** a shortcut has `Exe=/usr/bin/heroic` and `StartDir=/usr/bin`
- **THEN** its `games.index` entry has an empty install path and is matched only by its AppId

### Requirement: System folders excluded from path-prefix matching
The `bgmod` runtime path matching SHALL ignore `games.index` directory candidates that are system folders (`/usr`, `/usr/bin`, `/usr/games`, `/opt`, `/bin`, `/sbin`, `/etc`, `/var`, `/tmp`), in addition to `/` and the home directory.

#### Scenario: Game launched under a system folder
- **WHEN** an index entry has a system folder as its install path and a game is launched from a subfolder of it
- **THEN** that entry is not used to resolve the game's profile

### Requirement: Harmonized segmented game profile pill
GOverlay SHALL render the active game profile mode using a compact segmented `Global | Custom` pill in the top-right header that matches Goverlay's rounded pill design language and adapts to both Dark and Light themes, and SHALL lock `Custom` selection with an explanatory tooltip on MangoHud tabs when MangoHud `Next` is active.

#### Scenario: Pill adapts to Dark and Light themes without clobbering
- **WHEN** GOverlay is in Dark or Light theme or the user switches themes while a game is selected
- **THEN** the segmented profile pill renders with its theme-appropriate emerald `Custom` accent and neutral `Global` surface, and refreshes immediately on theme toggle without being overwritten by generic panel theming

#### Scenario: Pill visibility is scoped to tool configuration tabs
- **WHEN** a game is selected and runtime profile switching is enabled
- **THEN** the segmented profile pill is visible on tool configuration tabs and hidden on the Games tab and the Status/Home tab

#### Scenario: Compact pill avoids tab bar crowding
- **WHEN** MangoHud's six configuration tabs are displayed at minimum window width alongside the `Next | Classic` engine pill
- **THEN** the segmented profile pill and engine pill occupy a compact top-right footprint without overlapping the `PasPlot` or `YAML` tab

#### Scenario: Profile pill locks to Global on MangoHud tabs in Next mode
- **WHEN** a game is selected and the user is on a MangoHud tab with the `Next` engine active
- **THEN** the segmented profile pill displays `Global` active, disables `Custom` clicks with a tooltip explaining that `mangohud-next` currently uses a single global `MangoHud.yml`, and restores normal `Global | Custom` behavior when switching to `Classic` or another tool section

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

### Requirement: Engine-aware MangoHud backend selection in bgmod
`bgmod` SHALL read `GOVERLAY_MANGOHUD_BACKEND` (`classic` or `next`, defaulting to `classic` when absent) from `[Config]` in `bgmod.conf` and configure MangoHud environment variables (`MANGOHUD=1` + `DISABLE_MANGOHUD_NEXT=1` + `MANGOHUD_CONFIGFILE` for `classic`; `MANGOHUD_NEXT=1` + `DISABLE_MANGOHUD=1` + `LD_PRELOAD` `libMangoHud-next.so` for `next`) with mutual layer suppression.

#### Scenario: bgmod launches game with MangoHud Next backend
- **WHEN** `bgmod.conf` has `GOVERLAY_MANGOHUD=1` and `GOVERLAY_MANGOHUD_BACKEND=next`
- **THEN** `bgmod` exports `MANGOHUD_NEXT=1` and `DISABLE_MANGOHUD=1`, does not export `MANGOHUD=1` or `MANGOHUD_CONFIGFILE`, and appends `libMangoHud-next.so` to `LD_PRELOAD` for OpenGL/Vulkan compatibility

#### Scenario: bgmod launches game with MangoHud Classic backend or legacy config
- **WHEN** `bgmod.conf` has `GOVERLAY_MANGOHUD=1` and `GOVERLAY_MANGOHUD_BACKEND=classic` (or the key is absent)
- **THEN** `bgmod` exports `MANGOHUD=1`, `DISABLE_MANGOHUD_NEXT=1`, and `MANGOHUD_CONFIGFILE` as before

#### Scenario: bgmod launches game with MangoHud disabled
- **WHEN** `bgmod.conf` has `GOVERLAY_MANGOHUD=0`
- **THEN** `bgmod` exports `MANGOHUD=0`, `DISABLE_MANGOHUD=1`, and `DISABLE_MANGOHUD_NEXT=1`
