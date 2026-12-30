# Tasks

## 1. Local Hero Resolution Helpers

- [x] 1.1 Implement SHA-256 hex hashing helper and `FindHeroicHeroInfo` (reading `art_background` / `art_cover` from Heroic `legendary_library.json`, `gog_library.json`, `nile_library.json`, and `sideload_apps/library.json` and checking `images-cache/<sha256>`), plus unit tests in `tests/logic/logic_test_cases.pas` verifying hash resolution and preference for `art_background` over `art_cover`.
- [x] 1.2 Implement `ResolveNonSteamLocalHero` checking Goverlay's hero cache (`~/.cache/goverlay/heroes/<sanitized_key>.*`), Heroic `images-cache`, Faugus `banners/`, Lutris `banners/`, Steam shortcut custom grid `userdata/<uid>/config/grid/<shortcut_id>_hero.*`, and game-folder `hero.*`/`banner.*`/`background.*`, plus unit tests in `tests/logic/logic_test_cases.pas` under an isolated `HOME`.
- [x] 1.3 Ensure `LoadBitmapFromFile` in `game_hub.pas` loads extensionless image files (such as Heroic `images-cache/<sha256>`) using magic-byte detection, verified against a JPEG/PNG fixture without file extension.

## 2. Game Hub Hero Pipeline & Async Remote Fallback

- [x] 2.1 Extend `THeroDownloadThread` in `game_hub.pas` to accept optional `AGameName` and `ARemoteUrl` alongside `AAppId`, trying Heroic's URL first and then validated Steam Store matching (`SearchSteamStoreGame`) -> Steam CDN `library_hero.jpg`, validating downloads (`> 2048` bytes) with atomic rename from `.tmp`, and skipping network calls under `GOVERLAY_TEST=1`.
- [x] 2.2 Extend `TGameHubHelper.StartHeroLoadForGame` to accept `AGameName` and `AGamePath`, resolve local heroes immediately before showing `CreateBlurredCoverHero`, launch `THeroDownloadThread` when missing, and keep `FHeroLoadGen` stale-download protection; update `ShowGameHub` call sites in `game_hub.pas`.
- [x] 2.3 Verify `THeroDownloadThread` keeps cache free of corrupt/truncated files (`<= 2048` bytes) and `StartHeroLoadForGame` ignores stale callbacks when switching games.

## 3. Build & Verification

- [x] 3.1 Run `make goverlay bgmod` and verify 0 compilation errors.
- [x] 3.2 Run `lazbuild tests/logic/logic_tests.lpi --ws=qt6 && ./tests/logic/logic_tests --format=plain --all` and verify 0 failures and 0 errors (including the new hero resolution tests).
- [x] 3.3 Run `lazbuild tests/gui/gui_tests.lpi --ws=qt6` and verify 0 compilation errors.

## Workflow follow-up

- Archive the change via `/openspec-archive-change` once implemented and visually verified with a Heroic game (e.g., Brotato).
