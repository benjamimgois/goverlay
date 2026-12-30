# Proposal

## Why

In-game adjustments made in the DLSSNR-AMD `END` overlay (Intensity, Local tone, Local structure, and before/after upscaler ordering) are discarded on every game restart (issue #536). Both DLSS-NR (64-bit OptiScaler route) and HelixSR suffer from a missing `upscalertype` entry in their central `goverlay.vars`, which forces `NeedsGameDirUpdate` to treat every launch as a reinstall and overwrite game-local INI files unconditionally.

## What Changes

- Record `upscalertype=4` for DLSS-NR and `upscalertype=3` for HelixSR in central `goverlay.vars`, and normalize `ConfigDir/goverlay.vars` in `bgmod` before freshness checks so existing caches and profiles stop triggering false reinstalls without requiring re-downloads.
- Replace unconditional `dlssnr-amd.ini` overwrites in the 64-bit OptiScaler route with timestamp-aware key-level merge synchronization (`SyncDlssNrOptiScalerIni`) that runs in both the up-to-date and install/update launch branches, preserving in-game `END` overlay fine-tuning and respecting `PRESERVE_INI` and `OPT_UNMANAGED_INI`.
- Preserve user-modified `[DlssNr]` keys (`Passes`, `RunBeforeSR`, `FinishedPicture`, `SkinProtection`) in `GameDir/OptiScaler.ini` after `SyncOptiScalerIni`, applying `bgmod.conf` values only on initial creation, when `ConfigDir/OptiScaler.ini` is newer, or when `PRESERVE_INI` is false (and never when `OPT_UNMANAGED_INI` is enabled).
- Add timestamp-aware `helixsr.ini` synchronization (`SyncHelixSrIni`) for both Native (`GameDir/helixsr.ini`) and Standard (`GameDir/HelixSR/helixsr.ini`) HelixSR modes, called in both up-to-date and install/update launch branches so stopping the reinstall loop does not prevent GOverlay edits from reaching the game.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `dlss-nr-runtime-management`: Central `goverlay.vars` records `upscalertype=4`, `bgmod` normalizes `ConfigDir/goverlay.vars` before freshness checks, `dlssnr-amd.ini` uses timestamp-aware key-level merge on the 64-bit OptiScaler route, and `[DlssNr]` user keys in `OptiScaler.ini` are no longer clobbered on every launch.
- `helixsr-runtime-management`: Central `goverlay.vars` records `upscalertype=3`, `bgmod` normalizes `ConfigDir/goverlay.vars` before freshness checks, and `helixsr.ini` uses timestamp-aware synchronization in both Native and Standard modes across both up-to-date and install/update branches.

## Impact

- `optiscaler_update.pas`: write `upscalertype=4` (DLSS-NR) and `upscalertype=3` (HelixSR) when updating central `goverlay.vars`.
- `bgmod.lpr`: normalize `ConfigDir/goverlay.vars` `upscalertype` before `NeedsGameDirUpdate`; add `SyncDlssNrOptiScalerIni` and `SyncHelixSrIni`; guard `[DlssNr]` user-key writes in `OptiScaler.ini` post-sync.
- `vkPost`, `vkBasalt`, and `ReShade` were audited and are not affected (no changes needed).
