# Design

## Context

See `proposal.md` for motivation and scope. Currently:
- `TStartupDownloadThread` in `overlayunit.pas:14275-14485` checks all enabled modules and immediately adds every update to `Steps`, triggering the boot splash and automatic downloads.
- Amber missing-dependency banners (`CreateDependencyWarningBanner`) already exist for critical missing files (`nvngx_dlssnr.dll`, `OptiScaler.dll`, etc.) and must remain visually distinct.
- `home_tab.pas` already renders per-module status rows and manual update actions for all modules.

## Goals / Non-Goals

**Goals:**
- Restrict automatic startup updates strictly to `OptiPatcher` and `OptiScaler Nightly` (plus initial self-healing downloads of missing mandatory libraries).
- Surface all other available updates via one non-blocking global blue banner above the tab strip with inline progress and persistent per-version `Dismiss`.
- Keep manual updates on the **Home** tab unchanged and synchronized after banner updates finish.

**Non-Goals:**
- Changing missing-library self-healing logic on first launch.
- Adding per-tab duplicate update banners.
- Auto-dismissing or silencing critical amber dependency warnings.

## Decisions

1. **Split `TStartupDownloadThread` into auto-update vs notify-only**
   - Auto-update steps remain only: `HasMissingMandatoryLibraries`, `NeedOptiEdge` (`OptiScaler Nightly`), and `NeedOptiPatcher` (`OptiPatcher`).
   - All other update booleans (`NeedOptiStable`, `NeedDlssEnablerStable`, `NeedDlssEnablerEdge`, `NeedHelixSR`, `NeedDlssNrRdna3`, `NeedDlssNrRdna4`, `NeedReShade`, `NeedVkSumi`, `NeedVkPost`, `NeedVkNemu`, `NeedMako`, `NeedLsfgVk`, `NeedAfmf`) populate a `TPendingUpdateItem` list (`ModuleKey`, `DisplayName`, `RemoteVersion`, `Arch`) instead of triggering the boot splash or auto-download.
   - Filter out items where `TConfigManager.IsUpdateDismissed(ModuleKey, RemoteVersion)` is `True` (exact version match or newer check via `CompareVersions`).
   - Call `Synchronize` to pass remaining pending items to the main thread and show `FGlobalUpdateBanner`.

2. **Persistence in `configmanager.pas` (`[DismissedUpdates]`)**
   - Add helpers:
     - `GetDismissedUpdateVersion(const AModuleKey: string): string`
     - `SetDismissedUpdateVersion(const AModuleKey, AVersion: string)`
     - `IsUpdateDismissed(const AModuleKey, ARemoteVersion: string): Boolean`
   - Store under `[DismissedUpdates]` in `goverlay.conf`. If `ARemoteVersion` matches the saved string (or `CompareVersions(ARemoteVersion, SavedVer) <= 0`), suppress the banner; when a newer version ships, the banner reappears naturally.

3. **Global Blue Update Banner UI (`FGlobalUpdateBanner` in `overlayunit.pas`)**
   - Anchored at the top of the main content container above `goverlayPageControl` (visible across all tabs when pending updates exist).
   - Palette matching the validated mockup:
     - Dark: bg `RGB(22, 38, 58)`, border `RGB(36, 69, 102)`, left bar `4px RGB(48, 190, 240)`, title `RGB(230, 244, 255)`, subtitle `RGB(156, 196, 228)`.
     - Light: bg `RGB(224, 242, 254)`, border `RGB(186, 230, 253)`, left bar `4px RGB(2, 132, 199)`, title `RGB(12, 74, 110)`, subtitle `RGB(3, 105, 161)`.
   - Action row: primary blue `Update` (single) / `Update All` (multiple) button + subtle `Dismiss` button.
   - Inline progress state: hides buttons and shows a compact `TProgressBar` + status label while `TManualUpdateBatchThread` runs.

4. **Background worker (`TManualUpdateBatchThread`)**
   - Reuses existing `CheckAndInstall*` functions sequentially with monotonic weighted progress reporting (`0..100%`) back to `FGlobalUpdateBanner`.
   - On completion: hides banner, shows success/partial-failure toast notification, and triggers a Home tab status refresh.

## Risks / Trade-offs

- **Exact remote version strings unavailable for a module** → Fallback to checking `Is*UpdateAvailable` with a known remote tag helper; if a remote tag is empty, skip dismissal comparison or record `'unknown'` cleanly so it does not loop endlessly.
- **User starts a manual update from Home while banner is visible** → Re-check/refresh pending list after Home installs an item so the banner clears items that are now up to date.
- **Theme switch while banner is visible** → Include `FGlobalUpdateBanner` in `ApplyTheme` / `UpdateGlobalUpdateBannerTheme`.
