# Design

## Context

See `proposal.md` for motivation and scope. Technically, Goverlay already has:
- A bundled hero image at `data/steam_grid/hero.png` and a theme-aware hero compositor inside `game_hub.pas` (`RebuildHeroComposite`).
- Cached game card panels (`FCardPanels`) inside `FGamesScrollBox` / `FGamesPanel` (`games_tab.pas`), where each card stores its game metadata and `TGameSource` (`gsSteam`, `gsSteamShortcut`, `gsHeroic`, `gsFaugus`, `gsLocal` from `game_discovery.pas:12`).
- Sidebar navigation built by `TSidebarNavHelper` (`sidebar_nav.pas`) with 5 items (`FNavItems[0..4]`) and 4 legacy clickable toggle buttons (`FNavToolBtns[0..3]`).
- `gamesLabelClick` (`overlayunit.pas:6296`), which unconditionally clears `FActiveGameName` and returns to Global/Library mode.

## Goals / Non-Goals

**Goals:**
- Give the Games Library a compact, theme-aware hero header with dynamic launcher/customized filter pills operating instantaneously on cached cards.
- Remove redundant clickable sidebar toggle buttons while keeping at-a-glance status via passive dots and leaving tool tabs editable.
- Make sidebar item 0 context-aware (`Game Hub` vs `Library`) so per-game navigation flows cleanly back to the Game Profile Hub before returning to the Library.

**Non-Goals:**
- Per-game dynamic hero preview inside the Library grid (the Library uses the static bundled Goverlay hero artwork; individual game heroes remain in `game_hub.pas`).
- Adding search input, view-mode switcher, or notifications drawer (explicitly out of scope for this change).
- Changing `bgmod.conf` keys, profile promotion semantics, or `game_discovery.pas` discovery sources.

## Decisions

### 1. Library Hero & Filter Bar Layout (`games_tab.pas`)
- Place a compact hero banner (`FLibraryHeroPaintBox`, height ~150px) and a horizontal filter bar (`FFilterBarPanel`, height ~40px) at the top of `FGamesPanel` inside `FGamesScrollBox`, above the card grid (`CARDS_TOP_OFFSET`), OR dock them above `FGamesScrollBox` so they remain accessible while scrolling.
  - **Chosen approach**: Keep `FLibraryHeroPaintBox` and `FFilterBarPanel` inside `FGamesScrollBox` above the card rows so the full window height stays available to the grid when scrolling on smaller displays (e.g., 1080p / Steam Deck 800p), matching how `game_hub.pas` scrolls its hero smoothly with content.
- Reuse the same gradient compositing math as `game_hub.pas` (composite `data/steam_grid/hero.png` with cover-scale crop + horizontal/vertical fade to the active theme's background color). Cache the composited bitmap by `(W, H, CurrentTheme)` so repaints on scroll are cheap.
- Hero content:
  - Left side: `Games Library` title + dynamic subtitle (`<total> games - <customized> customized`, updated whenever discovery completes or a profile is promoted/reverted). No top-bar action buttons are placed over the hero artwork, keeping the Goverlay emblem unobstructed (add-folder and refresh remain available via the floating dock and context menu).

### 2. Dynamic Filter Pills & In-Place Reflow (`games_tab.pas`)
- Filter enum: `TGameLibraryFilter = (glfAll, glfSteam, glfHeroic, glfFaugus, glfLocal, glfCustomized)`.
- Track source counts when cards are built/refreshed:
  - `gsSteam` and `gsSteamShortcut` both increment `Steam` count.
  - `gsHeroic` -> `Heroic`, `gsFaugus` -> `Faugus`, `gsLocal` -> `Local`.
  - `IsGameProfileEnabled(GetGameConfigDir(Name))` -> `Customized`.
- Pill visibility:
  - `All` is always visible.
  - Each launcher pill and `Customized` is visible iff its count > 0.
  - If the currently active filter's count drops to 0 after a refresh or profile revert, reset `FActiveLibraryFilter := glfAll`.
- Applying a filter iterates `FCardPanels`, sets `Card.Visible := MatchesActiveFilter(Card)`, and calls `ReflowGamesGrid` (which must position only visible cards sequentially and update `FGamesPanel.Height`). Zero card destruction, zero disk rescan, zero cover reload.

### 3. Removing Sidebar Toggles -> Passive Status Dots (`sidebar_nav.pas`, `overlayunit.pas`)
- Remove `FNavToolBtns`, `FNavToolImgListSmall`, `BuildNavToolToggles`, `BuildSmallToggleImages`, `NavToolToggleClick`, and `UpdateNavToolToggleVisibility`.
- Add a lightweight passive dot indicator (`FNavStatusDots: array[0..3] of TShape` or custom-drawn in `NavItemPaint` using `FNavToolEnabled[i]`):
  - **Chosen approach**: `FNavStatusDots` (`TShape` circles, 8x8px, `stCircle`, `Enabled := False` / clicks forwarded to `NavItemClick`) positioned on the right edge in expanded mode and top-right badge corner of the icon in collapsed mode. `TShape` integrates cleanly with `ApplyNavWidth` and avoids manual DPI/clipping math inside `NavItemPaint`.
  - Show green/accent fill when `FNavToolEnabled[i]` is True; hide (or dim) when False.
  - Keep `FNavToolEnabled[i]` refreshed via `LoadGameToggleStates` and `game_hub.pas` quick toggles (preserving `GOVERLAY_VKNEMU` in Upscalers and `GOVERLAY_VKSUMI` in Post processing).
- In `ApplyToolEnabledState`: remove the `SetControlTreeEnabled(..., False)` calls on tool tab sheets and remove `SetSaveBtnEnabled(AEnabled)`. Retain only intra-tab dependency states (e.g., OptiScaler `noneUpscalerRadioButton`, `nvidiaRadioButton`, `mesaRadioButton`, `helixsrRadioButton`, `dlssenablerToggleBtn`).
- Verify `Save` paths for MangoHud, vkBasalt, vkSumi, OptiScaler, and Lossless Scaling do not flip an already-`0` `GOVERLAY_*` flag back to `1` when saving edits.

### 4. Contextual Sidebar Item 0 (`sidebar_nav.pas`, `overlayunit.pas`, `game_hub.pas`)
- Add `UpdateGamesNavItemCaption` in `TSidebarNavHelper`:
  - Condition for `Game Hub`: `(FForm.FActiveGameName <> '') and (FForm.FNavActive > 0)`.
  - Otherwise: `Library`.
  - Update `FForm.FNavLabels[0].Caption` and `FForm.FNavItems[0].Hint` (plus child icon/label hints so tooltip works everywhere on the button).
- Update `gamesLabelClick` (in `overlayunit.pas`):
  - If `(FActiveGameName <> '') and (FNavActive > 0)` (user clicked `Game Hub` from a per-game tool tab):
    - Do NOT clear `FActiveGameName` or reset configs.
    - Switch to `gamesTabSheet`, call `SetNavActive(0)` (which updates caption back to `Library`), hide command/notification bars as needed, and call `TGameHubHelper(FGameHubHelper).ShowGameHub(nil)`.
  - Else (user clicked `Library` while already on the Game Profile Hub, or from Global mode):
    - Run the existing cleanup to exit game mode (if active), hide the Hub if visible, show the cached Library grid, and keep caption as `Library`.
- Call `UpdateGamesNavItemCaption` inside `SetNavActive`, `ShowGameHub`, `ShowGlobalHub`, and `GlobalLogoClick`.

## Risks / Trade-offs

- **Risk**: Users accustomed to clicking the sidebar toggle while inside a tool tab may look for an ON/OFF switch there -> **Mitigation**: `Game Hub` sits right at the top of the sidebar as a single click back to the Profile Hub where all granular switches live.
- **Risk**: `games_tab.pas` `ReflowGamesGrid` currently assumes all cards in `FCardPanels` are visible when computing row/col indices -> **Mitigation**: Update `ReflowGamesGrid` to maintain a separate `VisibleIdx` counter and skip `not Card.Visible`.
- **Risk**: Legacy references to `FNavToolBtns` or `NavToolToggleClick` elsewhere in the codebase (e.g., `gamepad_nav.pas` or `themeunit.pas`) -> **Mitigation**: Grep all `.pas`/`.lfm` files before deleting fields and clean up any callers.
- **Risk**: On very narrow windows, the filter bar pills could overflow horizontally -> **Mitigation**: Place filter pills with simple wrapping reflow inside `FFilterBarPanel` or adjust `FFilterBarPanel.Height` dynamically when wrapping is needed.
- **Risk**: Auto-saving while editing a disabled tool tab could accidentally re-enable its `GOVERLAY_*` flag -> **Mitigation**: Keep an explicit verification task checking each tool tab's save handler preserves `GOVERLAY_*=0`.
