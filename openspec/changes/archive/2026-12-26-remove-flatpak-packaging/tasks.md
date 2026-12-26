# Tasks

## 1. CI & Packaging Removal

- [x] 1.1 Delete `.github/workflows/flatpak-release.yml`, the `flatpak/` directory, `data/goverlay.sh.flatpak`, and `path_fix.patch`; verify none of the remaining manifests or build scripts reference them.
- [x] 1.2 Remove the `build-flatpak` jobs, `stable-flatpak-*` artifact downloads, and `*.flatpak` release file globs from `.github/workflows/appimage.yml` and `.github/workflows/release.yml` (fixing `needs:` on `release`); verify both workflow files parse cleanly with `python3 -c "import yaml; ..."`.

## 2. Core Detection & Utility Units Cleanup

- [x] 2.1 Remove `GOVERLAY_PKG_FLATPAK`, `IsRunningInFlatpak`, and Flatpak sandbox branches from `systemdetector.pas`, `configmanager.pas`, `bgmod_resources.pas`, `apputils.pas`, `goverlay_system.pas`, `overlay_utils.pas`, and `protontricksunit.pas`; verify no references to `IsRunningInFlatpak`, `GOVERLAY_PKG_FLATPAK`, or `flatpak-spawn` remain in these units.
- [x] 2.2 Remove unused Flatpak-only resource strings (`rsIntelFixNoFlatpak`, `rsGameModeFlatpakPrompt`, `rsSteamShortcutFlatpakInfo`, and any other unreferenced Flatpak strings) from `goverlay_strings.pas`; verify no remaining references in the repo.

## 3. UI Tabs & PasCube Cleanup

- [x] 3.1 Remove `IsRunningInFlatpak`, `FLATPAK_ID`, and Flatpak extension checks/dialogs from `overlayunit.pas`, `home_tab.pas`, `games_tab.pas`, `optiscaler_update.pas`, `optiscaler_tab.pas`, `lossless_scaling_tab.pas`, and `pascube_src/src/UnitPasCubeScreen.pas` while preserving all third-party Flatpak launcher detection (Steam/Heroic/Lutris/Faugus Flatpak) and `mangohud-global-flatpak-isolation` config mirroring; verify `rg "IsRunningInFlatpak|GOVERLAY_PKG_FLATPAK|FLATPAK_ID|flatpak-spawn" --glob '*.pas'` returns zero matches outside tests.

## 4. Tests & Documentation Update

- [x] 4.1 Remove Goverlay-in-Flatpak test cases (`TFlatpakPathAlignmentTests` and `IsRunningInFlatpak` assertions) from `tests/logic/logic_test_cases.pas` and `tests/gui/gui_test_cases.pas` while preserving `TMangoHudFlatpakIsolationTests`; verify both test suites compile cleanly.
- [x] 4.2 Update `README.md` to remove the Flathub badge, Flatpak installation section, and Heroic Flatpak wrapper section, promote the official AppImage (with auto-update and SteamOS/Desktop integration), and add a short "Migrating from Flatpak" section covering `~/.var/app/io.github.benjamimgois.goverlay/data/goverlay/`; verify markdown links and headings are consistent.

## 5. Build, Validation & External Flathub EOL

- [x] 5.1 Build `goverlay`, `pascube`, and `tests/logic/logic_tests`, and run `make tests` (`appstreamcli validate --pedantic` + `desktop-file-validate`) plus `TMangoHudFlatpakIsolationTests` and `TAppImageManagerTests`; verify zero build errors and preserved tests pass.
- [ ] 5.2 (Manual / External) Open a PR on `flathub/io.github.benjamimgois.goverlay` (and `beta` branch if present) adding `flathub.json` with the `"end-of-life"` message documented in `design.md` to delist the app and notify existing Flathub users.
