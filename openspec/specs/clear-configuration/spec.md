# clear-configuration Specification

## Purpose
Provides a safe configuration reset mechanism that removes all GOverlay application settings, caches, and game configuration files while preserving game DLL backup folders.

## Requirements

### Requirement: Safe Clear Configuration with Backup Preservation
The system SHALL recursively remove GOverlay configuration files, logs, caches, and directories across native and Flatpak configuration paths, including symbolic links and dangling symbolic links, while preserving any non-empty `backups` directory and its parent directory path structure, and SHALL log the specific failing path when a file, symlink, or directory cannot be removed.

#### Scenario: Preserving game backup directories containing original DLLs
- **WHEN** clear configuration is executed and a game directory contains a non-empty `backups/` folder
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

### Requirement: Clear Configuration Confirmation Dialogue
The system SHALL present a confirmation dialogue before executing configuration reset, clearly informing the user that application settings and configs will be cleared while game DLL backups will be preserved.

#### Scenario: User confirms clear configuration
- **WHEN** the user clicks "Clear configuration" in the UI and confirms the prompt
- **THEN** the safe cleanup routine is executed and a success notification is shown upon completion

#### Scenario: User cancels clear configuration
- **WHEN** the user clicks "Clear configuration" in the UI and chooses No or cancels the prompt
- **THEN** no files or directories are removed or modified
