# Spec Delta

## MODIFIED Requirements

### Requirement: Themes mural grouped by category with real previews
The `Themes` tab SHALL render every discovered theme as a card in a scrollable mural grouped under counted category headers (`Horizontal · <n>`, `Vertical · <n>`, `Minimal · <n>`, `User · <n>`). Each card SHALL show its real preview (`preview.png`, placeholder when absent) contain-fit — never cropped or stretched — inside a matte preview frame, with the preview area height sized per section (short and wide for `Horizontal`, tall for `Vertical`, medium for `Minimal`/`User`), plus name, creator/source metadata and category. The pinned `Stock` hero card SHALL show an enlarged matte-framed preview. The active theme's card SHALL carry the `Active` badge and selection highlight, and `Stock` SHALL be pinned first under `All` and under matching searches.

#### Scenario: Fresh open shows categorized mural with Stock pinned
- **WHEN** the user opens the `Themes` tab with no search text and `All` selected
- **THEN** GOverlay shows the `Stock` hero card pinned first with its enlarged preview, followed by counted theme sections under their category headers, each card with its real preview sized to its section, and the active theme highlighted with its `Active` badge

#### Scenario: Active theme is identifiable from any category view
- **WHEN** a YAML theme (or `Stock` in Builder Mode) is active and the user switches category filters on `Themes`
- **THEN** that theme's card remains visibly marked active wherever it appears, with no separate summary strip needed

#### Scenario: Missing preview falls back to placeholder
- **WHEN** a theme folder has no `preview.png`
- **THEN** its mural card renders a placeholder preview with the theme's name from the folder, and remains selectable like any other card

### Requirement: Mural search and category filtering
The `Themes` mural SHALL provide a text search field and category filter chips (`All`, `Horizontal`, `Vertical`, `Minimal`, `User`) on a single toolbar row, with the search field flexing to fill the available width between its left edge and the chips/folder action; search text and the selected category SHALL narrow the visible cards together (AND), empty category sections SHALL be hidden, and a query matching nothing SHALL show an explicit no-results state instead of a blank tab.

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
Each mural card SHALL offer an `Edit in YAML` secondary action with the existing conversion semantics as a subtle ghost button in the card footer (vertically centered on the pinned `Stock` hero card), and the mural toolbar SHALL offer `Open User Themes Folder` right-aligned on the same row as the search field and chips; neither SHALL replace click-to-apply as the primary card interaction.

#### Scenario: Edit in YAML from a card converts to manual YAML
- **WHEN** the user activates `Edit in YAML` on a theme card (or on `Stock`)
- **THEN** GOverlay writes the composed/live YAML, enables Custom YAML mode, and switches to the `Settings` tab showing that YAML

#### Scenario: Opening the user themes folder from the mural
- **WHEN** the user activates `Open User Themes Folder` on the `Themes` tab
- **THEN** GOverlay ensures `<GoverlayConfigDir>/mangohud-next/themes/` exists on disk and opens it in the system file manager
