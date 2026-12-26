# Design

## Context

See [proposal.md](proposal.md) for motivation and scope.

Inventory of Flatpak-related items in the repository:
- **CI / Workflows**: `.github/workflows/flatpak-release.yml`, `build-flatpak` jobs and `stable-flatpak-*` / `*.flatpak` upload references in `.github/workflows/appimage.yml` and `.github/workflows/release.yml`.
- **Packaging files**: `flatpak/` (`io.github.benjamimgois.goverlay.yml`, `io.github.benjamimgois.goverlay.nightly.yml`, `build-flatpak.sh`, `build-workaround.sh`, `exceptions.json`), `data/goverlay.sh.flatpak`, and root `path_fix.patch` (referenced only by the Flatpak manifests).
- **Pascal units with Goverlay-in-Flatpak checks**: `optiscaler_update.pas` (13), `systemdetector.pas` (11), `overlayunit.pas` (10), `home_tab.pas` (6), `games_tab.pas` (6), `lossless_scaling_tab.pas` (5), `goverlay_system.pas` (4), `bgmod_resources.pas` (3), `apputils.pas` (3), `protontricksunit.pas` (2), `configmanager.pas` (1), `optiscaler_tab.pas` (1), `overlay_utils.pas` (1), `pascube_src/src/UnitPasCubeScreen.pas` (1), plus unused Flatpak-only resource strings in `goverlay_strings.pas`.
- **Tests**: Goverlay-in-Flatpak test cases in `tests/logic/logic_test_cases.pas` (12 matches) and `tests/gui/gui_test_cases.pas` (2 matches).
- **Documentation**: Flathub badge, Flatpak installation section, and Heroic Flatpak wrapper permissions section in `README.md`.

## Goals / Non-Goals

**Goals:**
- Completely remove Goverlay Flatpak packaging, CI jobs, manifests, and dead `IsRunningInFlatpak` code paths.
- Keep 100% of third-party Flatpak **game and launcher** support intact.
- Provide a clean migration path for existing Flathub users via `flathub.json` EOL and `README.md`.

**Non-Goals:**
- Removing Steam/Heroic/Lutris/Faugus Flatpak discovery (`games_tab.pas`, `game_discovery.pas`).
- Removing `mangohud-global-flatpak-isolation` Steam Flatpak config mirroring or `TMangoHudFlatpakIsolationTests`.
- Removing `data/io.github.benjamimgois.goverlay.metainfo.xml` (AppStream metadata validated by `make tests` and packaged in `.deb`/`.rpm`).
- Removing `data/fgmod/fgmod-uninstaller.sh` legacy cleanup paths for old Flatpak installs.

## Decisions

1. **Single-change removal (`remove-flatpak-packaging`)**
   - *Choice*: Remove CI, packaging files, docs, dead Pascal branches, and Flatpak-only specs together in one atomic change.
   - *Rationale*: Keeps the repository consistent so no orphaned helpers (`IsRunningInFlatpak`, `GOVERLAY_PKG_FLATPAK`, `path_fix.patch`) linger after the manifests and CI are gone.

2. **Strict boundary between "Goverlay as Flatpak" and "Flatpak games/launchers"**
   - *Choice*: Audit every hit of `flatpak` before deletion; remove only checks for Goverlay itself running inside a sandbox (`IsRunningInFlatpak`, `GOVERLAY_PKG_FLATPAK`, `FLATPAK_ID`, `/app/lib/extensions/vulkan/...`).
   - *Rationale*: Users on SteamOS and desktop Linux still install Steam, Heroic, Lutris, and Faugus via Flatpak; Goverlay must keep detecting and configuring those games.

3. **Keep `data/io.github.benjamimgois.goverlay.metainfo.xml`**
   - *Choice*: Retain the AppStream metainfo file in `data/`.
   - *Rationale*: Used by native Linux packages and validated by `make tests` (`appstreamcli validate --pedantic`).

4. **External Flathub End-of-Life (EOL) migration**
   - *Choice*: Open a PR on `flathub/io.github.benjamimgois.goverlay` (and `beta` branch if present) adding `flathub.json` at repo root:
     ```json
     {
       "end-of-life": "The Flatpak version of Goverlay is discontinued due to sandbox limitations. Please switch to the official AppImage (with built-in auto-update and SteamOS/Desktop integration) or native packages: https://github.com/benjamimgois/goverlay/releases"
     }
     ```
   - *Rationale*: Flathub's `Vorarbeiter` backend automatically stops builds, delists the app from Discover/Flathub, and shows the migration message to existing users on `flatpak update`.

5. **User data migration guidance in `README.md`**
   - *Choice*: Note that shared tool configs (`~/.config/MangoHud`, `vkBasalt`, `vkSumi`, `lsfg-vk`) are already visible to the AppImage automatically, and provide a short copy command for per-game profiles from `~/.var/app/io.github.benjamimgois.goverlay/data/goverlay/` to `~/.local/share/goverlay/`.

## Risks / Trade-offs

- **[Accidentally deleting Steam/Heroic Flatpak launcher code]** → Mitigation: Delete only Goverlay-sandbox symbols (`IsRunningInFlatpak`, `GOVERLAY_PKG_FLATPAK`, `FLATPAK_ID`, `ReadFlatpakExtensionVersion`, `flatpak-spawn`), and keep `TMangoHudFlatpakIsolationTests` passing.
- **[Breaking `pascube` build]** → Mitigation: Rebuild `pascube` alongside `goverlay` after cleaning `pascube_src/src/UnitPasCubeScreen.pas`.
- **[Breaking `make tests`]** → Mitigation: Keep `data/io.github.benjamimgois.goverlay.metainfo.xml` and run `make tests` (`appstreamcli validate --pedantic` + `desktop-file-validate`) before archiving.
