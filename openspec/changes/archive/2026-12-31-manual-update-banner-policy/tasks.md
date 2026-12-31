# Tasks

## 1. Dismissed Update Persistence (`configmanager.pas`)

- [x] 1.1 Add `GetDismissedUpdateVersion`, `SetDismissedUpdateVersion`, and `IsUpdateDismissed` helpers persisting under `[DismissedUpdates]` in `goverlay.conf`; add unit tests in `tests/logic/logic_test_cases.pas` verifying exact match suppression and newer-version re-appearance.

## 2. Selective Startup Auto-Update Policy (`overlayunit.pas`)

- [x] 2.1 Update `TStartupDownloadThread` so only missing mandatory libraries, `OptiPatcher`, and `OptiScaler Nightly` trigger automatic startup downloads/splash, while all other enabled installed modules (`DLSS-NR`, `OptiScaler Stable`, `DLSS Enabler`, `HelixSR`, `ReShade`, `vkSumi`, `vkPost`, `vkNemu`, `MAKO`, `lsfg-vk`, `AFMF`) collect into a pending-updates list filtered by `IsUpdateDismissed`.
- [x] 2.2 Ensure startup checks remain non-blocking and silent on network failures.

## 3. Global Blue Update Banner & Background Batch Worker (`overlayunit.pas`, `home_tab.pas`)

- [x] 3.1 Build `FGlobalUpdateBanner` anchored above `goverlayPageControl` with Dark/Light blue/cyan theme styling (`4px` left accent bar), single vs grouped multi-update wording, `Update`/`Update All` button, `Dismiss` button, and inline `TProgressBar` + status label.
- [x] 3.2 Implement `TManualUpdateBatchThread` reusing existing `CheckAndInstall*` routines to install pending banner updates with monotonic inline progress, hiding the banner, showing a completion toast, and refreshing the **Home** tab status on finish.
- [x] 3.3 Wire `Dismiss` to persist dismissed module versions via `SetDismissedUpdateVersion` and hide the banner immediately; wire theme switches to repaint `FGlobalUpdateBanner`.

## 4. Tests & Verification

- [x] 4.1 Add GUI tests in `tests/gui/gui_test_cases.pas` verifying single vs grouped banner display, `Dismiss` hiding and persisting versions, and Dark/Light theme styling.
- [x] 4.2 Build with `lazbuild goverlay.lpi` and `lazbuild --ws=qt6 tests/gui/gui_tests.lpi`, run `make test-logic` and targeted GUI tests, and confirm 0 errors/failures.

## Workflow follow-up

- Visually inspect the global blue banner in Dark and Light themes (single update, grouped updates, and alongside an amber missing-dependency alert).
- Archive `manual-update-banner-policy` after verification passes.
