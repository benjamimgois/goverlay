# Tasks

## 1. Themes tab shell (rename + mural replacing Presets/strip/modal)

- [x] 1.1 Rename first subtab caption `Presets` → `Themes` in `TMangoHudNextUiHelper` construction (`mangohud_next_ui.pas:632`), keeping tab index/tag and default-active behavior; verify by launching the Next UI and confirming `Themes`/`Designer`/`Settings` with Themes active
- [x] 1.2 Replace `BuildPresetsTab` contents: remove Layout cards, Color Theme cards and the active-theme strip/`Browse All` card; build the mural toolbar (search field, category chips `All`/`Horizontal`/`Vertical`/`Minimal`/`User`, `Open User Themes Folder` button) and grouped card sections; verify the tab shows only search/filters + theme cards — no activation toggle, no layout/color rows, no strip
- [x] 1.3 Retire the modal path: remove `BrowseThemesBtnClick` construction of `TMangoHudNextThemesDialog` (unit retired or left unused per project convention after grep confirms no other references); verify by grep and a clean build that no modal gallery entry point remains

## 2. Mural rendering (registry, previews, grouping, responsive grid)

- [x] 2.1 Render one card per `FThemeRegistry` theme (incl. user-local precedence): aspect-fit real `preview.png` with placeholder fallback, name, creator/source metadata, category; pinned `Stock` card first under `All`; verify fresh open shows grouped sections (Horizontal, Vertical, Minimal, User) with previews and the active theme highlighted + `Active` badge
- [x] 2.2 Implement responsive column reflow in the existing scroll-box resize path (`PresetsWrapperPaint`/`PresetsScrollBoxResize` family): cards re-grid on width change, sections stack, page scrolls; verify at minimum window size no card overlaps/clips its preview or labels and the active highlight tracks theme changes made elsewhere (Designer/gallery-free paths)
- [x] 2.3 Ensure a theme without `preview.png`/`theme.json` still renders a named placeholder card and stays selectable (existing graceful-fallback scenario); verify with a temp user theme folder missing optional files

## 3. Mural interactions (search/filter, click-apply, secondary actions)

- [x] 3.1 Wire search + category chips with AND semantics (reusing the dialog's matching incl. `Stock` aliases `stock`/`default`/`mangohud`/`flightlessmango`), hiding empty sections and showing a no-results state; verify: `Vertical` chip shows only vertical cards, query `stock` surfaces the pinned card, and a nonsense query shows the empty state instead of a blank tab
- [x] 3.2 Make card click apply immediately via existing `SelectTheme` (editable → loads `layout.json` to Designer; YAML-only → Theme Mode composition; `Stock` → Builder Mode), with debounced autosave and undo push; verify each of the three cases updates the active highlight, persisted `ActiveTheme`, compiled `MangoHud.yml`, and that one Designer Undo restores the prior document
- [x] 3.3 Add per-card `Edit in YAML` secondary action (existing `EditThemeInYaml` semantics: composed YAML written, Custom YAML enabled, switch to Settings) and toolbar `Open User Themes Folder` (existing ensure-folder + open semantics); verify both from the mural, incl. `Edit in YAML` on the pinned `Stock` card

## 4. Starter actions relocate to Designer

- [x] 4.1 Surface starter-layout in Designer's palette header reusing `SelectPreset` (replaces document, clears `ActiveTheme`, undoable); verify with a theme active: applying a starter layout in Designer clears the theme to Stock/Builder semantics, updates canvas + YAML, and Undo restores
- [x] 4.2 Surface apply-palette in Designer's palette header reusing `SelectColorTheme`/`ApplyColorPalette` on the current document; verify canvas elements and compiled YAML recolor for document-based rendering, undoably
- [x] 4.3 Confirm no theme picker/`Browse All` exists in Designer or Settings (mural-only selection, incl. Designer toolbar); verify by inspecting both subtabs and grep

## 5. Strings, tests, and regression sweep

- [x] 5.1 Move renamed/new strings (`Themes` caption, category headers, search hint, card actions) through `goverlay_strings.pas` and regenerate `languages/goverlay.pot` (+ `.po`); verify no hardcoded new English strings remain in the mural builder
- [x] 5.2 Repoint GUI tests in `tests/gui/gui_test_cases.pas` from the gallery modal/Presets cards to the mural (grouped display + active badge, search/filter + empty state, click-apply editable/YAML/`Stock`, card `Edit in YAML`, Designer starter actions); verify full GUI suite passes
- [x] 5.3 Regression check, unchanged-behavior proof: for a fixed Builder config and a fixed YAML-only theme, compiled `MangoHud.yml` is identical before/after this change (diff generated file both ways); verify with `openspec validate replace-presets-with-themes-wall` passing and a manual diff
