# Proposal

## Why

Currently `TStartupDownloadThread` auto-updates all enabled modules (`OptiScaler Stable/Nightly`, `OptiPatcher`, `DLSS Enabler`, `HelixSR`, `DLSS-NR`, `ReShade`, `vkSumi`, `vkPost`, `vkNemu`, `MAKO`, `lsfg-vk`, `AFMF`) during startup. That triggers unexpected downloads and splash delays whenever any upstream runtime updates. Limiting automatic startup updates to **OptiPatcher** and **OptiScaler Nightly** (while still downloading missing mandatory libraries on first launch) and surfacing all other available updates through a non-blocking **global blue update notification banner** keeps startup fast and puts users in explicit control.

## What Changes

- **Restrict startup auto-updates** to **`OptiPatcher`** and **`OptiScaler Nightly`** (edge builds), alongside existing self-healing downloads for missing mandatory libraries.
- **Check all other enabled installed modules in background** without auto-downloading: `DLSS-NR`, `OptiScaler Stable`, `DLSS Enabler`, `HelixSR`, `ReShade`, `vkSumi`, `vkPost`, `vkNemu`, `MAKO`, `lsfg-vk`, and `AFMF`.
- **Add a global blue update notification banner** anchored at the top of the main content area (above the tab strip), styled in blue/cyan (Dark & Light themes) to distinguish optional updates from amber missing-dependency alerts:
  - Displays a single update (`Update available: <Name> (<Version>)` + `[ Update ]`) or groups multiple pending updates (`<N> updates available` + list + `[ Update All ]`).
  - Clicking **`Update` / `Update All`** runs downloads in a background thread with an **inline progress bar and status text** inside the banner, then hides the banner, shows a success toast, and refreshes **Home** tab status.
  - Clicking **`Dismiss`** permanently suppresses the banner for those module+version pairs (persisted in `goverlay.conf` under `[DismissedUpdates]`); manual updates remain available anytime in the **Home** tab, and a newer release re-triggers the banner.

## Capabilities

### New Capabilities
<!-- None; extends startup-libraries-verification. -->

### Modified Capabilities
- `startup-libraries-verification`: Add selective startup auto-update policy (`OptiPatcher` + `OptiScaler Nightly` only) and the global blue update notification banner with inline progress and permanent per-version dismissal.

## Impact

- **Code**: `overlayunit.pas`, `optiscaler_update.pas`, `configmanager.pas`, `home_tab.pas`.
- **Tests**: `tests/logic/logic_test_cases.pas` (dismiss persistence & filtering), `tests/gui/gui_test_cases.pas` (banner display, single/grouped wording, dismiss persistence, theme colors).
- **Non-goals**: Removing or altering manual update actions on the **Home** tab; changing missing-mandatory-library self-healing on first launch; altering existing amber missing-dependency alert banners.
