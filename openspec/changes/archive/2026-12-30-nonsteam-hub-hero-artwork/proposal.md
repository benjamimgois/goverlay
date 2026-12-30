# Proposal

## Why

Games imported from non-Steam launchers (Heroic, Faugus, Lutris, Steam shortcuts, and local folders) currently display only a zoomed, blurred copy of their portrait cover inside the Game Profile Hub because `TGameHubHelper.StartHeroLoadForGame` only resolves hero artwork when a native Steam `AppID` is present. Importing widescreen hero artwork from local launcher caches first — with an async remote fallback and disk cache — gives non-Steam games parity with native Steam games while keeping Hub opening instant and offline-safe.

## What Changes

- Extend hero artwork resolution in the Game Profile Hub to support non-Steam games using a local-first cascade:
  - Goverlay's own hero disk cache (`~/.cache/goverlay/heroes/<sanitized_key>.*`).
  - Local launcher artwork: Heroic (`images-cache/<sha256(art_background|art_cover)>` resolved from `legendary_library.json`, `gog_library.json`, `nile_library.json`, and `sideload_apps/library.json`), Faugus (`banners/`), Lutris (`banners/`), Steam non-Steam shortcut custom grids (`userdata/<uid>/config/grid/<shortcut_id>_hero.*`), and game-folder files (`hero.*`, `banner.*`, `background.*`).
- When no local hero is found, show the zoomed blurred cover immediately while asynchronously downloading in `THeroDownloadThread` (guarded by `FHeroLoadGen` and bypassed when `GOVERLAY_TEST=1`):
  - First try Heroic's `art_background` / `art_cover` URL when present.
  - Otherwise run validated Steam Store matching (`SearchSteamStoreGame`) and fetch `library_hero.jpg` from Steam CDN.
  - Cache valid downloads (`> 2048` bytes) atomically in `~/.cache/goverlay/heroes/` and discard corrupt/truncated temporary files.

## Capabilities

### New Capabilities

_(none)_

### Modified Capabilities

- `game-profile-hub`: Update the `Hero Banner Artwork Resolution and Fallback` requirement to cover local launcher hero resolution and asynchronous remote fallback with disk caching for non-Steam games, preserving Global bundled artwork, native Steam `library_hero.jpg`, stale-download protection (`FHeroLoadGen`), and blurred-cover fallback.

## Impact

- `game_hub.pas`: extend `StartHeroLoadForGame`, `THeroDownloadThread`, and `ShowGameHub` call sites; add local hero resolution and disk caching helpers.
- `games_tab.pas`: share/expose existing Heroic JSON lookup and validated `SearchSteamStoreGame` helpers as needed without duplicating logic.
- `tests/logic/logic_test_cases.pas`: add unit tests for Heroic SHA-256 `images-cache` lookup, Faugus/Lutris/game-folder hero resolution, and cache key/validation rules.
