# Design

## Context

See `proposal.md` for motivation. Today `TGameHubHelper.StartHeroLoadForGame(AAppId, ACover)` in `game_hub.pas` only checks Steam's local cache, `~/.cache/goverlay/heroes/<AppId>.jpg`, and Steam CDN `library_hero.jpg` when `AAppId <> ''`. Non-Steam games pass an empty `AAppId` and always render `CreateBlurredCoverHero(ACover)`.

Meanwhile `games_tab.pas` already knows how to locate Heroic metadata JSON files (`legendary_library.json`, `gog_library.json`, `nile_library.json`, `sideload_apps/library.json`), Faugus/Lutris config dirs (native and Flatpak), and performs validated Steam Store AppID matching via `SearchSteamStoreGame`.

## Goals / Non-Goals

**Goals:**
- Resolve widescreen hero artwork locally and instantaneously for Heroic, Faugus, Lutris, Steam shortcuts, and local games.
- Fall back asynchronously to Heroic's artwork URL or validated Steam Store `library_hero.jpg` and persist valid results in `~/.cache/goverlay/heroes/`.
- Keep the existing `FHeroLoadGen` stale-download guard and `GOVERLAY_TEST=1` network bypass.

**Non-Goals:**
- Adding a manual "Set custom hero" UI picker (can be a separate follow-up change).
- Changing how portrait covers are discovered or rendered in the Library grid.
- Adding new external runtime dependencies beyond `curl` (already used by `THeroDownloadThread`).

## Architecture & Flow

```text
ShowGameHub -> StartHeroLoadForGame(AAppId, AGameName, AGamePath, ACover)
  |
  +--> [1] Goverlay hero cache: ~/.cache/goverlay/heroes/<key>.{png,jpg,jpeg,webp}
  |        (key = AAppId for Steam, SanitizeFileName(AGameName) for non-Steam)
  |
  +--> [2] Local launcher / folder hero:
  |        * Steam native: library_hero.jpg in Steam librarycache
  |        * Steam shortcut: userdata/<uid>/config/grid/<shortcut_id>_hero.{png,jpg}
  |        * Heroic: images-cache/<sha256(art_background | art_cover)>
  |        * Faugus: banners/<id|slug|name>.{png,jpg,jpeg,webp}
  |        * Lutris: banners/<slug|name>.{png,jpg,jpeg,webp}
  |        * Game folder: hero.* / banner.* / background.*
  |        --> LoadBitmapFromFile & repaint immediately (no network)
  |
  +--> [3] Immediate blurred cover (CreateBlurredCoverHero)
           |
           v  (THeroDownloadThread async, skipped if GOVERLAY_TEST=1)
           * If AAppId <> '': Steam CDN library_hero.jpg
           * Else if Heroic remote URL present: download ARemoteUrl
           * Else: SearchSteamStoreGame(AGameName) -> Steam CDN library_hero.jpg
           * Validate size > 2048 bytes -> atomic rename from .tmp -> cache
           * Synchronize(HeroDownloadFinished) guarded by FHeroLoadGen
```

## Decisions

1. **Local-first cascade with async remote fallback**
   - *Rationale*: Heroic already caches downloaded artwork under `images-cache/<sha256(url)>`, and Faugus/Lutris store banners locally. Checking disk first gives instant display and offline support; remote fallback fills gaps for local games or uncached Heroic entries.
   - *Alternative rejected*: Local-only lookup would leave local folders and uncached games permanently stuck on blurred covers.

2. **Heroic SHA-256 `images-cache` lookup**
   - *Rationale*: Heroic hashes the exact `art_background` or `art_cover` URL with SHA-256 (lowercase hex) to name files in `images-cache/` (no extension). Prefer `art_background` over `art_cover` when both exist, since `art_background` is the true hero banner. If neither is cached locally, pass the preferred URL to `THeroDownloadThread`.

3. **Shared pure helpers for testability**
   - *Rationale*: Extracting `ResolveNonSteamLocalHero` and `FindHeroicHeroInfo` (returning local cache path and optional remote URL) lets `tests/logic/logic_test_cases.pas` verify Heroic hashing, Faugus/Lutris banners, and game-folder matching deterministically under an isolated `HOME` without launching Qt or touching the network.

4. **Atomic disk cache with minimum size check**
   - *Rationale*: Matches existing `THeroDownloadThread` and `nonsteam-game-covers` rules (`curl -fsSL --max-time 8 -o <tmp>`, reject `<= 2048` bytes, rename atomically to final cache path).

## Risks / Trade-offs

- **Risk**: `images-cache/<sha256>` files have no extension. → **Mitigation**: `LoadBitmapFromFile` / `LoadPictureByMagic` inspects file magic bytes rather than extension; verify `LoadBitmapFromFile` handles extensionless JPEG/PNG/WebP files.
- **Risk**: Steam Store search may return an unrelated game for obscure titles. → **Mitigation**: Reuse `SearchSteamStoreGame`, which already enforces sequel and edition validation from `nonsteam-game-covers`.
- **Risk**: Slow DNS/network on Hub open. → **Mitigation**: All network calls run strictly in `THeroDownloadThread` after the blurred cover is already rendered, with `--max-time 8` and `FHeroLoadGen` cancellation on game switch.
