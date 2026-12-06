# Design

## Context

See `proposal.md` for motivation and scope. Currently `Tgoverlayform` creates `FGameProfileStatusPanel`, `FGameProfileStatusLbl`, and `FUseGlobalBtn` inline in `InitFloatingDock` (`overlayunit.pas:3383-3415`) and updates them in `UpdateGameProfileStatusUI` (`overlayunit.pas:11733-11762`). The panel has `0px` corner radius, hardcoded dark colors, no `Tag = 9999` theme protection, no `themeMenuItemClick` refresh, no `FHomeTabSheet` visibility guard, and only a one-way `Use Global` action.

Meanwhile, `TFloatingActionDock` (`floating_dock.pas`) establishes Goverlay's native pill pattern: a borderless `TPanel` container hosting a `TPaintBox` drawn with `QPainterAntialiasing` under `LCLqt6`, rounded corners (`CornerDiam = 12` / `6px` radius), `#181E2A` surface, and `#2E3A50` `1px` border.

## Goals / Non-Goals

**Goals:**
- Encapsulate the header profile switcher in a self-contained `TGameProfilePill` component (`profile_pill.pas`) matching `TFloatingActionDock` geometry and antialiasing.
- Support both `tmDark` and `tmLight` with the approved emerald accent (`#2ECC71` Dark / `#27AE60` Light) and live theme switching.
- Support 1-click bidirectional switching (`Global` ⇄ `Custom`), including resuming a paused custom profile (`ENABLED=0` with `bgmod.conf` present) without overwriting saved files.
- Keep deterministic test hooks for `tests/gui/gui_test_cases.pas`.

**Non-Goals:**
- Moving the profile switcher into the left sidebar or `TFloatingActionDock`.
- Changing `bgmod` runtime profile resolution or `EnsureActiveGameProfilePromoted` behavior on direct control edits.

## Decisions

### 1. Dedicated `profile_pill.pas` (`TGameProfilePill`) modeled on `floating_dock.pas`
- **Choice**: Create `TGameProfilePill` in `profile_pill.pas` rather than adding more inline `TPanel`/`TSpeedButton` paint logic to `overlayunit.pas`.
- **Rationale**: Keeps `overlayunit.pas` cleaner, mirrors `floating_dock.pas` and `floating_overlay.pas`, and isolates Qt6 anti-aliased rendering, hit-testing, and hover/hint state.
- **Alternative considered**: Styling `FGameProfileStatusPanel` with Qt stylesheets (QSS) — rejected because `TQtWidget` QSS on `TPanel` + child `TSpeedButton` has inconsistent border clipping and hover rendering across Qt5/Qt6 desktop styles, whereas `TPaintBox` + `QPainterAntialiasing` is proven in `floating_dock.pas`.

### 2. Visual geometry & theme tokens
- **Geometry**: `Width = 168`, `Height = 28`, `Top = 2`, anchored `[akTop, akRight]` inside `goverlayPanel` with `10px` right margin (`Left := Max(8, goverlayPanel.ClientWidth - 168 - 10)`). Container `TPanel` uses `Tag := 9999` so `DoApplyTheme` (`themeunit.pas`) does not overwrite its colors.
- **State enum**: `TGameProfilePillState = (psGlobal, psCustom, psPausedCustom)`.
- **Dark (`tmDark`) palette**:
  - Tab-bar backdrop fill (for clean rounded corners): `RGB(22, 26, 40)` (`#161A28`)
  - Pill container: fill `RGB(24, 30, 42)` (`#181E2A`), border `RGB(46, 58, 80)` (`#2E3A50`)
  - Active `Global` segment: fill `RGB(37, 48, 72)` (`#253048`), border `RGB(61, 82, 122)` (`#3D527A`), text `RGB(226, 236, 255)` (`#E2ECFF`)
  - Active `Custom` segment (emerald): fill `RGB(24, 56, 43)` (`#18382B`), border `RGB(46, 204, 113)` (`#2ECC71`), dot `RGB(46, 204, 113)`, text `RGB(184, 245, 212)` (`#B8F5D4`)
  - Inactive segment: text `RGB(130, 140, 165)` (`#828CA5`), hover fill `RGB(42, 53, 72)` (`#2A3548`) with white text
  - Paused `Custom` indicator dot (when `psPausedCustom`): `RGB(245, 158, 11)` (`#F59E0B`)
- **Light (`tmLight`) palette**:
  - Tab-bar backdrop fill: `RGB(245, 246, 248)` (`#F5F6F8`)
  - Pill container: fill `RGB(236, 239, 245)` (`#ECEFF5`), border `RGB(204, 211, 224)` (`#CCD3E0`)
  - Active `Global` segment: fill `clWhite` (`#FFFFFF`), border `RGB(184, 196, 216)` (`#B8C4D8`), text `RGB(26, 34, 51)` (`#1A2233`)
  - Active `Custom` segment (emerald): fill `RGB(228, 246, 236)` (`#E4F6EC`), border `RGB(39, 174, 96)` (`#27AE60`), dot `RGB(39, 174, 96)`, text `RGB(20, 90, 50)` (`#145A32`)
  - Inactive segment: text `RGB(100, 116, 139)` (`#64748B`), hover fill `RGB(223, 229, 240)` (`#DFE5F0`)
  - Paused `Custom` indicator dot: `RGB(217, 119, 6)` (`#D97706`)

### 3. Bidirectional switching & paused-profile resumption in `overlayunit.pas`
- `FGameProfilePill.OnSelectGlobal` wires to `UseGlobalBtnClick` (pauses profile with `ENABLED=0`, preserves files, updates `games.index` and card badge, reloads Global UI).
- `FGameProfilePill.OnSelectCustom` wires to a new `UseCustomProfileClick` method:
  - If `FActiveGameName = ''` or `IsGameProfileEnabled(GameCfgDir)` is already `True`, exit early.
  - If `FileExists(GameCfgDir + 'bgmod.conf')`: call `WriteGameProfileIdentity(GameCfgDir, FActiveGameName, FActiveGamePath, True, LauncherId)` directly **without** calling `CloneGlobalConfigToGame`, preserving all saved per-game settings.
  - Else: call `TGamesTabHelper(FGamesHelper).CloneGlobalConfigToGame(FActiveGameName, FActiveGamePath)`, ensure `bgmod.conf` exists, and write `WriteGameProfileIdentity(..., True, LauncherId)`.
  - In both cases: call `UpsertGamesIndexProfileState(..., True)`, `SyncActiveConfigFilePaths`, update `FOptiscalerUpdate.FGModPath`, `UpdateGameCardBadge`, `ReloadActiveProfileUI`, and `SendNotification`.
- `UpdateGameProfileStatusUI` hides the pill when `(FActiveGameName = '') or (not FRuntimeProfile) or (goverlayPageControl.ActivePage = gamesTabSheet) or (goverlayPageControl.ActivePage = FHomeTabSheet)`. Otherwise it computes `psCustom` (`IsGameProfileEnabled`), `psPausedCustom` (`not IsGameProfileEnabled` and `FileExists(GameCfgDir + 'bgmod.conf')`), or `psGlobal`, updates the pill, shows it, and calls `BringToFront`.
- `themeMenuItemClick` calls `FGameProfilePill.RefreshTheme` after toggling theme.

### 4. Testability
- Expose `State`, `Visible`, `PerformGlobalClick`, and `PerformCustomClick` on `TGameProfilePill` and `FGameProfilePill` as a public property/field on `Tgoverlayform` so `tests/gui/gui_test_cases.pas` can assert state transitions cleanly without brittle pixel coordinates.

## Risks / Trade-offs

- **Qt6 rounded-corner background bleed** → Fill the `TPaintBox` canvas with the active theme's tab-bar backdrop color (`#161A28` Dark / `#F5F6F8` Light) before painting the rounded pill, matching `floating_dock.pas:530-533`.
- **Existing GUI test references to removed controls** → Update `tests/gui/gui_test_cases.pas:3657-3705` in the same change to assert on `FGameProfilePill` instead of `FGameProfileStatusPanel` / `FGameProfileStatusLbl` / `FUseGlobalBtn`.
