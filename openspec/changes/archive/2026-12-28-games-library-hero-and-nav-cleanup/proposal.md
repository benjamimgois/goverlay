# Proposal

## Why

The Games Library opens straight into a bare cover grid with no visual framing or launcher filtering, while the sidebar still carries coarse category-level toggle buttons that duplicate the granular toggles inside the Game/Global Profile Hub. In addition, clicking the "Games" sidebar item while configuring a game unexpectedly drops the user out of game mode back to the Library instead of returning to that game's Profile Hub. Aligning these three areas streamlines navigation, removes redundant UI controls, and gives the Library a cohesive visual identity inspired by modern launchers such as AMDNR.

## What Changes

- **Games Library Hero Banner & Dynamic Filter Pills**: Add a compact hero banner (~150px) at the top of the Games Library using Goverlay's bundled hero image (`data/steam_grid/hero.png`) with a theme-aware gradient overlay and dynamic title/counts subtitle. Below the hero, add a horizontal filter bar with dynamic pills: `All` (always shown), launcher filters shown only when >= 1 game matches (`Steam` grouping `gsSteam` + `gsSteamShortcut`, `Heroic`, `Faugus`, `Local`), and `Customized` (shown when >= 1 game has an active custom profile). Filtering toggles cached card visibility in-place without rebuilding cards or re-running discovery.
- **BREAKING (UI behavior)**: **Remove Sidebar Tool Toggles**: Remove the clickable `FNavToolBtns[0..3]` toggle switches (and collapsed mini-toggles) from the sidebar navigation rail. All ON/OFF tool toggling is concentrated inside the Game Profile Hub and Global Profile Hub.
- **Passive Sidebar Status Dots & Editable Tool Tabs**: Replace sidebar toggle buttons with small passive status dots on items 1..4 (`MangoHud`, `Post processing`, `Upscalers`, `Tweaks`) indicating whether any tool in that category is active in the current profile (visible in both expanded and collapsed modes). Stop locking out tool tab controls (`SetControlTreeEnabled(..., False)`) and `Save` when a tool category is disabled; users can edit settings freely while disabled `GOVERLAY_*=0` flags remain preserved on save.
- **Library as Default Startup View**: Open the `Library` tab (instead of `MangoHud`) as the initial active view on application launch, while keeping `GOVERLAY_TEST=1` free of background discovery during automated tests.
- **Contextual Sidebar Item 0 (`Library` <-> `Game Hub`)**: When a game is active and the user is on a tool configuration tab (`FActiveGameName <> ''` and `FNavActive > 0`), sidebar item 0 displays `Game Hub` and clicking it returns to that game's Profile Hub without leaving game mode. When in the Games Library, Global mode, or already inside the Game Profile Hub (`FNavActive = 0`), item 0 displays `Library` and clicking it exits game mode (if active) and returns immediately to the Games Library grid.

## Capabilities

### New Capabilities

_(None — all requirements extend existing capabilities.)_

### Modified Capabilities

- `games-tab-navigation`: Add requirements for the Games Library hero banner and dynamic launcher/customized filter pills, and for contextual sidebar item 0 (`Library` <-> `Game Hub`). Update instantaneous return behavior to distinguish Hub-first return from a per-game tool tab vs. Library return when clicking `Library` from the Hub.
- `config-persistence-and-tool-toggling`: Update tool toggling requirements to reflect toggling via the Profile Hub instead of sidebar toggle buttons, keep tool tab controls editable when a tool is disabled while preserving `GOVERLAY_*=0` flags on save, and add passive sidebar status indicator dots.
- `game-profile-hub`: Clarify that the Profile Hub is the primary surface for toggling tools on/off (with sidebar dots as passive read-only indicators) and document the `Game Hub` return path from per-game tool tabs.

## Impact

- **Affected units**: `games_tab.pas` (hero banner, filter bar, in-place card filtering, counts), `sidebar_nav.pas` (remove toggle buttons & mini image list, add passive status dots, remove category-level tab lockout, contextual item 0 caption), `overlayunit.pas` (`gamesLabelClick` / `NavItemClick` routing, `ApplyNavWidth` / resize reflow, `FNavToolBtns` cleanup), `game_hub.pas` (trigger caption/dot sync on Hub open/close and quick toggles).
- **No config format changes**: `bgmod.conf`, per-game directories, and `GOVERLAY_*` flags remain backward compatible.
- **No new external assets**: Reuses existing `data/steam_grid/hero.png`.
