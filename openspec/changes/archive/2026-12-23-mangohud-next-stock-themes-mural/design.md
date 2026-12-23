# Design

## Context

See `proposal.md` for motivation. Currently, `mangohud_next_themes.pas` injects a synthetic `StockTheme` (`Id = '__stock__'`, `IsStock = True`, `IsEditable = False`) sorted first in the registry, and `mangohud_next_ui.pas` renders it as a dedicated full-width hero panel (`FMuralStockPanel`) above the 4-column grid. Meanwhile, the four classic layouts (`mnpDefault`, `mnpDetailed`, `mnpMinimalHorizontal`, `mnpFpsOnly`) exist only as legacy `TMangoHudNextPreset` enum branches in `mangohud_next_config.pas`. Additionally, `RebuildMural` destroys and recreates `TPanel`/`TImage` card controls on every filter or search change.

## Goals / Non-Goals

**Goals:**
- Replace the synthetic `__stock__` hero banner with 4 real bundled themes (`stock-basic`, `stock-full`, `stock-horizontal`, `stock-fps-only`) in `data/mangohud-next/themes/`, all editable in Designer.
- Preserve backward compatibility for existing `mangohud-next.conf` files referencing `ActiveTheme = ''` or `'__stock__'`.
- Order mural sections as `Stock` -> `User` (when present) -> `Vertical` -> `Horizontal`, with filter chips `All | Stock | Vertical | Horizontal | Minimal | User`.
- Add smooth 60fps filter/search transitions without destroying/recreating card widgets on each filter change.

**Non-Goals:**
- Changing the `Designer` document schema (`layout.json`) or `MangoHud.yml` compiler format.
- Adding per-card alpha/opacity animations (LCL/Qt6 `TPanel` lacks native widget opacity; geometry/FLIP transitions are used instead).

## Decisions

### 1. Four Real Bundled Stock Themes + Migration Alias
- **Decision:** Create four theme folders under `data/mangohud-next/themes/`:
  - `stock-basic` (`name: "Basic"`, `category: "stock"`, tags: `["stock", "default", "basic"]`) — matches `mnpDefault` metrics.
  - `stock-full` (`name: "Full"`, `category: "stock"`, tags: `["stock", "full", "detailed"]`) — matches `mnpDetailed` metrics.
  - `stock-horizontal` (`name: "Basic Horizontal"`, `category: "stock"`, tags: `["stock", "horizontal", "minimal"]`) — matches `mnpMinimalHorizontal` metrics.
  - `stock-fps-only` (`name: "FPS Only"`, `category: "stock"`, tags: `["stock", "minimal", "fps"]`) — matches `mnpFpsOnly` metrics.
- **Migration:** `STOCK_THEME_ID` (`'__stock__'`) is kept as a legacy alias constant; `TMangoHudNextThemeRegistry.FindById` and `TMangoHudNextConfig.ApplyTheme` map `''` and `'__stock__'` to `'stock-basic'`.
- **Alternative considered:** Keeping `__stock__` synthetic and adding 3 more synthetic cards. Rejected because synthetic themes cannot be opened in Designer (`IsEditable = False`) and duplicate layout logic between `mangohud_next_config.pas` and `themes/`.

### 2. Mural Section Ordering & Filter Chips
- **Decision:** Remove `FMuralStockPanel`, `FMuralStockImg`, `FMuralStockTitleLbl`, `FMuralStockMetaLbl`, `FMuralStockYamlBtn`, and `MuralStockPaint`.
- Section order in `RebuildMural` / `LayoutPresets`:
  1. `stock` (`Stock · <n>`)
  2. `user` (`User · <n>`, hidden if 0 matching cards)
  3. `vertical` (`Vertical · <n>`)
  4. `horizontal` (`Horizontal · <n>`)
- Filter chips: `All`, `Stock`, `Vertical`, `Horizontal`, `Minimal`, `User`. `Minimal` matches via tag `'minimal'` (or category `'minimal'` for any third-party/user theme).

### 3. Persistent Card Pool + 60fps FLIP Filter Animation
- **Decision:** Separate **registry population** (`RebuildMural`, called once on load / registry refresh / user theme save) from **filter & layout pass** (`ApplyMuralFilter(Animate: Boolean)`).
- Each card record stores `FromLeft, FromTop, ToLeft, ToTop: Integer`, `WasVisible, TargetVisible: Boolean`, `StaggerIdx: Integer`.
- Animation state machine driven by `FMuralAnimTimer` (`Interval := 16` ms) and `GetTickCount64`:
  - **Exit phase (0..90ms, or immediate hide at start of reflow):** Cards transitioning `True -> False` shrink height/width slightly or hide cleanly before reflow.
  - **Reflow & Enter phase (180ms, ease-out cubic):**
    - `Staying` cards (`True -> True`) interpolate `(Left, Top)` from `(FromLeft, FromTop)` to `(ToLeft, ToTop)`.
    - `Entering` cards (`False -> True`) become `Visible := True` and slide up from `ToTop + 16` to `ToTop` with a `15ms * StaggerIdx` delay (capped at 60ms total stagger so large lists never feel sluggish).
  - **Interruption:** If the user clicks another filter mid-animation, current `(Left, Top)` becomes the new `FromLeft, FromTop` and the timer restarts cleanly.
  - **Test determinism:** When `GetEnvironmentVariable('GOVERLAY_TEST') = '1'`, `ApplyMuralFilter` snaps all cards directly to `(ToLeft, ToTop)` and `TargetVisible` without starting `FMuralAnimTimer`.
- **Alternative considered:** Destroying/recreating cards on each filter click and animating from `(0,0)`. Rejected because reloading `preview.png` from disk on every filter click causes flicker and defeats smooth staying-card reflow.

## Risks / Trade-offs

- **Existing test assertions on bundled theme count:** Tests like `TestNextThemesDiscoveryAndOverride` assert an exact bundled theme count (e.g. `All 7 bundled themes plus Stock discovered`). → **Mitigation:** Update the expected count in `tests/logic/logic_test_cases.pas` and `tests/gui/gui_test_cases.pas` to reflect the 4 Stock + 8 stylized themes (12 total), and add explicit tests for `stock-basic` migration and filter animation/visibility.
- **Gamepad / keyboard navigation:** `FMuralStockPanel` previously had special focus-index handling (`Tag = 5999`). → **Mitigation:** Remove the `5999` special case so focus traversal flows uniformly across `FMuralCards`.
