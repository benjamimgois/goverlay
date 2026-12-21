# Spec Delta

## MODIFIED Requirements

### Requirement: Three-tab MangoHud Next UI architecture
GOverlay SHALL organize MangoHud Next configuration into three sub-tabs: `Themes` for browsing and selecting themes from a categorized mural; `Designer` for visual HUD layout composition, starter-layout and palette document actions, and per-element color editing; and `Settings` for the full engine options, hardware overrides, blacklist, live HUD toggle, and opt-in manual YAML editing.

#### Scenario: Entering MangoHud Next displays Presets, Designer and Settings tabs
- **WHEN** the user activates the MangoHud Next engine
- **THEN** GOverlay displays only the `Themes`, `Designer`, and `Settings` sub-tabs with `Themes` active by default

#### Scenario: Presets tab exposes editable layout and color theme cards
- **WHEN** the user views the `Themes` sub-tab
- **THEN** GOverlay displays the search field, category filters, and the categorized theme mural — and no activation toggle, layout-preset cards, color-theme cards, or active-theme strip

#### Scenario: Selecting a preset card updates Designer and YAML
- **WHEN** the user applies a starter layout in `Designer`
- **THEN** GOverlay replaces the current Designer document with the starter layout (clearing any active theme selection), refreshes `Designer` and `Settings`, and triggers debounced `MangoHud.yml` compilation

#### Scenario: Always a theme selected in the Themes field
- **WHEN** no YAML-only theme is active, including after clicking `Clear` or selecting the `Stock` theme
- **THEN** GOverlay displays the `Stock` card as the active (pinned) card in the mural, customizable in `Designer`

## REMOVED Requirements

### Requirement: Presets tab Themes strip and active theme promotion
**Reason**: Superseded by the Themes mural — the strip, `Browse All` button and modal entry point existed only to reach the gallery, which is now the tab itself.
**Migration**: Theme browsing/selection happens on the `Themes` tab mural (see ADDED "Themes mural"); the active theme is shown by the highlighted card + `Active` badge, and returning to Builder Mode is applying the pinned `Stock` card.

### Requirement: Master-Detail Theme Gallery dialog
**Reason**: Superseded by the Themes mural — the modal master-detail dialog duplicated what a full subtab can show at once (previews for every theme, grouped by category).
**Migration**: Search, category filters, previews and actions move to the mural on the `Themes` tab (see ADDED requirements); `Edit in YAML` becomes a per-card secondary action and `Open User Themes Folder` a toolbar action, with unchanged semantics. The "Designer toolbar has no gallery/picker duplication" behavior is preserved by the ADDED "Theme selection lives only on the Themes tab" requirement.

## ADDED Requirements

### Requirement: Themes mural grouped by category with real previews
The `Themes` tab SHALL render every discovered theme as a card in a scrollable mural grouped under category headers (`Horizontal`, `Vertical`, `Minimal`, `User`), each card showing an aspect-fit real preview (`preview.png`, placeholder when absent), name, creator/source metadata and category. The active theme's card SHALL carry the `Active` badge and selection highlight, and `Stock` SHALL be pinned first under `All` and under matching searches.

#### Scenario: Fresh open shows categorized mural with Stock pinned
- **WHEN** the user opens the `Themes` tab with no search text and `All` selected
- **THEN** GOverlay shows the `Stock` card pinned first, followed by theme sections under their category headers, each card with its real preview, and the active theme highlighted with its `Active` badge

#### Scenario: Active theme is identifiable from any category view
- **WHEN** a YAML theme (or `Stock` in Builder Mode) is active and the user switches category filters on `Themes`
- **THEN** that theme's card remains visibly marked active wherever it appears, with no separate summary strip needed

#### Scenario: Missing preview falls back to placeholder
- **WHEN** a theme folder has no `preview.png`
- **THEN** its mural card renders a placeholder preview with the theme's name from the folder, and remains selectable like any other card

### Requirement: Clicking a mural card applies the theme immediately
Activating a theme card on the `Themes` mural SHALL apply that theme immediately through the existing theme-application semantics (editable themes load `layout.json` into `Designer`, YAML-only themes enter Theme Mode, `Stock` returns to Builder Mode), trigger the debounced `MangoHud.yml` recompilation, and be undoable in `Designer`. No separate Apply step SHALL be required on this tab.

#### Scenario: Clicking an editable theme card loads it into Designer
- **WHEN** the user clicks a theme card whose theme includes `layout.json`
- **THEN** GOverlay applies the theme, loads its layout into the `Designer` canvas, highlights its card as active, and recompiles `MangoHud.yml` via autosave

#### Scenario: Clicking a YAML-only theme card enters Theme Mode
- **WHEN** the user clicks a YAML-only theme card
- **THEN** GOverlay composes `MangoHud.yml` from the user's `options:` plus the theme's `hud:`, persists the active theme ID, and marks the card active

#### Scenario: Clicking the pinned Stock card returns to Builder Mode
- **WHEN** a YAML theme is active and the user clicks the pinned `Stock` card
- **THEN** GOverlay clears the active YAML theme selection, returns to Builder Mode preserving the current Designer document, and marks the `Stock` card active

### Requirement: Mural search and category filtering
The `Themes` mural SHALL provide a text search field and category filter chips (`All`, `Horizontal`, `Vertical`, `Minimal`, `User`); search text and the selected category SHALL narrow the visible cards together (AND), empty category sections SHALL be hidden, and a query matching nothing SHALL show an explicit no-results state instead of a blank tab.

#### Scenario: Filtering by category shows only that section
- **WHEN** the user selects the `Vertical` chip
- **THEN** only vertical theme cards are visible, under their section header, with other sections hidden

#### Scenario: Searching narrows by text and category together
- **WHEN** the user types a query (e.g. `stock`) and a category is selected
- **THEN** only cards matching both the query (name/creator/description, including `Stock` for `stock`/`default`/`mangohud`/`flightlessmango`) and the category remain visible

#### Scenario: No matches shows an empty state
- **WHEN** the search/filter combination matches no theme
- **THEN** GOverlay shows a no-results message in place of the mural rather than a blank panel

### Requirement: Mural card and toolbar secondary actions
Each mural card SHALL offer an `Edit in YAML` secondary action with the existing conversion semantics, and the mural toolbar SHALL offer `Open User Themes Folder`; neither SHALL replace click-to-apply as the primary card interaction.

#### Scenario: Edit in YAML from a card converts to manual YAML
- **WHEN** the user activates `Edit in YAML` on a theme card (or on `Stock`)
- **THEN** GOverlay writes the composed/live YAML, enables Custom YAML mode, and switches to the `Settings` tab showing that YAML

#### Scenario: Opening the user themes folder from the mural
- **WHEN** the user activates `Open User Themes Folder` on the `Themes` tab
- **THEN** GOverlay ensures `<GoverlayConfigDir>/mangohud-next/themes/` exists on disk and opens it in the system file manager

### Requirement: Theme selection lives only on the Themes tab
Theme selection SHALL occur only on the `Themes` mural; `Designer` and `Settings` SHALL NOT contain theme pickers, gallery buttons, or a `Browse All` control.

#### Scenario: Designer and Settings have no theme picker
- **WHEN** the user views the `Designer` or `Settings` sub-tab
- **THEN** no theme-selection control is shown, while the currently applied theme (chosen on `Themes`) is what the canvas/YAML reflect

### Requirement: Starter layout and palette are Designer document actions
`Designer` SHALL offer applying a starter layout and applying a color palette as operations on the current document: starter layout replaces the document and clears the active theme selection; apply-palette recolors the current document's elements. Neither SHALL be presented as modifying the selected theme.

#### Scenario: Starter layout starts a new document in Designer
- **WHEN** the user applies a starter layout in `Designer` while a theme is active
- **THEN** the canvas shows the starter layout as the current document, the active theme selection is cleared (back to `Stock`/Builder semantics), and the change is undoable

#### Scenario: Apply-palette recolors the current document
- **WHEN** the user applies a palette in `Designer`
- **THEN** the current document's element colors update to the palette on the canvas and in the compiled YAML (for document-based rendering), undoably
