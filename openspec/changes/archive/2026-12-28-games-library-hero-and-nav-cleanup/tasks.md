# Tasks

## 1. Remove Sidebar Toggle Buttons & Add Passive Status Dots

- [x] 1.1 Grep all `.pas` and `.lfm` files for `FNavToolBtns`, `FNavToolImgListSmall`, `BuildNavToolToggles`, `BuildSmallToggleImages`, `NavToolToggleClick`, and `UpdateNavToolToggleVisibility` to inventory every caller before removal.
- [x] 1.2 In `sidebar_nav.pas` and `overlayunit.pas`, remove the clickable toggle buttons (`FNavToolBtns[0..3]`), `FNavToolImgListSmall`, and their builder/click/visibility routines, and verify no dangling references remain.
- [x] 1.3 In `sidebar_nav.pas`, add passive `TShape` circle status dots (`FNavStatusDots[0..3]`) on nav items 1..4 (`MangoHud`, `Post processing`, `Upscalers`, `Tweaks`) synced from `FNavToolEnabled[0..3]` (including `GOVERLAY_VKNEMU` for Upscalers and `GOVERLAY_VKSUMI` for Post processing) and positioned properly in both expanded and collapsed modes during `ApplyNavWidth`.
- [x] 1.4 In `sidebar_nav.pas`, remove category-level `SetControlTreeEnabled(..., False)` calls and `SetSaveBtnEnabled(AEnabled)` lockout from `ApplyToolEnabledState` while preserving intra-tab dependency rules (OptiScaler `None`, NVIDIA/Mesa, `dlssenablerToggleBtn`), and verify tool tabs remain editable when disabled.
- [x] 1.5 Verify saving edits inside disabled MangoHud, vkBasalt, vkSumi, OptiScaler, and Frame Interpolation tabs persists config values without flipping `GOVERLAY_*=0` back to `1`.

## 2. Contextual Sidebar Item 0 (`Library` <-> `Game Hub`)

- [x] 2.1 In `sidebar_nav.pas`, add `UpdateGamesNavItemCaption` to set sidebar item 0 caption and tooltip to `Game Hub` when `(FActiveGameName <> '') and (FNavActive > 0)`, and to `Library` otherwise.
- [x] 2.2 In `overlayunit.pas` (`gamesLabelClick`), route clicks on item 0 to `TGameHubHelper(FGameHubHelper).ShowGameHub(nil)` without clearing `FActiveGameName` when `(FActiveGameName <> '') and (FNavActive > 0)`, and keep the existing exit-game-mode + return-to-Library path when already in the Game Profile Hub or Global mode.
- [x] 2.3 Call `UpdateGamesNavItemCaption` from `SetNavActive`, `ShowGameHub`, `ShowGlobalHub`, and `GlobalLogoClick` so the caption stays synchronized across all transitions (including bottom-thumbnail clicks and the Hub's `Back to Library` button).
- [x] 2.4 Verify the navigation cycle: Library (`Library`) -> Card -> Game Hub (`Library`) -> Upscalers (`Game Hub`) -> click `Game Hub` -> Game Hub (`Library`, same game active) -> click `Library` -> Library grid (no card rebuild).

## 3. Games Library Hero Banner & Dynamic Filter Pills

- [x] 3.1 In `games_tab.pas`, add a compact hero banner (`FLibraryHeroPaintBox`, ~150px height) at the top of `FGamesPanel` inside `FGamesScrollBox` loading `data/steam_grid/hero.png` and compositing a theme-aware gradient overlay cached by `(W, H, CurrentTheme)` (reusing the gradient approach from `game_hub.pas`).
- [x] 3.2 Add the `Games Library` title and dynamic subtitle (`<total> games - <customized> customized`) over the hero banner, keeping the right-side hero artwork unobstructed (no top `+ Add Folder` / `Refresh` buttons).
- [x] 3.3 Add `TGameLibraryFilter = (glfAll, glfSteam, glfHeroic, glfFaugus, glfLocal, glfCustomized)` and a horizontal filter bar (`FFilterBarPanel`) directly below the hero with dynamic pills (`All` always visible; `Steam` grouping `gsSteam` + `gsSteamShortcut`, `Heroic`, `Faugus`, `Local`, and `Customized` shown only when count > 0).
- [x] 3.4 Store source/customized flags cleanly on each cached card (or parallel metadata), implement `ApplyLibraryFilter` to toggle `Card.Visible` in-place, fall back to `glfAll` if the active pill becomes empty after refresh/profile revert, and update `ReflowGamesGrid` to lay out only visible cards below the hero + filter bar without destroying or rescanning cards.
- [x] 3.5 Verify hero artwork, counts, and filter pill visibility update correctly in both light and dark themes, on window resize/narrow widths, after `Refresh`, and after promoting/reverting a game profile in the Hub.

## 4. Build & Integration Verification

- [x] 4.1 Build Goverlay (`lazbuild` / project build command) with zero errors and confirm no new warnings related to removed sidebar toggle fields or library hero compositing.
- [x] 4.2 Run a manual/UI sanity check covering Library hero + dynamic filter pills, in-place filtering speed, passive sidebar dots in expanded/collapsed modes, editing a disabled tool tab without re-enabling it, and `Library` <-> `Game Hub` round-trip navigation.

## Workflow follow-up

- After implementation and verification complete, archive the change with `/openspec-archive-change`.
