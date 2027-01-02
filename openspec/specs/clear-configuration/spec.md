# clear-configuration Specification

## Purpose
Provides a safe configuration reset mechanism that removes all GOverlay application settings, caches, and game configuration files while preserving game DLL backup folders.

## Requirements

### Requirement: Safe Clear Configuration with Backup Preservation
The system SHALL recursively remove GOverlay configuration files, logs, caches, managed external tool configs, and directories across native, Flatpak, and custom `XDG_*` paths, including symbolic links and dangling symbolic links. The system SHALL remove a game's backup directory only after restoration succeeds, preserve non-empty `backups` folders for unrecovered games, and log the failing path when any removal fails.

#### Scenario: Preserving game backup directories containing original DLLs
- **WHEN** clear configuration is executed and a game directory contains a non-empty `backups/` folder whose game could not be restored
- **THEN** configuration files (`MangoHud.conf`, `bgmod.conf`, `OptiScaler.ini`, `fakenvapi.ini`, `goverlay.vars`, etc.) are removed, but the `backups/` directory, its original DLL files, and its parent game folder remain intact

#### Scenario: Removing configuration directories without backups
- **WHEN** clear configuration is executed on directories, games, or caches that do not contain any `backups/` directory
- **THEN** all files, symbolic links, and empty parent directories are completely deleted

#### Scenario: Removing symbolic links and dangling symbolic links
- **WHEN** clear configuration is executed on a directory containing symbolic links (such as `fgmod -> bgmod`), including when the symlink target is deleted before the symlink itself
- **THEN** the symbolic link is unlinked cleanly without leaving a dangling symlink behind or causing the parent directory removal to fail

#### Scenario: Pruning empty backup directories
- **WHEN** clear configuration is executed and a `backups/` directory is empty (contains zero files)
- **THEN** the empty `backups/` directory and any parent directory that becomes empty are removed

#### Scenario: Logging specific removal failures
- **WHEN** a file, symbolic link, or directory cannot be deleted during clear configuration
- **THEN** the system logs the exact path that failed to be removed to standard output and marks the cleanup result as partial

#### Scenario: Successful game restoration removes config and resolved backups
- **WHEN** clear configuration restores an accessible game directory cleanly via `bgmod-uninstaller`
- **THEN** original native DLLs are restored in the game folder, injected artifacts are removed, and both the game's configuration files and resolved backup directory are deleted

#### Scenario: Removing caches across XDG and Flatpak paths
- **WHEN** clear configuration is executed with native, Flatpak, or custom `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, or `XDG_CACHE_HOME` paths
- **THEN** all GOverlay config, data, and cache directories (including `~/.cache/goverlay`, `~/.var/app/io.github.benjamimgois.goverlay/cache/goverlay`, and `~/.cache/vkPost`) are cleaned

### Requirement: Clear Configuration Confirmation Dialogue
The system SHALL present a confirmation dialogue before executing complete clear configuration, clearly informing the user that all GOverlay settings, caches, installed user-space tools, and game modifications will be removed/restored while GOverlay's own desktop shortcut remains intact and backups for inaccessible games are preserved.

#### Scenario: User confirms clear configuration
- **WHEN** the user clicks "Clear configuration" in the UI and confirms the prompt
- **THEN** the background multi-phase uninstall routine starts with a live progress display and shows a completion summary when finished

#### Scenario: User cancels clear configuration
- **WHEN** the user clicks "Clear configuration" in the UI and chooses No or cancels the prompt
- **THEN** no files, game folders, tools, or directories are removed or modified

### Requirement: Preserve GOverlay Desktop Shortcuts
The system SHALL keep GOverlay's own `.desktop` shortcut files intact across native, Flatpak, and AppImage installations when executing clear configuration.

#### Scenario: GOverlay desktop shortcuts remain intact
- **WHEN** clear configuration is executed on a native, Flatpak, or AppImage installation
- **THEN** GOverlay's own `.desktop` shortcut files (such as `io.github.benjamimgois.goverlay.desktop`) are NOT removed or modified

### Requirement: Background Progress Feedback and Final Summary
The system SHALL execute the complete clear configuration workflow on a background worker thread with a live progress bar counting down from `100%` to `0%` and status text describing the current operation (similar to the startup download splash), and SHALL display a final summary upon completion.

#### Scenario: Live progress updates during multi-phase uninstall
- **WHEN** clear configuration runs across discovery, game restoration, user-space tool uninstall, and config/cache cleanup
- **THEN** the UI remains responsive and displays continuous countdown progress from `100%` down to `0%` with descriptions of the current phase and game/module being processed

#### Scenario: Final summary reports outcomes and Steam reminder
- **WHEN** the background clear configuration workflow finishes
- **THEN** the user is shown a summary with the number of restored game directories, any skipped or failed games whose backups were preserved, and a reminder to remove `bgmod %command%` from Steam launch options if uninstalling GOverlay permanently, and after dismissing the summary GOverlay exits cleanly without reopening the Component Setup wizard

### Requirement: Centralized Tool Uninstall Registry and Governance
The system SHALL maintain a single centralized uninstall registry covering every `MODULE_*` managed by GOverlay (including layers, libraries, binaries, caches, and unsolicited tool `.desktop` files), SHALL enforce complete coverage via automated unit tests, and SHALL document a review requirement whenever tools are added or updated.

#### Scenario: Contract test validates all modules are registered for uninstall
- **WHEN** the logic test suite runs
- **THEN** a contract test verifies that every active `MODULE_*` constant is present in the centralized uninstall registry

### Requirement: Preserve AppImage Steam shortcut integration assets
Clear Configuration SHALL preserve the persistent Steam shortcut launch wrapper (`goverlay-steam-launch.sh`) and shortcut icon (`goverlay.png`) installed under GOverlay's user data directory so existing non-Steam GOverlay shortcuts remain launchable after configuration cleanup.

#### Scenario: Clear Configuration on Steam Deck with a Steam shortcut
- **WHEN** the user runs Clear Configuration from an AppImage installation that has a Steam non-Steam shortcut pointing to `~/.local/share/goverlay/goverlay-steam-launch.sh`
- **THEN** `goverlay-steam-launch.sh` and `goverlay.png` remain present while user configuration, caches, logs, and game/tool payload files are removed

#### Scenario: Repeated Clear Configuration preserves wrapper permissions
- **WHEN** Clear Configuration runs after the persistent Steam wrapper was already installed
- **THEN** the wrapper file is not unlinked or overwritten during cleanup and keeps its executable permissions
