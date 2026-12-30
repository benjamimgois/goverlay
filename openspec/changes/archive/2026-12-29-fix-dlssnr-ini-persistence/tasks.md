# Tasks

## 1. Persistent `upscalertype` markers in `goverlay.vars`

- [x] 1.1 Update `optiscaler_update.pas` (`L10150`, `L10374` for DLSS-NR; `L4795` for HelixSR) to write `upscalertype=4` and `upscalertype=3` respectively into central `goverlay.vars`, and verify both keys are written when installing/updating caches.
- [x] 1.2 In `bgmod.lpr`, normalize `ConfigDir/goverlay.vars` to include `upscalertype=<UpscalerType>` before calling `NeedsGameDirUpdate` when `UpscalerType` is `3` or `4`, and verify existing profiles without the key no longer trigger reinstall loops on subsequent launches.

## 2. Non-destructive DLSS-NR INI sync (64-bit OptiScaler route)

- [x] 2.1 Implement `SyncDlssNrOptiScalerIni(const AGameDir, ASourceDir, AConfigDir: string; APreserveIni, AUnmanagedIni: Boolean)` in `bgmod.lpr` using timestamp-aware key-level merging (`[Network]`, `[Preprocess]`, `[RenoDX]`, `[wilsjo2]`) and `EnsureDlssNrModelAvailable`, seeding from `SourceDir/ini/dlssnr-amd-optiscaler.ini` and writing `dlssnr-amd/dlssnr-amd.default.ini` only when `GameDir/dlssnr-amd.ini` does not yet exist. Verify that in-game keys (e.g., Intensity, Local tone, Local structure) survive both normal restarts and newer GOverlay updates.
- [x] 2.2 Call `SyncDlssNrOptiScalerIni` in both the up-to-date branch (`bgmod.lpr:6326-6341`) and the install/update branch (`bgmod.lpr:6701-6708`), replacing the unconditional `SafeCopyFile`. Verify `PRESERVE_INI=false` merges GOverlay keys without wiping unrelated in-game keys and `OPT_UNMANAGED_INI=1` leaves an existing game INI untouched.
- [x] 2.3 Guard the post-sync `[DlssNr]` block in `bgmod.lpr:6755-6795` so structural wiring (`Enabled=true`, `WhitePointSource=1`, `NvngxPath`, `LoadAsiPlugins=true`, `FGShortcutKey=-1`) is always applied while user keys (`Passes`, `RunBeforeSR`, `FinishedPicture`, `SkinProtection`) are written from `bgmod.conf` only on initial creation or when GOverlay settings take precedence. Verify in-game changes to before/after upscaler ordering persist across restarts.

## 3. Timestamp-aware HelixSR INI sync

- [x] 3.1 Implement `SyncHelixSrIni(const AConfigDir, AGameDir, ASourceDir: string; ANativeDlss, APreserveIni, AUnmanagedIni: Boolean)` in `bgmod.lpr` handling both Native (`GameDir/helixsr.ini`) and Standard (`GameDir/HelixSR/helixsr.ini`) paths with timestamp comparison and `PRESERVE_INI` / `OPT_UNMANAGED_INI` checks. Verify both modes preserve newer game-side edits and propagate newer GOverlay edits.
- [x] 3.2 Call `SyncHelixSrIni` in both the up-to-date branch (`bgmod.lpr:6326-6341`) and the Native/Standard install branches (`bgmod.lpr:6409-6413`, `bgmod.lpr:6512-6519`), replacing unconditional `SafeCopyFile` calls. Verify updating `helixsr.ini` in GOverlay propagates cleanly to an already up-to-date game directory.

## 4. Build and integration verification

- [x] 4.1 Compile `bgmod` and `goverlay` with no new errors or warnings (`lazbuild` / project build command) and confirm clean compilation.
- [x] 4.2 Run targeted launch simulation or manual verification for (a) DLSS-NR 64-bit OptiScaler route with modified `dlssnr-amd.ini` and `OptiScaler.ini`, (b) DLSS-NR with newer `ConfigDir/dlssnr-amd.ini`, (c) DLSS-NR with `OPT_UNMANAGED_INI=1`, and (d) HelixSR Native/Standard `helixsr.ini` propagation on an up-to-date `GameDir`.

## Workflow follow-up

- Archive `fix-dlssnr-ini-persistence` after implementation and review are complete.
