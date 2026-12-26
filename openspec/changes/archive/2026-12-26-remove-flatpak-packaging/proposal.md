# Proposal

## Why

Maintaining Goverlay as a Flatpak requires extensive sandbox workarounds (`IsRunningInFlatpak`, read-only Steam mounts, blocked `flatpak-spawn`, KDE 6.11 runtime and Vulkan layer extensions) that create broken user expectations and recurring GitHub issues while adding 30–40 minutes to CI. With in-app AppImage self-update and Desktop/Steam Gaming Mode integration now implemented (`appimage-self-update-and-integration`), the official AppImage and native distro packages deliver a complete, consistent experience across Linux and SteamOS.

## What Changes

- **BREAKING** Discontinue Goverlay's Flatpak package distribution and remove Flatpak packaging manifests, helper scripts, and CI workflows (`flatpak/`, `.github/workflows/flatpak-release.yml`, Flatpak jobs/assets in `.github/workflows/appimage.yml` and `.github/workflows/release.yml`, `data/goverlay.sh.flatpak`, and `path_fix.patch`).
- Remove Goverlay-in-Flatpak runtime branches (`IsRunningInFlatpak`, `GOVERLAY_PKG_FLATPAK`, `FLATPAK_ID` checks, Flatpak extension version readers, and Flatpak-only UI hiding/dialogs) across the 14 Pascal units, unused Flatpak strings in `goverlay_strings.pas`, and Flatpak-only tests in `tests/logic/` and `tests/gui/`.
- Update `README.md` to remove Flathub badge and installation instructions, promote the official AppImage (with auto-update and SteamOS/Desktop integration), and add brief migration instructions for existing Flatpak users (`~/.var/app/io.github.benjamimgois.goverlay/data/goverlay/`).
- Document the external Flathub End-of-Life (EOL) step (`flathub.json` with `end-of-life` message in `flathub/io.github.benjamimgois.goverlay`) as a manual follow-up task.

## Non-goals

- Removing support for **third-party Flatpak games and launchers** (Steam Flatpak `com.valvesoftware.Steam`, Heroic/Lutris/Faugus Flatpak discovery, and `mangohud-global-flatpak-isolation` config mirroring remain preserved).
- Removing `data/io.github.benjamimgois.goverlay.metainfo.xml` (AppStream metadata used by native packages and `make tests`) or `data/fgmod/fgmod-uninstaller.sh` (legacy cleanup for users who previously installed the Flatpak).

## Capabilities

### New Capabilities

<!-- None -->

### Modified Capabilities

- `flatpak-auto-runtimes`: Remove all requirements for Flatpak Vulkan layer extension declarations, directory mapping, and version discovery.
- `flatpak-config-path-alignment`: Remove all requirements for Flatpak-specific config and data path redirection.
- `flatpak-runtime-alignment`: Remove all requirements for CI and local Flatpak runtime version alignment.
- `flatpak-steam-shortcuts`: Remove all requirements for read-only Steam manifest permissions and Flatpak shortcut guidance dialogs.

## Impact

- CI/Packaging: deletes `.github/workflows/flatpak-release.yml`, `flatpak/`, `data/goverlay.sh.flatpak`, `path_fix.patch`; trims `appimage.yml` and `release.yml`.
- Source code: simplifies 14 Pascal units and `goverlay_strings.pas`.
- Tests: removes Goverlay-in-Flatpak test cases while preserving `TMangoHudFlatpakIsolationTests`.
- Docs: updates `README.md` with AppImage-first guidance and Flatpak migration notes.
- External: manual EOL PR in `flathub/io.github.benjamimgois.goverlay`.
