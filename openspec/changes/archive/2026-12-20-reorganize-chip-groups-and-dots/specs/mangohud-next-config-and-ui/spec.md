# Spec Delta

## MODIFIED Requirements

### Requirement: Searchable atomic chip palette and canvas composition

The `Designer` tab SHALL provide a searchable, categorized palette of atomic chips covering Performance, GPU, CPU & RAM, Engine & Display, System/Extras metrics, and layout widgets (`Frametime Graph`, `Progress Bar`, `Text`, `Icon`, `Horizontal Divider`, `Vertical Separator`, `Spacer`, `Custom Exec`), supporting click and drag-and-drop insertion. Chips SHALL appear grouped by category in canonical order (Performance, GPU, CPU & RAM, Engine & Display, System & Extras, Widgets & Layout, Uncategorized when present) with each category header above its items and categories SHALL be collapsible, every group collapsed by default except Performance; dragging a chip SHALL show a visible insertion indicator at the drop position. Each palette item SHALL be a card showing the chip title, a short description, a sample rendered value, and a role dot in a fixed group colour (Performance red, Engine & Display amber, GPU green, VRAM/GTT memory purple, CPU blue, RAM pink, System & Extras slate, data widgets cyan, layout widgets slate), stable across colour-theme switches and independent of the sample colour. When the same metric already appears in the Designer document, its card SHALL show how many times it is present, kept current as the document changes. The palette SHALL include, in its search row alongside the search field and match counter, a view-mode control toggling the palette between list and grid (tile) layouts, with the active mode visibly highlighted; the chosen mode SHALL persist across restarts and SHALL default to grid. No palette view-mode control SHALL be shown in the global Designer toolbar. In addition to the built-in catalog, the palette SHALL offer runtime-discovered MangoHud Next metrics (see the `mangohud-next-metric-discovery` capability) as ordinary metric chips in their inferred categories (Uncategorized, last, only when inference yields none), visually flagged while pending-new and indistinguishable from built-in chips once seen and inserted.

#### Scenario: Dragging a chip into a row, between rows, or onto empty canvas

- **WHEN** the user drags a chip from the palette and drops it beside an existing chip, between two rows, or on empty canvas space
- **THEN** GOverlay inserts the chip into that row, creates a new row at the drop position, or creates a new window containing that chip, respectively

#### Scenario: Filtering the chip palette by search text

- **WHEN** the user types a metric or widget keyword into the palette search box
- **THEN** the palette filters to show only matching chips while keeping their category headers clear

#### Scenario: Palette lists Performance chips first

- **WHEN** the user opens the `Designer` tab with an empty palette search
- **THEN** the most-used Performance chips (such as FPS/GPU metrics) are visible without scrolling and every category header sits above its own chips

#### Scenario: Palette search with no matches shows an empty state

- **WHEN** the user types a palette search query that matches no chip
- **THEN** the palette shows a "no results" message instead of a blank panel

#### Scenario: Searching by description finds a chip

- **WHEN** the user searches a word that appears only in a chip's description (e.g. "hotspot")
- **THEN** that chip is shown in the filtered palette

#### Scenario: Chip already in the document shows its count

- **WHEN** the Designer document already contains a chip with the same metric and the user views the palette
- **THEN** that chip's card shows the number of existing instances, and inserting another instance updates the count

#### Scenario: Clearing the palette search

- **WHEN** the user activates the search clear control or the empty-state action
- **THEN** the search text is emptied and the full categorized palette is shown again

#### Scenario: Switching palette view mode from the search row

- **WHEN** the user activates the grid segment of the palette view-mode control in the search row
- **THEN** palette chips render as two-column tiles with that segment highlighted, and activating the list segment renders full-width cards instead

#### Scenario: Palette view mode persists and defaults to grid

- **WHEN** the user restarts GOverlay after switching the palette to list, or opens the Designer on a fresh installation without ever switching
- **THEN** the palette renders in the persisted mode, or in grid mode when no mode was ever saved

#### Scenario: Discovered metric chip is offered and flagged

- **WHEN** the user opens the `Designer` palette while discovered metrics are pending-new
- **THEN** those chips appear in their inferred categories with a visible new flag, and are searchable by title, key, and description like built-in chips

#### Scenario: Discovered chip inserts like a built-in chip

- **WHEN** the user inserts a discovered metric chip onto the canvas
- **THEN** it behaves as an ordinary metric chip (presence count, inspector editing, YAML compilation) and its new flag clears

#### Scenario: Engine context chips live in Engine & Display

- **WHEN** the user opens the `Designer` palette
- **THEN** Engine, Vulkan Driver, Resolution, Refresh FPS, HDR and Anti-Lag appear under Engine & Display (not Performance), and CPU Model and Governor appear under CPU & RAM (not System & Extras)

#### Scenario: Role dots are group-coded

- **WHEN** the user views the palette in either colour theme
- **THEN** FPS shows a red dot, Engine an amber dot, GPU Load a green dot, VRAM Used a purple dot, CPU Load a blue dot, RAM Used a pink dot, OS a slate dot, and the Frametime Graph a cyan dot, regardless of each chip's sample colour

#### Scenario: Group order is canonical

- **WHEN** the user opens the `Designer` palette with an empty search
- **THEN** category headers appear as Performance, GPU, CPU & RAM, Engine & Display, System & Extras, Widgets & Layout (followed by Uncategorized only when a discovery could not be categorized), in both list and grid modes, with every group collapsed by default except Performance
