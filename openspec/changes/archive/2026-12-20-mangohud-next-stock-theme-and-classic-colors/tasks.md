# Tasks

## 1. Stock Theme Preview Asset

- [x] 1.1 Capture a real screenshot of `mangohud-next` running with the default `Basic` + `Next Stock` configuration, crop tightly around the HUD, and save it to `data/mangohud-next/stock-preview.png`; verify with `file data/mangohud-next/stock-preview.png` that it is a valid PNG image.

## 2. Theme Registry & Virtual Stock Entry (`mangohud_next_themes.pas`)

- [x] 2.1 Add `STOCK_THEME_ID = '__stock__'` and `IsStock: Boolean` to `TMangoHudNextTheme`, register the virtual `Stock` entry in `TMangoHudNextThemeRegistry.ScanDirectories` (with `Name = 'Stock'`, `Author = 'flightlessmango (MangoHud)'`, `Description`, `Category = 'builtin'`, `PreviewPath` resolved to `data/mangohud-next/stock-preview.png`), pin `IsStock` first in `SortThemes`, and ensure `MatchesQuery` matches `Stock` under `All` and search queries (`stock`, `default`, `mangohud`, `flightlessmango`). Verify in unit tests that `Count` includes `Stock` and `GetTheme(0).Id = STOCK_THEME_ID`.

## 3. Presets Tab Active Theme Card (`mangohud_next_ui.pas`)

- [x] 3.1 Update `TMangoHudNextUiHelper.RefreshThemeStrip`, `LayoutActiveThemeCard`, and `ActiveThemeCardPaint` so Builder Mode (`ActiveTheme = ''` and `not CustomYaml`) renders the `Stock` card with `stock-preview.png`, the `Active` badge, `by flightlessmango (MangoHud) · Built-in` metadata, description, `FClearThemeBtn.Visible := False`, `FLayoutsOverrideLbl.Visible := False`, and `Browse All (<count>) →` including `Stock`, while `Layouts` and `Color Theme` cards remain un-dimmed.
- [x] 3.2 Update `SelectTheme` and `EditThemeInYaml` in `mangohud_next_ui.pas` so `STOCK_THEME_ID` routes to `ClearTheme` (returning to Builder Mode) and Builder Mode `WriteYamlFile(..., True)` + `SetCustomYamlMode(True)` + switching to `FYamlTab`.
- [x] 3.3 Update and add GUI tests in `tests/gui/gui_test_cases.pas` verifying the `Stock` card state on `Presets`, absence of `Clear` button on `Stock`, and `Browse All` count matching `FThemeRegistry.Count`.

## 4. Theme Gallery Dialog (`mangohud_next_themes_dialog.pas`)

- [x] 4.1 Pass `STOCK_THEME_ID` as `AActiveThemeId` from `BrowseThemesBtnClick` when `FConfig.ActiveTheme = ''` and `not FConfig.CustomYaml` so `Stock` is pre-selected and marked active in `TMangoHudNextThemesDialog`.
- [x] 4.2 Add GUI tests in `tests/gui/gui_test_cases.pas` verifying `Stock` appears first in `Browse All`, filters properly via search, applies back to Builder Mode from a YAML theme, and triggers `Edit in YAML` on `Stock`.

## 5. Classic-Aligned Color Themes & `TextColor` YAML Propagation (`mangohud_next_config.pas`)

- [x] 5.1 Add `DetectCpuVendor` (reading `/proc/cpuinfo` `vendor_id`) and `ApplyGoverlayColors(AGpuVendor: TGPUVendor; const ACpuVendor: string)` to `TMangoHudNextConfig`, and update `ApplyColorTheme` so `mncStock`, `mncGoverlay` (AMD `f1003b`, NVIDIA `75b800`, Intel `01c6fe`, unknown `30bef0` for GPU/VRAM; `AuthenticAMD` `fa8000`, `GenuineIntel` `0055ff`, unknown `30bef0` for CPU/RAM; `c0c0c0` for Engine/Text), `mncSimpleWhite` (all `ffffff`), and `mncAfterburner` (all `ff00ff`) match Classic palettes.
- [x] 5.2 Update `TMangoHudNextConfig.GenerateYaml` to emit `color: "<TxtCol>"` on `{value: ...}`, `{format: ...}`, and `{exec: ...}` cells when `TxtCol <> 'ffffff'` across vertical, horizontal, and multi-window layouts, while leaving `{graph: FRAMETIMES, colspan: 3}` without `color:`.
- [x] 5.3 Add logic tests in `tests/logic/logic_test_cases.pas` covering all four `ApplyColorTheme` palettes, `ApplyGoverlayColors` vendor combinations (including Intel `01c6fe` and unknown fallback `30bef0`), and `TextColor` propagation in `GenerateYaml` (verifying `graph: FRAMETIMES` has no `color:`).

## 6. Full Build, Test Suite & Visual Verification

- [x] 6.1 Build the main application (`lazbuild goverlay.lpi` or `make`), run `tests/logic/logic_tests` and `tests/gui/gui_tests`, and verify all tests pass with zero failures.
- [x] 6.2 Launch GOverlay in `Next` mode and visually verify the `Stock` card on `Presets`, the `Browse All` gallery, and HUD colors under `Goverlay` and `Old Afterburner`.
