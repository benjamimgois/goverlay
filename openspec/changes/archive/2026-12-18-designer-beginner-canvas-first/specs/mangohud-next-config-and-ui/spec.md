# Spec Delta

## MODIFIED Requirements

### Requirement: Master-Detail Theme Gallery dialog
Activating `Browse All` from the `Presets` sub-tab SHALL open a Theme Gallery modal dialog with text search, category filter controls (`All`, `Horizontal`, `Vertical`, `Minimal`, `User`), a scrollable theme list, and a detail pane showing an aspect-fit preview, metadata, and `Apply Theme`, `Edit in YAML`, and `Open User Themes Folder` actions. The `Designer` toolbar SHALL NOT duplicate this action.

#### Scenario: Filtering and searching themes in the gallery
- **WHEN** the user enters a search query or selects a category filter in the Theme Gallery dialog
- **THEN** the theme list updates to show only themes matching both the search text and the selected category

#### Scenario: Applying an editable theme loads it into Designer
- **WHEN** the user clicks `Apply Theme` for a theme that includes `layout.json`
- **THEN** GOverlay loads `layout.json` into the `Designer` canvas, closes the gallery, and recompiles `MangoHud.yml`

#### Scenario: Converting an active or gallery theme to manual YAML editing
- **WHEN** the user clicks `Edit in YAML` for a theme in the Theme Gallery dialog
- **THEN** GOverlay writes the composed YAML (`options:` plus the theme's `hud:`), enables Custom YAML mode, closes the gallery, and switches to the `Settings` tab focusing the Custom YAML editor

#### Scenario: Opening the user themes folder
- **WHEN** the user clicks `Open User Themes Folder` in the Theme Gallery dialog
- **THEN** GOverlay ensures `<GoverlayConfigDir>/mangohud-next/themes/` exists on disk and opens it in the system file manager

#### Scenario: Designer toolbar does not duplicate gallery or preset pickers
- **WHEN** the user views the `Designer` sub-tab
- **THEN** no `Browse All` button, layout-preset combo, or color-theme combo is shown, because preset and color selection lives only on the `Presets` sub-tab

### Requirement: Searchable atomic chip palette and canvas composition
The `Designer` tab SHALL provide a searchable, categorized palette of atomic chips covering Performance, GPU, CPU & RAM, System/Extras metrics, and layout widgets (`Frametime Graph`, `Progress Bar`, `Text`, `Icon`, `Horizontal Divider`, `Vertical Separator`, `Spacer`, `Custom Exec`), supporting drag-and-drop and double-click insertion into the active section. Chips SHALL appear in catalog order with each category header above its items and categories SHALL be collapsible; dragging a chip SHALL show a visible insertion indicator at the drop position.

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

### Requirement: WYSIWYG canvas with resolution reference and quick anchors
The `Designer` canvas SHALL render windows, sections, accent bars, and chips with mock telemetry scaled to a reference display resolution—auto-detected from the active display by default, with a selector to force standard or custom `W×H` resolutions—and SHALL provide 3×3 quick anchor controls (`↖ ↑ ↗ / ← · → / ↙ ↓ ↘`) to position any selected window. The canvas SHALL open on the currently active theme's layout (generally Stock) rather than a blank document, SHALL support Fit/100% zoom and panning, and SHALL highlight the selection at every hierarchy level including rows.

#### Scenario: Changing resolution recalculates anchored window coordinates
- **WHEN** a window is placed using a quick anchor and the user switches the canvas resolution override (e.g., from `1920×1080` to `2560×1440`)
- **THEN** GOverlay recalculates that window's `[x, y]` coordinates to preserve its anchored corner or edge alignment

#### Scenario: Auto-detect resolution option uses active display dimensions
- **WHEN** the canvas resolution selector is set to `Auto`
- **THEN** GOverlay uses the detected primary display dimensions as the canvas coordinate space

#### Scenario: Canvas opens on the active theme, never blank
- **WHEN** the user opens the `Designer` tab with Stock (or another theme) active
- **THEN** the canvas shows that theme's editable layout immediately, ready to drag, delete, and adjust

#### Scenario: Zooming keeps small chips readable
- **WHEN** the user switches the canvas to 100% zoom or scrolls the mouse wheel over the canvas
- **THEN** the layout renders at the zoomed scale with panning available, instead of shrinking all text to fit the screen

#### Scenario: Deleting everything offers restoring the active theme
- **WHEN** the user deletes all windows so the canvas becomes empty
- **THEN** GOverlay shows an empty-canvas message with an action to restore the active theme's layout

### Requirement: Contextual Inspector and Undo/Redo history
The `Designer` tab SHALL provide a contextual Inspector displaying a 4-level selection breadcrumb (`Window › Section › Row › Chip`) whose segments select that hierarchy level, editable properties for the selected element only, reorder controls, and Undo/Redo history for layout edits. Every editable field SHALL have a visible label. The Inspector SHALL present a Basic group for the selected level (Window: anchor, direction, background; Section: color, padding, separator; Chip: text, color, font size) with the remaining existing controls under a collapsed Advanced disclosure.

#### Scenario: Undo and Redo revert and restore layout edits
- **WHEN** the user moves or deletes a chip and triggers Undo followed by Redo
- **THEN** the Designer restores the previous document state on Undo and reapplies the edit on Redo, recompiling `MangoHud.yml` each time

#### Scenario: Selecting a chip shows chip properties, prominently labeled
- **WHEN** the user clicks a chip on the canvas
- **THEN** the Inspector shows the Chip basic group (text, color, font size) with a visible label on every field, and section/window properties are not shown until that level is selected

#### Scenario: Typing in a field creates one undo step
- **WHEN** the user types a multi-character value into an Inspector text field
- **THEN** a single Undo restores the value from before the edit began, instead of one undo step per character

## ADDED Requirements

### Requirement: Designer keyboard editing
The `Designer` canvas SHALL support keyboard editing without the mouse: Ctrl+Z/Ctrl+Y undo/redo, Delete removes the selection, and arrow keys move the current selection within its parent.

#### Scenario: Delete key removes the selected chip
- **WHEN** a chip is selected on the canvas and the user presses Delete
- **THEN** the chip is removed from its row and the deletion can be undone with Ctrl+Z

#### Scenario: Arrow keys move the selection
- **WHEN** a chip is selected and the user presses an arrow key
- **THEN** the chip moves in that direction within its row/section and the canvas and Inspector stay in sync

### Requirement: Live-change status disclosure
The `Designer` tab SHALL state near the editing surface that changes are applied live via debounced autosave (unless Custom YAML mode is active), and SHALL persist the Palette/Props panel visibility and global-sidebar collapsed state across restarts.

#### Scenario: User is told edits are already live
- **WHEN** the user edits any Designer element with Custom YAML disabled
- **THEN** the status line indicates the change is applied live and no separate Apply step is needed in the Designer

#### Scenario: Panel state survives a restart
- **WHEN** the user collapses the Palette (or the global sidebar) in the Designer and restarts GOverlay
- **THEN** the Designer reopens with the same collapsed/expanded state
