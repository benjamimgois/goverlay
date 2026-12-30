# Spec Delta

## ADDED Requirements

### Requirement: Persistent upscalertype marker for HelixSR runtime
The system SHALL record `upscalertype=3` in the central HelixSR `goverlay.vars` and ensure the active game profile's `ConfigDir/goverlay.vars` carries `upscalertype=3` before checking whether the game directory needs an update.

#### Scenario: Central HelixSR cache created or updated
- **WHEN** the HelixSR runtime is downloaded or updated in central storage
- **THEN** the central `goverlay.vars` contains `upscalertype=3` alongside its version key.

#### Scenario: Existing HelixSR profile without upscalertype marker
- **WHEN** a game with HelixSR launches and its `ConfigDir/goverlay.vars` is missing `upscalertype`
- **THEN** the launcher writes `upscalertype=3` to `ConfigDir/goverlay.vars` before running freshness checks
- **AND** skips reinstalling HelixSR files when the game directory is otherwise up to date.

### Requirement: Timestamp-aware helixsr.ini synchronization
The launcher SHALL synchronize `helixsr.ini` between GOverlay config storage and the active mode's game directory path (`GameDir/helixsr.ini` for Native DLSS or `GameDir/HelixSR/helixsr.ini` for Standard mode) in both up-to-date and install/update launch branches, respecting `PRESERVE_INI` and `OPT_UNMANAGED_INI`.

#### Scenario: GOverlay updates helixsr.ini when game is already up to date
- **WHEN** HelixSR files in the game directory are already up to date, `OPT_UNMANAGED_INI=0`, and `ConfigDir`'s `helixsr.ini` is newer than the game directory's `helixsr.ini` (or `PRESERVE_INI=false`)
- **THEN** the launcher copies `ConfigDir`'s `helixsr.ini` to the active mode's game path preserving its timestamp.

#### Scenario: Game helixsr.ini is newer or unmanaged
- **WHEN** the game directory's `helixsr.ini` exists and either `OPT_UNMANAGED_INI=1` or (`PRESERVE_INI=true` and the game file is newer than or equal to `ConfigDir`'s file)
- **THEN** the launcher leaves the game directory's `helixsr.ini` untouched.
