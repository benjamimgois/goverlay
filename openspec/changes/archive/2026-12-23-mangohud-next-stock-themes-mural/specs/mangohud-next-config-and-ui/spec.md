# Spec Delta: mangohud-next-config-and-ui

## ADDED Requirements

### Requirement: Bundled Stock layout themes
GOverlay SHALL ship four bundled editable Stock layout themes (`stock-basic`, `stock-full`, `stock-horizontal`, `stock-fps-only`) under `data/mangohud-next/themes/`, each containing `theme.json` (with category `stock`), `layout.json`, `theme.yml`, and `preview.png`, and using dynamic GPU/CPU metric bindings.

#### Scenario: Bundled Stock themes are discovered and editable
- **WHEN** GOverlay loads the bundled MangoHud Next theme registry
- **THEN** `Basic` (`stock-basic`), `Full` (`stock-full`), `Basic Horizontal` (`stock-horizontal`), and `FPS Only` (`stock-fps-only`) are discovered under the `stock` category with `IsEditable = true`

#### Scenario: Legacy Stock selection migrates to Basic
- **WHEN** a persisted configuration has an empty `ActiveTheme` or legacy `'__stock__'`
- **THEN** GOverlay resolves the active theme to `stock-basic` (`Basic`) without breaking existing user configurations

### Requirement: Smooth animated mural filter transitions
Switching category filters or search queries on the `Themes` mural SHALL animate visible card transitions smoothly (hiding outgoing cards, sliding staying cards to their new grid coordinates, and sliding in newly visible cards), except when `GOVERLAY_TEST=1` is active where cards snap immediately to their final positions.

#### Scenario: Switching filter animates cards smoothly
- **WHEN** the user selects a different category filter chip in normal interactive mode
- **THEN** outgoing cards hide cleanly, staying cards slide to their new grid positions, and newly visible cards slide into place

#### Scenario: Automated tests snap without animation delay
- **WHEN** `GOVERLAY_TEST=1` is set and the user switches category filters
- **THEN** all cards snap immediately to their final visibility and grid coordinates

## MODIFIED Requirements

### Requirement: Themes mural grouped by category with real previews
The `Themes` tab SHALL render every discovered theme as a card in a scrollable mural grouped under counted category headers in the order: `Stock · <n>`, `User · <n>` (omitted when no user themes match), `Vertical · <n>`, and `Horizontal · <n>`. The mural SHALL scroll by mouse wheel regardless of which card child is under the cursor, and SHALL show an always-visible vertical scrollbar whose thumb size and range track the full content height. Each card SHALL show its real preview (`preview.png`, placeholder when absent) contain-fit — never cropped or stretched — inside a matte preview frame, with the preview area height sized per section (short and wide for `Horizontal`, tall for `Vertical`, medium for `Stock`/`User`), plus name, creator/source metadata and category. Card density SHALL adapt to the available width (about 240px minimum card width). The active theme's card SHALL carry the `Active` badge and selection highlight, and card widgets SHALL persist across filter and search changes without reloading preview images from disk.

#### Scenario: Fresh open shows categorized mural with Stock pinned
- **WHEN** the user opens the `Themes` tab with no search text and `All` selected
- **THEN** GOverlay shows the `Stock` section first with the four classic layout cards (`Basic`, `Full`, `Basic Horizontal`, `FPS Only`), followed by `User` (if user themes exist), `Vertical`, and `Horizontal`, with the active theme highlighted with its `Active` badge

#### Scenario: User section appears directly below Stock when user themes exist
- **WHEN** at least one user-created theme exists in `<GoverlayConfigDir>/mangohud-next/themes/`
- **THEN** the `User` section is rendered immediately below `Stock` and above `Vertical`

#### Scenario: Active theme is identifiable from any category view
- **WHEN** a theme is active and the user switches category filters on `Themes`
- **THEN** that theme's card remains visibly marked active wherever it appears, with no separate summary strip needed

#### Scenario: Missing preview falls back to placeholder
- **WHEN** a theme folder has no `preview.png`
- **THEN** its mural card renders a placeholder preview with the theme's name from the folder, and remains selectable like any other card

### Requirement: Clicking a mural card applies the theme immediately
Activating a mural card — by click or by navigation confirm (Enter / gamepad south) — SHALL apply that theme immediately through the existing theme-application semantics (editable themes, including all four `Stock` themes, load `layout.json` into `Designer`; YAML-only themes enter Theme Mode), trigger the debounced `MangoHud.yml` recompilation, and be undoable in `Designer`. No separate Apply step SHALL be required on this tab.

#### Scenario: Clicking an editable theme card loads it into Designer
- **WHEN** the user clicks any editable theme card (including `Basic`, `Full`, `Basic Horizontal`, or `FPS Only`)
- **THEN** GOverlay applies the theme, loads its `layout.json` into the `Designer` canvas, highlights its card as active, and recompiles `MangoHud.yml` via autosave

#### Scenario: Clicking a YAML-only theme card enters Theme Mode
- **WHEN** the user clicks a YAML-only theme card
- **THEN** GOverlay composes `MangoHud.yml` from the user's `options:` plus the theme's `windows:`/`hud:`, persists the active theme ID, and marks the card active

#### Scenario: Clicking the pinned Stock card returns to Builder Mode
- **WHEN** a YAML theme is active and the user clicks a `Stock` layout card (such as `Basic`)
- **THEN** GOverlay applies that Stock theme's `layout.json` into `Designer`, recompiles `MangoHud.yml`, and marks that card active

### Requirement: Mural search and category filtering
The `Themes` mural SHALL provide a text search field and category filter chips (`All`, `Stock`, `Vertical`, `Horizontal`, `Minimal`, `User`) on a single toolbar row, with the search field flexing to fill the available width; search text and the selected category SHALL narrow visible cards together (AND), `Minimal` SHALL match themes tagged `minimal`, empty sections SHALL be hidden, and zero matches SHALL show an explicit no-results state.

#### Scenario: Filtering by category shows only that section
- **WHEN** the user selects the `Vertical` or `Stock` chip
- **THEN** only matching theme cards are visible, under their section header, with other sections hidden

#### Scenario: Minimal filter matches minimal-tagged themes
- **WHEN** the user selects the `Minimal` chip
- **THEN** themes tagged `minimal` (such as `FPS Only`, `Basic Horizontal`, `Minimal Stack`, `Compact Ribbon`) remain visible

#### Scenario: Searching narrows by text and category together
- **WHEN** the user types a query (e.g. `fps`) and a category is selected
- **THEN** only cards matching both the query and the category remain visible

#### Scenario: No matches shows an empty state
- **WHEN** the search/filter combination matches no theme
- **THEN** GOverlay shows a no-results message in place of the mural rather than a blank panel

### Requirement: Mural card and toolbar secondary actions
Each mural card SHALL offer an `Edit YAML` secondary action with the existing conversion semantics as a subtle ghost button in the card footer, and the mural toolbar SHALL offer `Open User Themes Folder` right-aligned on the same row as the search field and chips; neither SHALL replace click-to-apply as the primary card interaction.

#### Scenario: Edit in YAML from a card converts to manual YAML
- **WHEN** the user activates `Edit YAML` on any theme card (including a `Stock` theme card)
- **THEN** GOverlay writes the composed/live YAML, enables Custom YAML mode, and switches to the `Settings` tab showing that YAML

#### Scenario: Opening the user themes folder from the mural
- **WHEN** the user activates `Open User Themes Folder` on the `Themes` tab
- **THEN** GOverlay ensures `<GoverlayConfigDir>/mangohud-next/themes/` exists on disk and opens it in the system file manager
