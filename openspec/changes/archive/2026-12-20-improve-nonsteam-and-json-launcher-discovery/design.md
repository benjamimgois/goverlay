# Design

## Context

See `proposal.md` for motivation. Currently in `games_tab.pas`:
- `TGameKind` only distinguishes `(gkSteam, gkNonSteam)`.
- `DiscoverNonSteamGames` blindly treats every directory in `nonsteam_folders.txt` as a parent library and turns every immediate subdirectory (not in the 7-entry `SKIP_NAMES` list) into a game tile without checking for executables.
- `LoadSteamGames` assigns `iconsImageList[38]` to every `gkNonSteam` card without a tooltip.
- Heroic JSON paths are already referenced in `ResolveNonSteamLocalCover`, but neither Heroic nor Faugus Launcher is used for game discovery.

## Goals / Non-Goals

**Goals:**
- Pure, unit-testable discovery and classification helpers (executable presence, native Linux vs Windows detection, Heroic/Faugus JSON parsing, path deduplication).
- Zero new external dependencies (uses `fpjson`/`jsonparser` and POSIX `fpStat` + 4-byte ELF magic header check `\x7FELF`).
- Preserve full backwards compatibility with existing `nonsteam_folders.txt` entries and Steam discovery.

**Non-Goals:**
- SQLite-based launchers (Lutris `pga.db`, itch.io `butler.db`).
- Adding a new Standalone/Terminal tab to `FinishDialog`.

## Decisions

1. **Extend `TGameDiscoveryItem` with `Source: TGameSource`, `IsNativeLinux: Boolean`, and `CoverPath: string`**
   - `TGameSource = (gsSteam, gsHeroic, gsFaugus, gsLocal)`.
   - Keeps `Kind: TGameKind` (`gkSteam` vs `gkNonSteam`) intact so existing downstream code checking `Kind = gkSteam` / `FActiveGameIsNonSteam` continues to work without regression.

2. **Executable & Platform Detection (`InspectGameFolder` / `IsElfExecutable`)**
   - Scans a candidate directory up to depth 2, skipping known non-game directories (`save`, `saves`, `movies`, `video`, `videos`, `docs`, `doc`, `ereg`, `redist`, `_commonredist`, `directx`, `vcredist`, `logs`, `cache`, `temp`, `tmp`, `crash`, `crashdumps`, `widescreen_patch`).
   - Recognizes:
     - Windows executables: `.exe` (excluding helper/uninstaller names such as `unins*`, `vcredist*`, `dxsetup*`, `crashhandler*`, `ereg*`).
     - Native Linux executables: `.AppImage`, `.x86_64`, `.x86`, `.sh` (launch scripts), or files with POSIX execute bit set whose first 4 bytes are `#127'ELF'`.
   - **Single-game vs Library detection for a `nonsteam_folders.txt` entry**:
     - If the folder itself has a game executable directly at depth 0 (root) — or has no subdirectories that contain game executables while containing an executable at depth 1 (e.g. `bin/game.exe`) — treat the folder itself as a single game card.
     - Otherwise, treat it as a library root and emit a card for each immediate subdirectory (or root `.AppImage`) that passes `InspectGameFolder` (contains a valid game executable).

3. **JSON Launcher Discovery Order & Deduplication**
   - Discovery order in `LoadSteamGames`:
     1. `DiscoverSteamGames`
     2. `DiscoverHeroicGames` (native `~/.config/heroic/` and Flatpak `~/.var/app/com.heroicgameslauncher.hgl/config/heroic/`)
        - `legendaryConfig/legendary/installed.json`: object keyed by `app_name`; reads `title`, `install_path`, `is_dlc`, `platform`.
        - `gog_store/installed.json`: `{ "installed": [...] }`; reads `appName`, `install_path`, `is_dlc`, `platform`, resolving `title` from `store_cache/gog_library.json` or folder basename.
        - `nile_config/nile/installed.json`: array of installed Amazon games; reads `id`, `path`, resolving `title` from `store_cache/nile_library.json` or folder basename.
        - `sideload_apps/library.json`: `{ "games": [...] }`; reads `title`, `folder_name` (or `ExtractFileDir(install.executable)`), `is_installed`, `install.platform`.
     3. `DiscoverFaugusGames` (native `~/.local/share/faugus-launcher/games.json`, legacy `~/.config/faugus-launcher/games.json`, and Flatpak `~/.var/app/io.github.Faugus.faugus-launcher/data/faugus-launcher/games.json` and `config/faugus-launcher/games.json`)
        - Top-level JSON array; reads `title`, `path`, `prefix`, `cover`, `hidden`. Resolves `SubPath` to `ExtractFileDir(path)` (or `path` if directory); skips hidden or missing paths.
     4. `DiscoverNonSteamGames` (manual `nonsteam_folders.txt`)
   - Deduplication: normalize paths via `ExcludeTrailingPathDelimiter(ExpandFileName(SubPath))`. Because Heroic and Faugus run before manual folders, launcher attribution wins over generic `gsLocal` when the same directory is discovered twice.

4. **Card Badges**
   - `gsSteam`: `assets/icons/steam-icon.png` (hint: `'Steam Game'`)
   - `gsHeroic`: `assets/icons/heroic-icon.png` (hint: `'Heroic Games Launcher'` or `'Heroic Games Launcher (Native Linux)'`)
   - `gsFaugus`: `assets/icons/faugus-icon.png` (hint: `'Faugus Launcher'`)
   - `gsLocal` + `IsNativeLinux = True`: `assets/icons/linux-badge.png` (hint: `'Native Linux Game'`)
   - `gsLocal` + `IsNativeLinux = False`: `iconsImageList[38]` (hint: `'Non-Steam Game (Wine/Proton)'`)

## Risks / Trade-offs

- **Risk**: Shallow executable scan on a huge folder with many files could slow down Games tab loading.
  → **Mitigation**: Cap scan depth at 2 and short-circuit as soon as a valid game executable is found in a candidate subfolder.
- **Risk**: Malformed or empty `games.json` in Faugus Launcher (a known upstream quirk) could throw a JSON parse exception.
  → **Mitigation**: Wrap every JSON file load/parse in `try..except` and silently skip corrupt/empty files.
