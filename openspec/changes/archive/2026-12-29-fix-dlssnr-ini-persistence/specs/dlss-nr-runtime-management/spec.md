# Spec Delta

## ADDED Requirements

### Requirement: Persistent upscalertype marker for DLSS-NR runtime
The system SHALL record `upscalertype=4` in the central DLSS-NR `goverlay.vars` and ensure the active game profile's `ConfigDir/goverlay.vars` carries `upscalertype=4` before checking whether the game directory needs an update.

#### Scenario: Central cache created or updated
- **WHEN** the DLSS-NR runtime is downloaded or updated in central storage
- **THEN** the central `goverlay.vars` contains `upscalertype=4` alongside its version key.

#### Scenario: Existing profile without upscalertype marker
- **WHEN** a game with DLSS-NR (64-bit OptiScaler route) launches and its `ConfigDir/goverlay.vars` is missing `upscalertype`
- **THEN** the launcher writes `upscalertype=4` to `ConfigDir/goverlay.vars` before running freshness checks
- **AND** skips reinstalling DLSS-NR files when the game directory is otherwise up to date.

### Requirement: Non-destructive DLSS-NR INI synchronization on OptiScaler route
On the 64-bit OptiScaler route, the system SHALL synchronize `dlssnr-amd.ini` using timestamp-aware key-level merging in both up-to-date and install/update launch branches, preserving in-game `END` overlay settings while respecting `PRESERVE_INI` and `OPT_UNMANAGED_INI`.

#### Scenario: Game file modified in-game is newer or equal
- **WHEN** the game launches with `PRESERVE_INI=true`, `OPT_UNMANAGED_INI=0`, and `GameDir/dlssnr-amd.ini` exists with a modification time newer than or equal to `ConfigDir/dlssnr-amd.ini`
- **THEN** the launcher leaves `GameDir/dlssnr-amd.ini` untouched, preserving in-game adjustments such as Intensity, Local tone, and Local structure.

#### Scenario: GOverlay configuration is newer
- **WHEN** the game launches with `OPT_UNMANAGED_INI=0` and `ConfigDir/dlssnr-amd.ini` is newer than `GameDir/dlssnr-amd.ini` (or `PRESERVE_INI=false`)
- **THEN** the launcher merges only GOverlay-managed keys (`[Network]`, `[Preprocess]`, `[RenoDX]`, and `[wilsjo2]`) into `GameDir/dlssnr-amd.ini`
- **AND** preserves unrelated in-game fine-tuning keys in `GameDir/dlssnr-amd.ini`.

#### Scenario: Game INI missing on first install
- **WHEN** `GameDir/dlssnr-amd.ini` does not exist during launch
- **THEN** the launcher seeds it from the runtime template when present, merges GOverlay-managed keys, validates model availability, and writes both `GameDir/dlssnr-amd.ini` and `GameDir/dlssnr-amd/dlssnr-amd.default.ini`.

#### Scenario: Unmanaged INI mode enabled
- **WHEN** `OPT_UNMANAGED_INI=1` and `GameDir/dlssnr-amd.ini` already exists
- **THEN** the launcher leaves `GameDir/dlssnr-amd.ini` untouched regardless of timestamps.

### Requirement: Preserve in-game DLSS-NR settings in OptiScaler.ini
During DLSS-NR deployment on the 64-bit OptiScaler route, the launcher SHALL always apply structural wiring in `GameDir/OptiScaler.ini` but SHALL only write user-configurable `[DlssNr]` keys from `bgmod.conf` when creating the INI or when GOverlay settings take precedence.

#### Scenario: User changed upscaler ordering in-game
- **WHEN** `GameDir/OptiScaler.ini` already exists, `OPT_UNMANAGED_INI=1` or (`PRESERVE_INI=true` and `GameDir/OptiScaler.ini` is newer than or equal to `ConfigDir/OptiScaler.ini`)
- **THEN** the launcher preserves existing `Passes`, `RunBeforeSR`, `FinishedPicture`, and `SkinProtection` values in `GameDir/OptiScaler.ini`
- **AND** still enforces structural wiring (`Enabled=true`, `WhitePointSource=1`, `NvngxPath`, `LoadAsiPlugins=true`, `FGShortcutKey=-1`).

#### Scenario: Initial OptiScaler.ini creation or newer GOverlay config
- **WHEN** `GameDir/OptiScaler.ini` is newly initialized, or `OPT_UNMANAGED_INI=0` and (`PRESERVE_INI=false` or `ConfigDir/OptiScaler.ini` is newer than `GameDir/OptiScaler.ini`)
- **THEN** the launcher applies `Passes`, `RunBeforeSR`, `FinishedPicture`, and `SkinProtection` from `bgmod.conf` alongside structural wiring.
