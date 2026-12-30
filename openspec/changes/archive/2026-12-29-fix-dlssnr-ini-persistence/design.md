# Design

## Context

See `proposal.md` for motivation and issue #536 root cause.

Current state in the codebase:
- `NeedsGameDirUpdate` (`bgmod.lpr:1810`) delegates to `NeedsUpdateWithKeys` (`bgmod.lpr:1731`), comparing `upscalertype` between `GameDir/goverlay.vars` and `ConfigDir/goverlay.vars`.
- `bgmod.lpr:6924` writes `upscalertype=4` (DLSS-NR) or `upscalertype=3` (HelixSR) to `GameDir/goverlay.vars`, while `optiscaler_update.pas` (`L10150`, `L10374` for DLSS-NR; `L4795` for HelixSR) never writes `upscalertype` to `SourceDir/goverlay.vars`.
- On every launch, `NeedsGameDirUpdate` therefore returns `True` for both DLSS-NR and HelixSR.
- In the 64-bit OptiScaler route for DLSS-NR:
  - The up-to-date branch (`bgmod.lpr:6326-6341`) does not synchronize `dlssnr-amd.ini`.
  - The install/update branch (`bgmod.lpr:6701-6708`) unconditionally runs `SafeCopyFile` from `ConfigDir/dlssnr-amd.ini` to `GameDir/dlssnr-amd.ini` (and `dlssnr-amd/dlssnr-amd.default.ini`), wiping out in-game `END` overlay settings.
  - Right after `SyncOptiScalerIni` (`bgmod.lpr:6755-6795`), `[DlssNr]` user keys (`Passes`, `RunBeforeSR`, `FinishedPicture`, `SkinProtection`) are unconditionally overwritten in `GameDir/OptiScaler.ini` from `bgmod.conf`.
- In HelixSR:
  - The up-to-date branch (`bgmod.lpr:6326-6341`) does not synchronize `helixsr.ini`.
  - Both Native (`bgmod.lpr:6409-6413`) and Standard (`bgmod.lpr:6512-6519`) install branches unconditionally copy `helixsr.ini` via `SafeCopyFile`.
- Audit of other tools: `vkPost` (`bgmod.lpr:7365-7380`) and `vkBasalt` are launched purely via environment variables (`VKPOST_CONFIG_FILE` / `VKBASALT_CONFIG_FILE`) without copying or overwriting config files into `GameDir`; `ReShade` (`bgmod.lpr:7199-7212`) only updates search paths and fills empty `PresetPath`/`KeyOverlay`. None of these are affected.

## Goals / Non-Goals

**Goals:**
- Stop false-positive reinstall loops on every boot for both DLSS-NR (64-bit OptiScaler route) and HelixSR, including existing caches and game profiles without requiring re-download.
- Preserve in-game `END` overlay fine-tuning in `GameDir/dlssnr-amd.ini` while still propagating newer GOverlay changes on a per-key merge basis.
- Preserve user-modified `[DlssNr]` keys (`Passes`, `RunBeforeSR`, `FinishedPicture`, `SkinProtection`) in `GameDir/OptiScaler.ini`.
- Ensure `helixsr.ini` changes from GOverlay continue to propagate in both Native and Standard modes once the reinstall loop is fixed.

**Non-Goals:**
- Bidirectional copy-back of `GameDir/dlssnr-amd.ini` into `ConfigDir/dlssnr-amd.ini` (Option B) — excluded because `overlay_config.pas:3233-3303` rebuilds `ConfigDir/dlssnr-amd.ini` from scratch and would require a larger refactor.
- Changing the 32-bit DX9 route (`SyncDlssNrDx9Ini`), which already uses timestamp-aware key-level merging.
- Changing `vkPost`, `vkBasalt`, `ReShade`, or `fakenvapi.ini` synchronization.

## Decisions

### 1. Persist and normalize `upscalertype` in `goverlay.vars`
- Write `upscalertype=4` in `optiscaler_update.pas` (`L10150`, `L10374`) for DLSS-NR central cache.
- Write `upscalertype=3` in `optiscaler_update.pas` (`L4795`) for HelixSR central cache.
- In `bgmod.lpr`, normalize `ConfigDir/goverlay.vars` to contain `upscalertype=<UpscalerType>` before calling `NeedsGameDirUpdate` when `UpscalerType` is `3` or `4` (and `ConfigDir/goverlay.vars` already exists).
- *Alternative considered*: Ignore `upscalertype` in `NeedsUpdateWithKeys`. Rejected because `upscalertype` is intentionally used to detect switches between upscalers in `GameDir`.

### 2. Option A: Timestamp-aware key-level merge for `dlssnr-amd.ini` (`SyncDlssNrOptiScalerIni`)
- Add `SyncDlssNrOptiScalerIni(const AGameDir, ASourceDir, AConfigDir: string; APreserveIni, AUnmanagedIni: Boolean)` in `bgmod.lpr`, mirroring `SyncDlssNrDx9Ini` (`bgmod.lpr:3536`).
- Call it in both the up-to-date branch (`bgmod.lpr:6335`) and the install/update branch (`bgmod.lpr:6701`).
- Behavior:
  - When `GameDir/dlssnr-amd.ini` does not exist: load template from `SourceDir/ini/dlssnr-amd-optiscaler.ini` if present, merge GOverlay keys (`[Network]`, `[Preprocess]`, `[RenoDX]` including `NRHookPoint`, `[wilsjo2]`), call `EnsureDlssNrModelAvailable`, save to `GameDir/dlssnr-amd.ini` and `GameDir/dlssnr-amd/dlssnr-amd.default.ini`.
  - When `GameDir/dlssnr-amd.ini` already exists:
    - If `AUnmanagedIni` is true, leave it untouched.
    - If `APreserveIni` is true and `AgeConfig <= AgeGame`, leave it untouched so in-game `END` overlay adjustments remain intact.
    - Otherwise (`AgeConfig > AgeGame` or `not APreserveIni`), load `GameDir/dlssnr-amd.ini`, merge only GOverlay-managed keys on top (preserving Intensity, Local tone, Local structure, and other in-game keys), call `EnsureDlssNrModelAvailable`, and save.
- *Alternative considered*: Full bidirectional sync (Option B). Rejected to avoid invasive changes to `overlay_config.pas` where `dlssnr-amd.ini` is regenerated from scratch on save.

### 3. Guard `[DlssNr]` user-key writes in `OptiScaler.ini`
- In `bgmod.lpr:6755-6795`, keep structural wiring unconditional (`Enabled=true`, `WhitePointSource=1`, `NvngxPath`, `LoadAsiPlugins=true`, `FGShortcutKey=-1`).
- Only write user-facing `[DlssNr]` keys (`Passes`, `RunBeforeSR`, `FinishedPicture`, `SkinProtection`) from `bgmod.conf` when:
  - `GameDir/OptiScaler.ini` was just created (did not exist before `SyncOptiScalerIni`), OR
  - `not UnmanagedIni` and (`not PreserveIni` or `ConfigDir/OptiScaler.ini` is newer than `GameDir/OptiScaler.ini`).
- *Rationale*: Preserves in-game changes to before/after upscaler ordering while keeping runtime wiring intact.

### 4. Timestamp-aware `helixsr.ini` sync (`SyncHelixSrIni`)
- Add `SyncHelixSrIni(const AConfigDir, AGameDir, ASourceDir: string; ANativeDlss, APreserveIni, AUnmanagedIni: Boolean)` in `bgmod.lpr`.
- Resolve destination path as `GameDir/helixsr.ini` (when `ANativeDlss`) or `GameDir/HelixSR/helixsr.ini` (Standard mode).
- Resolve source config as `ConfigDir/HelixSR/helixsr.ini` (falling back to `ConfigDir/helixsr.ini`), and template from `SourceDir/HelixSR-fsrfg/helixsr.ini` or `SourceDir/helixsr.ini`.
- Call `SyncHelixSrIni` in both the up-to-date branch (`bgmod.lpr:6335`) and the install/update branches (`bgmod.lpr:6409` Native, `bgmod.lpr:6512` Standard), respecting `APreserveIni` and `AUnmanagedIni`.

## Risks / Trade-offs

- [Users who delete `GameDir/dlssnr-amd.ini` or verify/wipe game files lose in-game `END` overlay tweaks] → Acceptable trade-off of Option A; `ConfigDir/dlssnr-amd.ini` retains GOverlay's managed settings.
- [Filesystem timestamp granularity (1–2s)] → `AgeConfig <= AgeGame` strictly favors preserving in-game changes on equal timestamps, matching `SyncDlssNrDx9Ini`.
- [Existing profiles have stale `ConfigDir/goverlay.vars` without `upscalertype`] → Mitigated by normalizing `ConfigDir/goverlay.vars` in `bgmod.lpr` right before `NeedsGameDirUpdate`.
- [First launch after upgrading with `dlssnr-amd.ini` already overwritten by 2.1.1] → Users will re-apply their fine-tuning once; subsequent boots will preserve it.
