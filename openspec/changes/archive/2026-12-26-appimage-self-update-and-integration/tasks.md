# Tasks

## 1. Release CI Checksum Publication

- [x] 1.1 Update `.github/workflows/release.yml` to generate `goverlay-<version>-<arch>.AppImage.sha256` alongside every built AppImage (`x86_64` and `aarch64`) and include `*.AppImage.sha256` in release upload steps; verify YAML syntax and that both `gh release upload` and `softprops/action-gh-release` match the new files.

## 2. Core `appimage_manager.pas` Unit

- [x] 2.1 Create `appimage_manager.pas` with AppImage runtime detection (`IsWritableAppImage`, `GetStableAppImagePath`), `goverlay.conf` `[AppImage]` dismissal helpers, and existing desktop/Gear Lever entry detection (`ShouldShowIntegrationPrompt`); verify unit compiles cleanly with `lazbuild`.
- [x] 2.2 Implement `ResolveAppImageReleaseAsset` (matching host arch `x86_64`/`aarch64`, resolving `.AppImage.sha256` sidecar or GitHub API `digest`), `VerifyAppImageFile` (non-empty size, ELF magic `\x7FELF`, case-insensitive SHA-256), and `ApplyAppImageUpdate` (`chmod 0755` + atomic `fpRename` from `<APPIMAGE>.new`); verify with new logic unit tests in `tests/logic/logic_test_cases.pas`.
- [x] 2.3 Implement `TAppImageUpdateThread` using `curl` with progress reporting, cancellation, and cleanup of `<APPIMAGE>.new` on cancel or error; verify thread compiles and cancels cleanly without modifying the target file.

## 3. In-App Self-Update UI Wiring

- [x] 3.1 Wire `gupdateBitBtnClick` in `overlayunit.pas` to invoke the self-update progress dialog when `IsWritableAppImage` is true and fall back to `OpenURL(ReleaseURL)` otherwise; verify non-AppImage and read-only paths still open the release URL.
- [x] 3.2 Add the self-update progress dialog (percentage/bytes, Cancel button), error fallback offering to open the release page, and post-update "Restart now" prompt that relaunches `$APPIMAGE` and terminates the current instance; verify with a local build and mock/test AppImage path.

## 4. First-Launch Desktop & Steam Gaming Mode Integration

- [x] 4.1 Implement `InstallDesktopIntegration` in `appimage_manager.pas` (copy `$APPIMAGE` to `~/Applications/Goverlay.AppImage`, `chmod 0755`, install icon to `~/.local/share/icons/hicolor/512x512/apps/io.github.benjamimgois.goverlay.png`, write `~/.local/share/applications/io.github.benjamimgois.goverlay.desktop`); verify with logic tests using a temporary isolated `HOME`.
- [x] 4.2 Reuse `assets/goverlay-steam-shortcut.py` via `CreateSteamShortcutForAppImage` targeting `~/Applications/Goverlay.AppImage` with `data/icons/512x512/goverlay.png` and `data/steam_grid`, plus `ShutdownSteamAndWait` (`steam -shutdown` with 15s timeout); verify missing `python3`/helper and running-Steam branches behave cleanly.
- [x] 4.3 Add the first-launch integration dialog (Desktop Integration checkbox, Steam Gaming Mode shortcut checkbox when Steam is detected, "Don't ask again" checkbox) and post-integration relaunch prompt, hooked after startup in `overlayunit.pas`; verify prompt is skipped when dismissed, already at `~/Applications/Goverlay.AppImage`, or managed by an existing `.desktop` entry.

## 5. Tests & Final Verification

- [x] 5.1 Run the logic test suite covering AppImage asset resolution, ELF/SHA-256 verification, atomic swap, dismissal persistence, and desktop entry generation; verify all new and existing tests pass.
- [ ] 5.2 Complete manual verification on Desktop Linux / SteamOS (or equivalent AppImage run): fresh launch from `~/Downloads/`, Desktop + Steam Gaming Mode shortcut creation with grid artwork, Gear Lever / already-integrated skip, and in-app self-update with restart.
