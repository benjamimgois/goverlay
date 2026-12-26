# Proposal

## Why

Goverlay is transitioning to make the AppImage the primary distribution for immutable and gaming-focused Linux distributions (such as SteamOS, Steam Deck, and Bazzite) so users receive full native capabilities without Flatpak sandbox limitations. Today, clicking the update button only opens the GitHub Releases page in a browser, and running a downloaded AppImage requires manual desktop menu and Steam Gaming Mode integration.

## What Changes

- Add in-app **AppImage self-update via direct HTTP download**: when running from a writable `$APPIMAGE` path, clicking the update button downloads the matching `goverlay-<version>-<arch>.AppImage` release asset and its SHA-256 checksum from GitHub Releases, displays download progress with cancellation, validates integrity (SHA-256, ELF magic header, non-empty size), performs an atomic in-place swap preserving `$APPIMAGE`, and offers to restart Goverlay.
- Publish `.sha256` checksum sidecar files alongside `*.AppImage` assets in `.github/workflows/release.yml` (and accept the GitHub Releases API `digest` field as an alternative source).
- Add **AppImage first-launch Desktop & Steam Gaming Mode integration**: when running as an AppImage outside `~/Applications` (and not already integrated, managed by Gear Lever, or previously dismissed in `goverlay.conf`), prompt the user to:
  - Copy the AppImage to the stable path `~/Applications/Goverlay.AppImage`, make it executable, and install the `.desktop` entry and icon under `~/.local/share/applications/` and `~/.local/share/icons/hicolor/512x512/apps/`.
  - Create a non-Steam shortcut **with Steam Deck Gaming Mode artwork** (`data/steam_grid` and `data/icons/512x512/goverlay.png`) by reusing `assets/goverlay-steam-shortcut.py` targeting `~/Applications/Goverlay.AppImage`. If Steam is running, offer to shut it down cleanly (`steam -shutdown`) before writing the shortcut or defer to *Create Steam Shortcut* later.

## Non-goals

- Removing Flatpak manifests, CI jobs, or `IsRunningInFlatpak` code paths (explicitly deferred to a separate OpenSpec change).
- Embedding a `zsync`/delta-update client inside Goverlay (direct HTTP download was chosen; existing `.zsync` files remain published for external tools such as Gear Lever).
- Implementing self-update for native distro packages (`.deb`, `.rpm`, Arch/AUR) or read-only system-installed AppImages (these fall back to opening the GitHub Release URL).

## Capabilities

### New Capabilities

- `appimage-self-update`: In-app direct download, checksum verification, atomic replacement, and restart workflow for writable AppImage installations, plus `.sha256` release artifact publication.
- `appimage-desktop-steam-integration`: First-launch prompt and helpers to install an AppImage to a stable path (`~/Applications/Goverlay.AppImage`), register desktop menu metadata, and add a Steam shortcut with Gaming Mode artwork.

### Modified Capabilities

<!-- None. Existing `appimage-delta-updates` requirements for `.zsync` UPINFO metadata remain unchanged. -->

## Impact

- New dedicated unit `appimage_manager.pas` encapsulating AppImage detection, self-update download/verify/swap, and desktop/Steam integration.
- Minor wiring updates in `overlayunit.pas` (`gupdateBitBtnClick`, first-launch hook, reuse of `assets/goverlay-steam-shortcut.py`).
- Release CI update in `.github/workflows/release.yml` to generate and upload `*.AppImage.sha256`.
- Persistent preference under `[AppImage]` in `goverlay.conf`.
- Unit tests in `tests/logic/logic_test_cases.pas`.
