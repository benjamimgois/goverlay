# Design

## Context

In the current MangoHud Next implementation (`mangohud_next_ui.pas`, `mangohud_next_themes.pas`, `mangohud_next_themes_dialog.pas`, `mangohud_next_config.pas`), Builder Mode is represented by `ActiveTheme = ''` and `CustomYaml = False`. When no YAML theme is active, the `Presets` active-theme card collapses to a text-only empty state ("No YAML theme active"), and the `Browse All` gallery has no entry to return to Builder Mode directly. Meanwhile, Classic GOverlay (`overlayunit.pas`, `constants.pas`, `systemdetector.pas`) defines distinct palettes for Stock, Goverlay (dynamic GPU/CPU vendor colors), Simple White, and Old Afterburner, whereas `TMangoHudNextConfig.ApplyColorTheme` uses divergent static palettes and `GenerateYaml` omits `color:` on metric value cells. See `proposal.md` for motivation.

## Goals / Non-Goals

**Goals:**
- Present Builder Mode (`ActiveTheme = ''`, `CustomYaml = False`) consistently as the built-in **Stock** theme in both the `Presets` active-theme card and the `Browse All` Theme Gallery, with a real captured preview (`data/mangohud-next/stock-preview.png`) and original creator attribution (`flightlessmango (MangoHud)`).
- Keep `mangohud-next.conf` 100% backwards-compatible (`ActiveTheme` remains `''` for Stock) and keep Builder Mode controls (`Layouts`, `Color Theme`, and managed sub-tabs) fully unlocked without Theme Mode override banners.
- Replicate Classic's four Color Theme palettes accurately in `TMangoHudNextConfig.ApplyColorTheme`, including deterministic/testable GPU & CPU vendor detection for `Goverlay`.
- Propagate `TextColor` to `{value: ...}`, `{format: ...}`, and `{exec: ...}` cells in `GenerateYaml` across vertical, horizontal, and multi-window layouts.

**Non-Goals:**
- Adding `color:` to `{graph: FRAMETIMES, colspan: 3}` (verified against `/usr/bin/mangohud-server` and upstream `mangohud-next/server/README.md`: `GraphCell` currently defines no optional styling fields).
- Changing `mangohud-next.conf` schema or breaking existing user YAML themes in `data/mangohud-next/themes/`.

## Decisions

### 1. Virtual `Stock` Theme Entry (`STOCK_THEME_ID = '__stock__'`)

- **Decision**: Introduce `STOCK_THEME_ID = '__stock__'` and `TMangoHudNextTheme.IsStock: Boolean` in `mangohud_next_themes.pas`. `ScanDirectories` (or a dedicated `CreateStockTheme` helper called during `ScanDirectories`) registers the virtual `Stock` entry with:
  - `Id := STOCK_THEME_ID`
  - `Name := 'Stock'`
  - `Author := 'flightlessmango (MangoHud)'`
  - `Description := 'Upstream MangoHud Next default HUD, customizable via Layouts & Color Theme above.'`
  - `Category := 'builtin'` (matched under `All` and search queries; `IsStock` keeps it pinned at index 0 in `SortThemes`)
  - `IsUserTheme := False`
  - `PreviewPath`: resolved as `stock-preview.png` in the parent of `BuiltInDir` (`data/mangohud-next/stock-preview.png`), with fallback to app base dir / executable dir.
- **Alternative considered**: Shipping `Stock` as a real folder under `data/mangohud-next/themes/stock/theme.yml`. Rejected because `ActiveTheme = 'stock'` would trigger Theme Mode override (locking/dimming `Layouts` and `Color Theme` cards and showing Theme Mode banners on `Visual / Performance / Metrics / Extras`).
- **Backwards compatibility**: `ActiveTheme` in `TMangoHudNextConfig` and `mangohud-next.conf` remains `''` for Builder Mode. `ResolveThemeHudYaml` never resolves `''` or `STOCK_THEME_ID` as a YAML theme override.

### 2. `Presets` Card & `Browse All` Gallery Integration

- **`Presets` tab (`mangohud_next_ui.pas`)**:
  - In `RefreshThemeStrip`, when `ActiveTheme = ''` and `not CustomYaml`, load `Stock` into the active-theme card (`FVisibleThemeCardCount := 1`, `FActiveThemeCardId := STOCK_THEME_ID`, `FThemesHeaderLbl.Caption := 'Active Theme'`, `FClearThemeBtn.Visible := False`, `FLayoutsOverrideLbl.Visible := False`), and load `stock-preview.png` into `FActiveThemePreview`.
  - `LayoutCardPaint` and `ColorCardPaint` keep `IsOverridden := (FConfig.ActiveTheme <> '') or FConfig.CustomYaml`, so `Layouts` and `Color Theme` remain active and highlighted.
  - `BrowseThemesBtn.Caption` uses `Format('Browse All (%d) →', [FThemeRegistry.Count])`, which automatically includes `Stock`.
  - `SelectTheme(STOCK_THEME_ID)` delegates to `ClearTheme`; `EditThemeInYaml(STOCK_THEME_ID)` clears `ActiveTheme`, writes Builder Mode YAML via `WriteYamlFile(..., True)`, enables `SetCustomYamlMode(True)`, and switches to `FYamlTab`.
- **Gallery dialog (`mangohud_next_themes_dialog.pas`)**:
  - When `FConfig.ActiveTheme = ''` and `not FConfig.CustomYaml`, `mangohud_next_ui.pas` passes `STOCK_THEME_ID` as `AActiveThemeId` so `Stock` is marked with the active dot and pre-selected on open.
  - `MatchesQuery` ensures `Stock` appears under `All` and matches keywords like `stock`, `default`, `mangohud`, and `flightlessmango`.

### 3. Real Stock Preview Asset (`data/mangohud-next/stock-preview.png`)

- **Decision**: Capture a real screenshot of `mangohud-next` running with the default `Basic` + `Next Stock` configuration against the preview cube (or Vulkan app), cropped tightly to the HUD bounds to match the style of `data/mangohud-next/themes/vertical-*/preview.png`.
- **Packaging**: `Makefile` line 79 already runs `cp -r data/mangohud-next/* $(DESTDIR)$(prefix)$(datadir)/goverlay/data/mangohud-next/`, so placing `stock-preview.png` at `data/mangohud-next/stock-preview.png` requires no `Makefile` changes.

### 4. Classic-Aligned Color Themes & Testable Hardware Detection (`mangohud_next_config.pas`)

- **Decision**: Mirror Classic's `overlayunit.pas` / `constants.pas` BGR→RGB values:
  - `mncStock`: GPU `2e9762`, CPU `2e97cb`, VRAM `ad64c1`, RAM `c26693`, Engine `eb5b5b`, Text `ffffff`.
  - `mncSimpleWhite`: all six colors `ffffff`.
  - `mncAfterburner`: all six colors `ff00ff` (`clFuchsia`).
  - `mncGoverlay`: Engine `c0c0c0`, Text `c0c0c0`; GPU & VRAM from `TGPUVendor` (`gpuAMD` → `f1003b`, `gpuNVIDIA` → `75b800`, `gpuIntel` → `01c6fe` cyan, else `30bef0`); CPU & RAM from `/proc/cpuinfo` `vendor_id` (`AuthenticAMD` → `fa8000`, `GenuineIntel` → `0055ff`, else `30bef0`).
- **Testability**: Extract `DetectCpuVendor: string` and `ApplyGoverlayColors(AGpuVendor: TGPUVendor; const ACpuVendor: string)` on `TMangoHudNextConfig` so `ApplyColorTheme(mncGoverlay)` calls `ApplyGoverlayColors(DetectGPUVendor, DetectCpuVendor)` in production while unit tests can exercise all vendor branches deterministically.

### 5. `TextColor` Propagation in `GenerateYaml` (`mangohud_next_config.pas`)

- **Decision**: Add a local helper in `GenerateYaml` (e.g. `ValueColorSuffix` returning `', color: "' + TxtCol + '"'` when `TxtCol <> 'ffffff'`, else `''`) and append it to `{value: ...}`, `{format: ...}`, and `{exec: ...}` cells across `AppendHardwareRows`, `AppendPerfAndExtrasRows`, and `AppendHorizontalRow` (covering single-window vertical, horizontal, and multi-window layouts).
- **Rationale**: Omitting `color:` when `TxtCol = 'ffffff'` keeps the default Stock YAML identical to upstream `mangohud-server` defaults (where omitted cell color defaults to `FFFFFFFF`), while ensuring `Goverlay` (`c0c0c0`), `Old Afterburner` (`ff00ff`), and custom `TextColor` values color every metric readout.

## Risks / Trade-offs

- **[Risk] `Stock` preview image missing in a custom install path** → Mitigation: `DrawThemePreviewViewport` already renders a clean `'No preview'` placeholder if `PreviewPath` is missing; resolve `stock-preview.png` across both `BuiltInDir` parent and `GetAppBaseDir` / executable dir.
- **[Risk] Existing tests asserting `'No YAML theme active'` or old `ApplyColorTheme` hex values** → Mitigation: Update and expand `tests/logic/logic_test_cases.pas` and `tests/gui/gui_test_cases.pas` as part of `tasks.md` to cover `Stock` card state, gallery selection, all 4 color palettes, vendor detection branches, and `TextColor` YAML propagation.
