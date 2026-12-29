# Design

## Context

See `proposal.md` for motivation and scope. Currently:
- `games_tab.pas` manages discovered game cards in `FForm.FCardPanels` (with parallel `FCardSources` and `FCardNames`), lays them out in `ReflowGamesGrid`, and animates clicked cards into the sidebar thumbnail slot via `StartCardFlyAnimation`.
- `overlayunit.pas` draws the sidebar thumbnail (`goverlayPaintBoxPaint`): `FGameThumbBmp` when a game is active, or `FGlobalThumbPng` + `"Global config"` label when `FNavActive > 0` in Global mode.
- `sidebar_nav.pas` (`UpdateGamesNavItemCaption`) currently switches item 0 between `Game Hub` (when `FActiveGameName <> ''` and `FNavActive > 0`) and `Library` otherwise.
- `overlayunit.pas` (`gamesLabelClick`) currently routes `FNavActive > 0` to `ShowGameHub` only when `FActiveGameName <> ''`.

## Goals / Non-Goals

**Goals:**
- Keep `FGlobalCardPanel` completely separate from `FForm.FCardPanels` so game discovery, refresh, badge updates, and counts never treat the Global card as a game.
- Reuse the existing cover processing (`DrawCoverAspectFill`, `ProcessCoverBitmap`), hover brightness animation, and `StartCardFlyAnimation` so the Global card feels native to the Library.
- Make sidebar item 0 routing symmetric between `Game Hub` and `Global Hub`.

**Non-Goals:**
- Adding Global profile toggling directly inside the Library card (toggles remain inside the Global Profile Hub).
- Removing the top-left Goverlay logo shortcut.
- Showing the Global card under launcher or `Customized` filters.

## Decisions

### 1. Dedicated `FGlobalCardPanel` Separate from `FCardPanels` (`games_tab.pas`)
- Create `FGlobalCardPanel: TPanel` (plus `FGlobalCardImg: TImage` and `FGlobalCardBmp: TBitmap`) in `InitGamesTab` / `CreateGlobalCard`, parented to `FGamesPanel`.
- Because it is NOT stored in `FCardPanels`, `FCardSources`, or `FCardNames`:
  - `RefreshGameCards` frees/clears only game cards and preserves `FGlobalCardPanel`.
  - `UpdateLibraryHeaderAndFilters` counts remain exact (`14 games`, not `15`).
  - `UpdateGameCardBadge` and `FActiveFilter` matching never accidentally inspect or alter it.
- In `ApplyLibraryFilter` and `ReflowGamesGrid`:
  - Set `FGlobalCardPanel.Visible := (FActiveFilter = glfAll)`.
  - When visible, position `FGlobalCardPanel` at grid slot `0` (`CardCount := 1`), so all game cards flow starting at slot `1`.
  - Even when `FCardPanels.Count = 0` (`NoGamesLabel`), `FGlobalCardPanel` remains visible at slot `0`.

### 2. Visual Presentation & Minimal Interaction (`games_tab.pas`)
- Load `data/steam_grid/cover.png` (fallback `data/goverlay_logo.png`) via `TPicture`, scale/crop with `DrawCoverAspectFill` + `ProcessCoverBitmap`, and draw a subtle bottom label (`Global Config`) and top-left Goverlay icon badge so it visually matches the game cards while clearly reading as the Global profile.
- Draw a subtle accent border or pill tag on the card panel (or paint inside the bitmap) to distinguish it from regular game covers.
- Do NOT attach `CreateActionPanel` (`⋮` button) or the full `FGameCardMenu` popup. Optionally attach a tiny 1-item popup menu (`Open config folder`) or leave right-click as a no-op.

### 3. Global Card Fly Animation (`games_tab.pas`, `overlayunit.pas`)
- In `GlobalCardClick(Sender: TObject)`:
  - Capture `StartRect` before `ShowGlobalHub` hides `FGamesScrollBox`.
  - Ensure `FActiveGameName` is cleared (reusing `GlobalLogoClick` or calling `ShowGlobalHub`), then run `StartCardFlyAnimationWithBmp(StartRect, FGlobalCardBmp, ToRect)` (generalizing the existing `StartCardFlyAnimation` slightly to accept an optional bitmap and target rect).
  - Target rect in Global mode uses `GetGlobalThumbRect` (matching `goverlayPaintBoxPaint`'s Global icon slot) or falls back cleanly to `GetGameThumbRect` if `FGlobalThumbPng` isn't loaded.

### 4. Symmetric Sidebar Item 0 (`sidebar_nav.pas`, `overlayunit.pas`)
- `UpdateGamesNavItemCaption`:
  - If `FForm.FNavActive > 0`:
    - If `FForm.FActiveGameName <> ''`: `'Game Hub'`, hint `'Return to ' + FActiveGameName + ' Profile Hub'`.
    - Else: `'Global Hub'`, hint `'Return to Global Profile Hub'`.
  - Else: `'Library'`, hint `'Games Library'`.
- `gamesLabelClick`:
  - If `(FNavActive > 0) and Assigned(FGameHubHelper)`:
    - Hide tool tabs, switch to `gamesTabSheet`, call `SetNavActive(0)` (resets caption to `'Library'`), hide notification/command bars, call `UpdateGameProfileStatusUI`.
    - If `FActiveGameName <> ''` -> `TGameHubHelper(FGameHubHelper).ShowGameHub(nil)`
    - Else -> `TGameHubHelper(FGameHubHelper).ShowGlobalHub`
    - `Exit`.
  - Else -> existing return-to-Library path (exiting game mode if active).

## Risks / Trade-offs

- **Risk**: `goverlayPaintBoxPaint` only draws `FGlobalThumbPng` when `FNavActive > 0` -> **Mitigation**: Flying the Global card into the Global thumb slot and snapping smoothly onto `ShowGlobalHub` (where the Global Hub hero already displays Goverlay's cover/hero) works cleanly; keep `FGameThumbFlying` / `FFlyActive` mutually exclusive with `goverlayPaintBoxPaint` so nothing double-draws.
- **Risk**: Empty-library `NoGamesLabel` could overlap `FGlobalCardPanel` at slot `0` -> **Mitigation**: Offset `NoGamesLabel` below the first row when `FGlobalCardPanel` is visible.
