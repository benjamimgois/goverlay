# Proposal

## Why

The Global Profile Hub is currently only reachable by clicking the top-left Goverlay logo, which is not obvious to users who land on the Games Library by default. Pinning a dedicated **Global** card as the first item in the Library makes global configuration immediately discoverable (even when zero games are detected), and making sidebar item 0 symmetrically show **`Global Hub`** on Global tool tabs matches the existing **`Game Hub`** flow for per-game configuration.

## What Changes

- **Pinned Global Profile Card in Games Library**: Always display a dedicated `Global` card as slot #1 in the Games Library grid when the `All` filter is active (including when 0 games are discovered). Hide it under specific launcher filters (`Steam`, `Heroic`, `Faugus`, `Local`) and `Customized`. Exclude it from total game counts and filter pill counts.
- **Global Card Artwork & Interactions**: Render `data/steam_grid/cover.png` (fallback to `data/goverlay_logo.png` or dark navy fill) with the Goverlay icon in the top-left corner, subtle Global accent styling, and hover brightness feedback matching regular cards. Omit the game-specific `⋮` button and game-only context menu actions (no prefix, clone, custom cover, or uninstall mods). Clicking the card opens the **Global Profile Hub** with the smooth card-to-sidebar fly animation; the top-left Goverlay logo remains as a shortcut.
- **Symmetric Contextual Sidebar Item 0 (`Library` <-> `Global Hub` / `Game Hub`)**:
  - When `FNavActive = 0` (Library, Global Profile Hub, or Game Profile Hub): item 0 displays **`Library`** and clicking it returns to the Games Library grid (exiting game mode if active).
  - When `FNavActive > 0` and a game is active: item 0 displays **`Game Hub`** and clicking it returns to that game's Profile Hub.
  - When `FNavActive > 0` and in Global mode: item 0 displays **`Global Hub`** and clicking it returns to the **Global Profile Hub**.

## Capabilities

### New Capabilities

_(None — all requirements extend existing capabilities.)_

### Modified Capabilities

- `games-tab-navigation`: Add the pinned `Global` profile card requirement and extend contextual sidebar item 0 with `Global Hub` for Global mode tool tabs.
- `game-profile-hub`: Add the pinned Library `Global` card and `Global Hub` sidebar item as entry/return paths to the Global Profile Hub alongside the top-left Goverlay logo.

## Impact

- **Affected units**: `games_tab.pas` (`FGlobalCardPanel`, creation/reflow/filter visibility, click handler + fly animation targeting Global thumb slot), `sidebar_nav.pas` (`UpdateGamesNavItemCaption`), `overlayunit.pas` (`gamesLabelClick` routing to `ShowGlobalHub` when in Global tool tab, Global thumb rect helper if shared).
- **No config format changes** and **no new external assets** (reuses `data/steam_grid/cover.png` and `data/goverlay_logo.png`).
