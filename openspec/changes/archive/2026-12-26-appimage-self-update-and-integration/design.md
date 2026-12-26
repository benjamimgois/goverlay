# Design

## Context

See [proposal.md](proposal.md) for motivation and scope.

Current codebase anchor points:
- `goverlay_system.pas`: `CheckGoverlayUpdate` (L236), `GetLatestGoverlayVersion`, and `GLatestVersion` already detect newer GitHub releases and toggle `gupdateBitBtn`.
- `overlayunit.pas`: `gupdateBitBtnClick` (L7511) currently only calls `OpenURL(URL_GOVERLAY_RELEASES + GLatestVersion)`. `CreateSteamShortcutMenuItemClick` (L9200) already locates `assets/goverlay-steam-shortcut.py`, `data/icons/512x512/goverlay.png`, and `data/steam_grid/`, checks `IsProcessRunningPure('steam')`, and invokes `python3`.
- `systemdetector.pas`: already defines `GOVERLAY_PKG_APPIMAGE` and detects `$APPIMAGE`.
- `assets/goverlay-steam-shortcut.py`: writes Steam `shortcuts.vdf` entries and copies Gaming Mode artwork (`data/steam_grid`) computed from the executable path.
- `.github/workflows/release.yml`: builds and publishes `goverlay-<version>-<arch>.AppImage` and `.zsync` files for `x86_64` and `aarch64`, without `.sha256` sidecars today.
- `goverlay.conf`: stores app-wide preferences such as `[Modules]` and first-run flags.

## Goals / Non-Goals

**Goals:**
- Isolate AppImage lifecycle logic in a dedicated unit (`appimage_manager.pas`) so `overlayunit.pas` only wires UI actions.
- Guarantee safe, atomic self-updates preserving the exact `$APPIMAGE` path and filename.
- Reuse `assets/goverlay-steam-shortcut.py` and `data/steam_grid/` directly for first-launch Steam Deck Gaming Mode integration.
- Keep all failure paths non-destructive (original `$APPIMAGE` untouched on failed update or copy; graceful fallback to browser URL when not writable).

**Non-Goals:**
- Flatpak removal or changes to `IsRunningInFlatpak` branches (separate change).
- Bundling a `zsync` binary or modifying existing `UPINFO` / `.zsync` generation.
- Changing how native packages (`.deb`, `.rpm`, Arch/AUR) check or apply updates.

## Decisions

1. **Direct HTTP Download + SHA-256 over embedded zsync**
   - *Choice*: Use `curl` (already used across `goverlay_system.pas` and `optiscaler_update.pas`) to download the matching release AppImage and verify its SHA-256 digest (via `*.AppImage.sha256` sidecar or GitHub API `digest` field).
   - *Rationale*: Zero new binary dependencies inside `quick-sharun`, straightforward progress parsing, and simple failure recovery.
   - *Alternative considered*: Bundling `zsync2` / `appimageupdatetool` for delta updates. Rejected for now due to extra packaging complexity and maintenance; `.zsync` files remain published for users of Gear Lever or external tools.

2. **Dedicated `appimage_manager.pas` unit**
   - *Choice*: Create `appimage_manager.pas` exposing:
     - AppImage state helpers (`IsWritableAppImage`, `GetStableAppImagePath`, `ShouldShowIntegrationPrompt`, `SetIntegrationPromptDismissed`)
     - Release asset resolution (`ResolveAppImageReleaseAsset` returning download URL, expected SHA-256, asset size)
     - Integrity verification (`VerifyAppImageFile`: non-zero size, ELF magic `\x7FELF`, case-insensitive SHA-256 match)
     - Atomic replacement (`ApplyAppImageUpdate`: `chmod 0755` + `fpRename` over `$APPIMAGE` from sibling `.new` file)
     - Background download thread (`TAppImageUpdateThread`) with progress callbacks and cancel support
     - Integration helpers (`InstallDesktopIntegration`, `CreateSteamShortcutForAppImage`, `ShutdownSteamAndWait`)
   - *Rationale*: Keeps `overlayunit.pas` thin and makes core logic directly unit-testable in `tests/logic/logic_test_cases.pas`.

3. **Stable copy path (`~/Applications/Goverlay.AppImage`)**
   - *Choice*: Copy (do not move) `$APPIMAGE` to `~/Applications/Goverlay.AppImage` during first-launch Desktop Integration, then write the `.desktop` entry and Steam shortcut referencing that fixed path.
   - *Rationale*: Steam computes the non-Steam shortcut AppID (used to name `grid/` artwork files) from the target executable path. Keeping the path fixed and preserving it during in-place self-updates guarantees Gaming Mode artwork and shortcuts never break across versions. Copying instead of moving ensures the user's downloaded file is never lost if copying fails.

4. **Same-directory staging for atomic swap**
   - *Choice*: Stage downloads at `<APPIMAGE>.new` in the exact same directory as `$APPIMAGE`.
   - *Rationale*: POSIX `rename(2)` is atomic only within the same filesystem; staging in `/tmp` would risk `EXDEV` cross-device failures.

5. **Gear Lever & existing integration detection**
   - *Choice*: Before showing the first-launch prompt, scan `~/.local/share/applications/*.desktop` for any `Exec=` line referencing the current `$APPIMAGE` path (or its basename under known Gear Lever directories) and skip the prompt if already integrated.
   - *Rationale*: Avoids nagging users who already manage Goverlay through Gear Lever or an existing desktop entry.

6. **Running Steam handling via optional `steam -shutdown`**
   - *Choice*: When the user checks Steam Gaming Mode Shortcut and `IsProcessRunningPure('steam')` is true, prompt to either run `steam -shutdown` (polling for exit up to 15 seconds before invoking `goverlay-steam-shortcut.py`) or skip Steam integration for now.
   - *Rationale*: Steam Desktop Mode on Steam Deck runs Steam by default; forcing a hard failure without offering a clean shutdown creates unnecessary friction.

## Risks / Trade-offs

- **[Download interruption or corrupt artifact]** → Mitigation: Always download to `<APPIMAGE>.new`, verify non-zero size + ELF magic + SHA-256 before `rename`, and delete `.new` on error or cancel.
- **[`.sha256` sidecar missing on older releases]** → Mitigation: Fall back to GitHub Releases API asset `digest` (`sha256:<hex>`). If neither is available, abort with a clear message and offer to open the release page in the browser.
- **[`steam -shutdown` hangs past timeout]** → Mitigation: Cap wait at 15 seconds; if Steam is still running, abort shortcut creation cleanly (leaving Desktop Integration intact) and tell the user to run *Create Steam Shortcut* later.
- **[Missing `python3` or helper script]** → Mitigation: Keep Desktop Integration successful and report the Steam shortcut skip clearly.
- **[No relaunch if user clicks update repeatedly]** → Mitigation: After swap, show a modal prompt offering "Restart now" (spawning `$APPIMAGE` detached and calling `Application.Terminate`).
- **[`goverlay.conf` path consistency]** → Mitigation: Store `[AppImage] IntegrationPromptDismissed=true` using the existing `goverlay.conf` path helper so it stays consistent with `[Modules]`.
