# Tasks

## 1. Bundled Stock Layout Themes

- [x] 1.1 Create `data/mangohud-next/themes/stock-basic/` (`theme.json` with `category: "stock"`, `layout.json`, `theme.yml`, `preview.png`) matching the default MangoHud Next layout and verify it loads cleanly in `TMangoHudNextThemeRegistry`.
- [x] 1.2 Create `data/mangohud-next/themes/stock-full/` (`theme.json`, `layout.json`, `theme.yml`, `preview.png`) matching `mnpDetailed` telemetry and verify Designer load + YAML compilation.
- [x] 1.3 Create `data/mangohud-next/themes/stock-horizontal/` (`theme.json` with tags `["stock", "horizontal", "minimal"]`, `layout.json`, `theme.yml`, `preview.png`) matching `mnpMinimalHorizontal` and verify Designer load + YAML compilation.
- [x] 1.4 Create `data/mangohud-next/themes/stock-fps-only/` (`theme.json` with tags `["stock", "minimal", "fps"]`, `layout.json`, `theme.yml`, `preview.png`) matching `mnpFpsOnly` and verify Designer load + YAML compilation.

## 2. Theme Registry & Migration Compatibility

- [x] 2.1 Update `mangohud_next_themes.pas` to remove the synthetic `StockTheme` (`__stock__`) injection, support `'stock'` category ordering/matching, and resolve `''` / `'__stock__'` aliases to `'stock-basic'` in `FindById`. Verify with unit tests in `tests/logic/logic_test_cases.pas`.
- [x] 2.2 Update `mangohud_next_config.pas` so default/reset/fallback `ActiveTheme` resolves to `'stock-basic'` and legacy `TMangoHudNextPreset` migration maps cleanly. Verify with logic tests.

## 3. Mural Layout Reorganization & Filter Chips

- [x] 3.1 Remove `FMuralStockPanel`, `MuralStockPaint`, and all `5999` special-case focus/click handling from `mangohud_next_ui.pas`.
- [x] 3.2 Update mural section ordering in `mangohud_next_ui.pas` to `Stock` -> `User` (hidden when empty) -> `Vertical` -> `Horizontal`, and update filter chips to `All | Stock | Vertical | Horizontal | Minimal | User`. Verify section headers, card counts, and `Minimal` tag filtering in `tests/gui/gui_test_cases.pas`.

## 4. Smooth 60fps Filter & Search Animation

- [x] 4.1 Refactor `RebuildMural` / `ApplyMuralFilter` in `mangohud_next_ui.pas` to keep `FMuralCards` widgets alive across filter/search changes (rebuilding only on registry reload).
- [x] 4.2 Implement `FMuralAnimTimer` (16ms interval, `GetTickCount64` easing) for exit hide, staying-card `(Left, Top)` FLIP slide, and staggered enter slide-up (`+16px -> 0`), with mid-animation re-targeting and immediate snap when `GOVERLAY_TEST=1`. Verify via GUI tests that final card coordinates and visibility match non-animated layout.

## 5. Localization & Integration Verification

- [x] 5.1 Add/update any new UI strings (e.g., `Stock` filter chip/section header) in `mangohud_next_ui.pas` and `languages/*.po` if needed.
- [x] 5.2 Update `TestNextThemesDiscoveryAndOverride` and run `make test-logic` and `make test-gui` to verify all MangoHud Next theme, Designer, and mural tests pass.
