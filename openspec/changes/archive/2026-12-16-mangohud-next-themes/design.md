# Design: mangohud-next-themes

## Context

`mangohud-next` supports nested `table` cells, per-cell padding and `background_color`, mixed font sizes, and custom `format` strings that cannot be expressed by the fixed toggle grid in `Visual / Performance / Metrics / Extras`. See `proposal.md` for motivation.

Currently in GOverlay:
- `TMangoHudNextConfig` (`mangohud_next_config.pas`) manages `ActivePreset`, `ActiveColorTheme`, `CustomYaml`, user `options:` fields, and `hud:` generation into `MangoHud.yml`.
- `TMangoHudNextUiHelper` (`mangohud_next_ui.pas`) builds the 6 tabs (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `YAML`). Tabs 1–5 use `TScrollBox`; `FPresetTab` currently places `FPresetsWrapper` (`829px` wide) directly on the tab without scrolling.

## Goals / Non-Goals

**Goals:**
- Support drop-in theme folders (`theme.json`, `theme.yml`, `preview.png`) in both bundled (`data/mangohud-next/themes/<id>/`) and user-local (`<GoverlayConfigDir>/mangohud-next/themes/<id>/`) paths with zero Pascal code changes per theme.
- Keep `options:` strictly user-owned and `hud:` strictly theme-owned when a theme is active.
- Provide immediate discovery on the `Presets` tab (3 wide preview cards + `Browse All (N) →`) and high-clarity inspection in a Master-Detail Theme Gallery modal.
- Keep `Visual / Performance / Metrics / Extras` controls enabled in Theme Mode with a clear info banner so `options:` edits continue to work seamlessly.

**Non-Goals:**
- In-app theme import wizard, "Save current YAML as Theme" action, or online/GitHub theme downloader (deferred to a later iteration).
- Parsing arbitrary `theme.yml` `hud:` trees back into `Visual / Performance / Metrics` toggles.

## Decisions

### 1. Theme Discovery & Data Model (`mangohud_next_themes.pas`)
- **Decision**: Create a dedicated `mangohud_next_themes.pas` unit defining `TMangoHudNextTheme` (Id, Name, Author, Description, Category, Tags, Featured, IsUserTheme, FolderPath, YamlPath, PreviewPath) and `TMangoHudNextThemeRegistry` to scan:
  1. Built-in root: `MainForm.GetAppBaseDir + 'data/mangohud-next/themes/'` (falling back to `ExtractFilePath(ParamStr(0)) + 'data/mangohud-next/themes/'`).
  2. User root: `TConfigManager.GetMangoHudNextUserThemesDir` -> `IncludeTrailingPathDelimiter(GetGoverlayFolder) + 'mangohud-next' + DirectorySeparator + 'themes'`.
- **Rationale**: Using `GetGoverlayFolder` respects `$XDG_CONFIG_HOME` and test isolation (`test_isolation.pas`). Scanning user themes second allows user themes with the same `<id>` to override built-in ones cleanly.
- **Metadata parsing**: Use FPC's `fpjson` / `jsonparser` for `theme.json`, with safe fallbacks (`Name := Id`, `YamlPath := 'theme.yml'`, `PreviewPath := 'preview.png'`) if `theme.json` is missing or malformed.
- **Alternatives considered**: Embedding themes as Pascal constants or `theme.yml` header comments. Rejected because folder-based `theme.json` + `theme.yml` + `preview.png` makes community PRs self-contained and future online sync trivial.

### 2. `options:` + `hud:` Composition (`mangohud_next_config.pas`)
- **Decision**: Add `ActiveTheme: string` to `TMangoHudNextConfig`, persisted under `[Meta] ActiveTheme` in `mangohud-next.conf`.
  - **Builder Mode**: `CustomYaml = False` and `ActiveTheme = ''`.
  - **Theme Mode**: `CustomYaml = False` and `ActiveTheme <> ''`.
  - **Manual YAML Mode**: `CustomYaml = True`.
- **Defensive `hud:` extraction**: Introduce a helper `ExtractMangoHudNextHudSection(const ARawYaml: string): string` that locates the top-level `hud:` key (column 0, ignoring leading comments/blank lines and any `options:` block) and returns from `hud:` to the end of the file (or before any subsequent top-level key). `GenerateYaml` emits the user's `options:` block as usual, then appends the extracted `hud:` block when in Theme Mode.
- **Fallback**: If `ActiveTheme` cannot be resolved to an existing theme YAML on disk, `GenerateYaml` / `LoadConfig` clears `ActiveTheme` and falls back to Builder Mode.
- **State transitions**:
  - `ApplyPreset` / `ApplyColorTheme` / `SetDefaults` / `ResetYamlBtnClick` clear `ActiveTheme := ''`.
  - Selecting a theme sets `ActiveTheme := ThemeId`, `CustomYaml := False`.
  - Clicking `Edit in YAML` writes the currently composed YAML (`options:` + theme `hud:`), sets `CustomYaml := True`, and switches to `FYamlTab`.

### 3. Presets Tab & Scrollable Layout (`mangohud_next_ui.pas`)
- **Decision**: Wrap `FPresetsWrapper` inside a `TScrollBox` (matching tabs 1–5) so adding the 3rd `Themes` section never clips on 720p/Steam Deck viewports or when the missing-dependency banner is shown.
- **Themes Strip (Option 3 + 2A)**:
  - Header `Themes` on the left, `Browse All (<N>) →` `TBitBtn` on the right.
  - Row of up to 3 wide cards (`~262×140` px across the `829px` wrapper), painted with `DrawCardChrome` and an aspect-fit preview image in a dark letterboxed rectangle (`#0f1422`), plus theme title and author/source subtitle.
  - **Active theme promotion**: Build the 3-slot display list by prioritizing `ActiveTheme` in slot 0 if it is not already in the top 3 featured themes, followed by the remaining featured/first themes.

### 4. Master-Detail Theme Gallery (`mangohud_next_themes_dialog.pas`)
- **Decision**: Implement `TMangoHudNextThemesDialog` (`TForm`) styled consistently with `CurrentTheme` (`tmLight` / `tmDark`).
  - Top bar: search `TEdit` + category filter pills (`All`, `Horizontal`, `Vertical`, `Minimal`, `User`).
  - Left pane: scrollable list of matching theme rows with active indicator and `User` tag.
  - Right pane: selected theme title, author/category/source line, large dark aspect-fit preview viewport (`~520–560px` wide) rendered via `TPaintBox` (`StretchDraw` preserving aspect ratio), description text, and buttons: `Apply Theme`, `Edit in YAML`, and `Open User Themes Folder` (calls `ForceDirectories` + `OpenDocument`).

### 5. Managed Sub-tabs Info Banner (Option 1A)
- **Decision**: Add a lightweight, theme-aware info banner panel at the top of `Visual`, `Performance`, `Metrics`, and `Extras` (`Visible := (FConfig.ActiveTheme <> '') and (not FConfig.CustomYaml)`). All existing controls remain enabled so `options:` controls (`Font`, `Font Size`, `FPS Limit`, `Output Mode`, `No Display`, `CPU Sensor`, `Remember Focus`, `Blacklist`) work without restriction.

### 6. Bundled `horizontal-clean` Theme & Packaging
- **Decision**: Create `data/mangohud-next/themes/horizontal-clean/` with `theme.json`, `theme.yml` (replacing `text: Radeon RX 9070 XT` with `value: [GPU, 0, NAME]`), and `preview.png`. Update `Makefile` `install` target to copy `data/mangohud-next/*` into `$(DESTDIR)$(prefix)$(datadir)/goverlay/data/mangohud-next/`.

## Risks / Trade-offs

- **Aspect-ratio distortion on wide vs tall HUD screenshots** → Mitigated by computing explicit aspect-fit destination rectangles inside a dark letterboxed viewport instead of `TImage.Stretch := True`.
- **Theme YAML containing `options:` or malformed indentation** → Mitigated by `ExtractMangoHudNextHudSection` stripping anything outside top-level `hud:` and falling back to Builder Mode if no `hud:` block is found.
- **Qt6 high-DPI / theme switching in modal dialog** → Mitigated by following the exact `DrawCardChrome` / `ApplyTheme` color palette and `StyleBitBtnTheme` helpers used in `mangohud_next_ui.pas`.
