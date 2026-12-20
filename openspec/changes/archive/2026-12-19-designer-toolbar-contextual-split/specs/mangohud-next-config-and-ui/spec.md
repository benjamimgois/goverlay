# Spec Delta

## MODIFIED Requirements

### Requirement: Searchable atomic chip palette and canvas composition
The `Designer` tab SHALL provide a searchable, categorized palette of atomic chips covering Performance, GPU, CPU & RAM, System/Extras metrics, and layout widgets (`Frametime Graph`, `Progress Bar`, `Text`, `Icon`, `Horizontal Divider`, `Vertical Separator`, `Spacer`, `Custom Exec`), supporting click and drag-and-drop insertion. Chips SHALL appear in catalog order with each category header above its items and categories SHALL be collapsible; dragging a chip SHALL show a visible insertion indicator at the drop position. Each palette item SHALL be a card showing the chip title, a short description, a sample rendered value, and a role-color accent derived from the chip's default color. When the same metric already appears in the Designer document, its card SHALL show how many times it is present, kept current as the document changes. The palette SHALL include, in its search row alongside the search field and match counter, a view-mode control toggling the palette between list and grid (tile) layouts, with the active mode visibly highlighted; the chosen mode SHALL persist across restarts and SHALL default to grid. No palette view-mode control SHALL be shown in the global Designer toolbar.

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

### Requirement: WYSIWYG canvas with resolution reference and quick anchors
The `Designer` canvas SHALL render windows, sections, accent bars, and chips with mock telemetry scaled to a reference display resolution—auto-detected from the active display by default, with a selector to force standard or custom `W×H` resolutions—and SHALL provide 3×3 quick anchor controls (`↖ ↑ ↗ / ← · → / ↙ ↓ ↘`) to position any selected window. The canvas SHALL open on the currently active theme's layout (generally Stock) rather than a blank document, SHALL support Fit/100% zoom and panning, and SHALL highlight the selection at every hierarchy level including rows. Zoom SHALL be presented as one joined segment (Fit | actual percent) with −/+ steppers, showing exactly one percentage value at a time: the percent segment SHALL display the current zoom percentage and SHALL be the active segment in percent mode (including exactly 100%), SHALL display `100%` while in Fit, and activating it SHALL set the zoom to 100%; no second zoom readout SHALL be shown in the bottom status bar. The Designer top toolbar SHALL place document and history controls at the left, the canvas-reference selector and zoom group centered over the canvas area, and the autosave status at the right, and at narrow widths SHALL hide secondary adornments (steppers, selector label) before hiding primary controls or clipping.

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

#### Scenario: Wheel zoom to a non-round percentage is shown truthfully
- **WHEN** the user zooms the canvas with the mouse wheel to 143%
- **THEN** the zoom segment's percent entry displays `143%` and is highlighted, while Fit is not highlighted and no second percentage is shown

#### Scenario: Percent segment jumps to actual pixels
- **WHEN** the user activates the percent segment while zoomed to 143%
- **THEN** the canvas renders at exactly 100% and the segment displays `100%` highlighted

#### Scenario: Zoom steppers leave Fit into percent mode
- **WHEN** the canvas is in Fit zoom and the user activates the zoom `+` stepper
- **THEN** the canvas leaves Fit mode at a percent zoom above the fit scale and the percent segment shows that percentage

#### Scenario: Zoom group stays centered over the canvas when the palette collapses
- **WHEN** the user collapses or hides the chip palette
- **THEN** the canvas-reference and zoom group re-center over the widened canvas area instead of staying offset by the former palette width

#### Scenario: Autosave status reflects pending and saved states
- **WHEN** the user edits the layout and the debounced autosave runs
- **THEN** the toolbar's right-anchored status shows a pending state while the save is outstanding and a saved state with the save time afterwards

