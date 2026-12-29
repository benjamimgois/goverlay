# Tasks

## 1. Symmetric Contextual Sidebar Item 0 (`Library` <-> `Global Hub` / `Game Hub`)

- [x] 1.1 In `sidebar_nav.pas` (`UpdateGamesNavItemCaption`), display `Global Hub` (with tooltip `'Return to Global Profile Hub'`) when `(FNavActive > 0) and (FActiveGameName = '')`, `Game Hub` when `(FNavActive > 0) and (FActiveGameName <> '')`, and `Library` when `FNavActive = 0`.
- [x] 1.2 In `overlayunit.pas` (`gamesLabelClick`), extend the `FNavActive > 0` early-return branch so Global mode clicks route to `TGameHubHelper(FGameHubHelper).ShowGlobalHub` while Game mode clicks continue routing to `ShowGameHub(nil)`, both resetting item 0 caption back to `Library`.
- [x] 1.3 Verify the symmetric cycle: Library (`Library`) -> Global tool tab (`Global Hub`) -> click `Global Hub` -> Global Hub (`Library`) -> click `Library` -> Library grid, and the same flow with a game (`Game Hub`).

## 2. Pinned Global Profile Card in Games Library

- [x] 2.1 In `games_tab.pas`, add dedicated `FGlobalCardPanel`, `FGlobalCardImg`, and `FGlobalCardBmp` fields kept separate from `FForm.FCardPanels` / `FCardSources` / `FCardNames`, and build the card in `InitGamesTab` using `data/steam_grid/cover.png` (fallback `data/goverlay_logo.png`) loaded via `TPicture` and processed with `DrawCoverAspectFill` + `ProcessCoverBitmap`.
- [x] 2.2 Style the `Global` card with a subtle top-left Goverlay icon badge, bottom `Global Config` label, and hover feedback matching regular cards, without any game-specific `⋮` action button or game-only popup menu items (optional single `Open config folder` action on right-click).
- [x] 2.3 Update `ApplyLibraryFilter`, `ReflowGamesGrid`, and `StartChunkedCardBuild` / `CreateSingleGameCard` so `FGlobalCardPanel` is visible in slot #1 whenever `FActiveFilter = glfAll` (including when 0 games are discovered, shifting `NoGamesLabel` below row 1), hidden for launcher/`Customized` filters, excluded from all counts, and preserved across `RefreshGameCards`.
- [x] 2.4 Wire `GlobalCardClick` to open the Global Profile Hub (`GlobalLogoClick` / `ShowGlobalHub`) and animate the card smoothly into the sidebar Global thumbnail slot by generalizing `StartCardFlyAnimation`.

## 3. Build & Verification

- [x] 3.1 Build Goverlay (`lazbuild goverlay.lpi --bm=Release --ws=qt6`) with zero errors and confirm no new warnings in touched units.
- [x] 3.2 Confirm `openspec validate "library-global-card-and-hub-nav"` passes and manually verify slot #1 placement, filter visibility (`All` vs `Steam`/`Customized`), excluded counts, fly animation, and `Library` <-> `Global Hub` / `Game Hub` navigation.

## Workflow follow-up

- After implementation and verification complete, archive the change with `/openspec-archive-change`.
