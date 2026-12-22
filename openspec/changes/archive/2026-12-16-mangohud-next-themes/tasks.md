# Tasks

## 1. Bundled Theme Assets & Packaging

- [x] 1.1 Create `data/mangohud-next/themes/horizontal-clean/` with `theme.json` (`name: "Horizontal Clean"`, `author: "benjamim"`, `category: "horizontal"`, `featured: true`), `theme.yml` (adapted from `horizontal.yml` using `value: [GPU, 0, NAME]`), and `preview.png`; verify all three files exist and `theme.yml` contains `hud:` without `options:`.
- [x] 1.2 Update `Makefile` `install` target to install `data/mangohud-next/*` into `$(DESTDIR)$(prefix)$(datadir)/goverlay/data/mangohud-next/`; verify with `make DESTDIR=/tmp/goverlay-pkg-test install` that `data/mangohud-next/themes/horizontal-clean/` files are copied.

## 2. Theme Discovery & Config Composition

- [x] 2.1 Add `TConfigManager.GetMangoHudNextUserThemesDir` in `configmanager.pas` (and constants if needed in `constants.pas`) resolving `<GoverlayConfigDir>/mangohud-next/themes`; verify path respects `$XDG_CONFIG_HOME` / test isolation.
- [x] 2.2 Create `mangohud_next_themes.pas` (and register in `goverlay.lpi`) implementing `TMangoHudNextTheme`, `TMangoHudNextThemeRegistry` (scanning built-in + user roots with user override, `theme.json` parsing + fallback, and `ExtractMangoHudNextHudSection` stripping any `options:` block).
- [x] 2.3 Extend `TMangoHudNextConfig` in `mangohud_next_config.pas` with `ActiveTheme: string` persisted under `[Meta] ActiveTheme` in `mangohud-next.conf`, clearing `ActiveTheme` in `SetDefaults`/`ApplyPreset`/`ApplyColorTheme`, and composing user `options:` + theme `hud:` in `GenerateYaml` (with graceful fallback to Builder Mode if the theme is missing on disk).
- [x] 2.4 Add logic tests in `tests/logic/logic_test_cases.pas` covering theme discovery, user-override precedence, missing `theme.json` fallback, defensive `hud:` extraction ignoring `options:`, `ActiveTheme` round-trip persistence, `ApplyPreset`/`ApplyColorTheme` clearing `ActiveTheme`, and missing-theme fallback; verify `lazbuild tests/logic/logic_tests.lpr && ./tests/logic/logic_tests` passes.

## 3. Presets Tab Themes Strip & Sub-tab Guidance

- [x] 3.1 Wrap `FPresetsWrapper` on `FPresetTab` in `mangohud_next_ui.pas` inside a `TScrollBox` (like tabs 1–5) and add the `Themes` section below `Color Theme` with `Themes` header, `Browse All (N) →` button, and up to 3 wide aspect-fit preview cards (`DrawCardChrome`), promoting `ActiveTheme` to slot 0 when not in the first 3 featured themes.
- [x] 3.2 Wire `SelectTheme(const AThemeId: string)` and `EditThemeInYaml(const AThemeId: string)` in `mangohud_next_ui.pas`, updating `YAML` tab status text and displaying a discreet Theme Mode info banner on `Visual`, `Performance`, `Metrics`, and `Extras` while keeping all controls enabled.

## 4. Master-Detail Theme Gallery Dialog & GUI Tests

- [x] 4.1 Create `mangohud_next_themes_dialog.pas` (and register in `goverlay.lpi`) implementing `TMangoHudNextThemesDialog` with search `TEdit`, category filter pills (`All`, `Horizontal`, `Vertical`, `Minimal`, `User`), scrollable theme list, large dark aspect-fit preview viewport, metadata display, and `Apply Theme`, `Edit in YAML`, and `Open User Themes Folder` buttons.
- [x] 4.2 Add GUI tests in `tests/gui/gui_test_cases.pas` covering the `Presets` Themes strip, active theme promotion to slot 0, Theme Mode info banner visibility on managed sub-tabs, and Gallery Dialog search/filter/apply/`Edit in YAML` transitions; verify `lazbuild tests/gui/gui_tests.lpr && ./tests/gui/gui_tests` passes.

## 5. Integration & Build Verification

- [x] 5.1 Build `goverlay.lpi` with `lazbuild` and run both `tests/logic/logic_tests` and `tests/gui/gui_tests`, confirming zero errors and all test suites passing.
