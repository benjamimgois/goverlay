# Proposal

## Why

The MangoHud Next `Presets` tab mixes three overlapping concepts — layout
presets (which load a `layout.json` into the Designer), color themes (which
apply a palette) and YAML themes (which replace the compiled `hud:` block).
The first two do not modify the selected theme at all (layout selection
clears `ActiveTheme`; palette selection repaints a document a YAML theme
ignores), activation already lives in the side panel, and Designer/Settings
are already reachable from the top subtabs. Everything else the tab tried
to be is redundant. Its one valuable job — choosing a theme — is currently
hidden behind a `Browse All` button that opens a modal gallery. This change
promotes that gallery to the tab itself: a clean, categorized wall of theme
cards with real previews.

## What Changes

- **BREAKING** (UI surface, no config-format change): rename the first
  MangoHud Next subtab from `Presets` to `Themes`; it becomes a theme
  mural — the full-page version of the current Theme Gallery dialog.
  `Designer` (full visual editing) and `Settings` (complete engine options,
  hardware, blacklist, Custom YAML) stay as-is and remain reachable from
  the top subtabs; no in-page shortcuts to them are added.
- The mural shows one card per discovered theme (bundled + user-local,
  existing precedence), grouped under category headers (`Horizontal`,
  `Vertical`, `Minimal`, `User`) with a search field and category filter
  chips (`All`, `Horizontal`, `Vertical`, `Minimal`, `User`) on top.
  Each card renders the theme's real `preview.png` (placeholder when
  absent), name, creator/source metadata and category; the active theme
  card carries the `Active` badge and selection highlight, and `Stock`
  stays pinned first (Builder Mode) under `All` and matching searches.
- **Clicking a card applies the theme immediately** (existing
  `SelectTheme` semantics, debounced autosave, undoable): editable themes
  load their `layout.json` into the Designer document, YAML-only themes
  activate Theme Mode composition, `Stock` clears to Builder Mode. There
  is no Apply step on this tab. A per-card secondary action preserves
  `Edit in YAML` (writes composed YAML, enables Custom YAML, switches to
  `Settings`), and the toolbar keeps `Open User Themes Folder`.
- Remove from the first tab: the Layouts row, the Color Theme row, the
  active-theme strip/`Browse All` card, and the modal Theme Gallery
  dialog itself (its search/filter/preview/apply-path logic is reused by
  the mural). No activation toggle (side panel only) and no quick-parameter
  mirrors (Settings only) are added.
- The starter-layout and apply-palette actions currently behind those rows
  move to `Designer` as document operations (starter layout replaces the
  current document and clears the theme selection; apply-palette recolors
  the current document) — presented as editing, never as modifying a theme.
- Keep all existing behavior underneath: theme discovery/precedence, Theme
  Mode composition (`options:` + theme `hud:`), Builder Mode compilation,
  debounced autosave to `MangoHud.yml`, and Designer editing are unchanged.
  No changes to `mangohud-next.conf` or `mangohud-next-layout.json`.

## Capabilities

### New Capabilities

<!-- None. This is a reorganization of an existing surface, not a new durable capability. -->

### Modified Capabilities

- `mangohud-next-config-and-ui`: the three-subtab architecture becomes
  `Themes` / `Designer` / `Settings`; the Themes tab is a categorized
  mural with immediate click-to-apply; the "Presets tab Themes strip" and
  the modal Theme Gallery dialog requirements are removed (superseded by
  the mural); starter-layout/palette actions become Designer document
  operations. Theme discovery, Theme Mode composition, YAML compilation,
  autosave and Designer requirements are unchanged.

## Impact

- Code: `mangohud_next_ui.pas` (`BuildPresetsTab` replaced by the mural
  builder reusing `FThemeRegistry`, `ReloadThemes`, `SelectTheme`,
  `EditThemeInYaml`, `BrowseThemesBtnClick`'s dialog plumbing),
  the theme gallery dialog unit (`TMangoHudNextThemesDialog` — search,
  filter and preview-rendering logic reused or retired as the mural
  absorbs it), `CreateTab('Presets', 0)` caption. Starter actions surface
  in Designer reusing `SelectPreset`/`SelectColorTheme`. No
  `overlayunit.pas` changes (side-panel toggle untouched).
- Specs: delta only in `mangohud-next-config-and-ui` (2 REMOVED
  requirements with migration to the mural, 1 MODIFIED architecture
  requirement, ADDED mural/apply/search/starter-action requirements). No
  other capability specs are touched.
- Compatibility: persisted state (`mangohud-next.conf`,
  `mangohud-next-layout.json`, active theme ID) and compiled
  `MangoHud.yml` output are byte-for-byte unchanged for the same choices;
  only the tab label, arrangement and where theme browsing lives change.
- Translations: `Presets` caption and new mural labels (category headers,
  search hint, card actions) need `goverlay_strings.pas` entries and
  `.po`/`.pot` regeneration.
- Tests: GUI test cases in `tests/gui/gui_test_cases.pas` that open the
  gallery modal or reference the Presets cards need repointing to the
  mural (search/filter/click-apply, `Stock` pin, `Edit in YAML` card
  action).
