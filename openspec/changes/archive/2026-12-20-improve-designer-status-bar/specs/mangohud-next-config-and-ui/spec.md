# Spec Delta

## MODIFIED Requirements

### Requirement: WYSIWYG canvas with resolution reference and quick anchors
The `Designer` canvas SHALL render windows, sections, accent bars, and chips with mock telemetry scaled to a reference display resolution—auto-detected from the active display by default, with a selector to force standard or custom `W×H` resolutions—and SHALL provide 3×3 quick anchor controls (`↖ ↑ ↗ / ← · → / ↙ ↓ ↘`) to position any selected window. The canvas SHALL open on the currently active theme's layout (generally Stock) rather than a blank document, SHALL support Fit/100% zoom and panning, and SHALL highlight the selection at every hierarchy level including rows. Zoom SHALL be presented as one joined segment (Fit | actual percent) with −/+ steppers, showing exactly one percentage value at a time: the percent segment SHALL display the current zoom percentage and SHALL be the active segment in percent mode (including exactly 100%), SHALL display `100%` while in Fit, and activating it SHALL set the zoom to 100%; no second zoom readout SHALL be shown in the bottom status bar. The Designer top toolbar SHALL place document and history controls at the left and the canvas-reference selector and zoom group centered over the canvas area, and at narrow widths SHALL hide secondary adornments (steppers, selector label) before hiding primary controls or clipping. The autosave status SHALL NOT be shown in the top toolbar; it lives in the bottom status footer (see Live-change status disclosure).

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
- **THEN** the status footer's live indicator shows a pending state while the save is outstanding and a saved state with the save time afterwards, and the top toolbar shows no autosave status

### Requirement: Live-change status disclosure
The `Designer` status footer SHALL be the single source for save state: it SHALL show a pending/saving indication while a debounced autosave is outstanding and a saved indication with the save time after it completes, and it SHALL NOT present a static "applied live" claim that ignores that state. When Custom YAML mode is active, the footer SHALL instead show the short canonical warning that Designer edits are not saved to the HUD, with the full explanation in its hint. The Designer tab SHALL persist the Palette/Props panel visibility and global-sidebar collapsed state across restarts.

#### Scenario: User is told edits are already live
- **WHEN** the user edits any Designer element with Custom YAML disabled
- **THEN** after the debounced save completes the footer shows the saved state (with save time) and no separate Apply step is needed in the Designer

#### Scenario: Custom YAML warning is unambiguous
- **WHEN** Custom YAML mode is active and the user edits a Designer element
- **THEN** the footer shows the short Custom YAML warning (not a saved/live claim) and its hint explains that edits are not saved to the HUD

#### Scenario: Panel state survives a restart
- **WHEN** the user collapses the Palette (or the global sidebar) in the Designer and restarts GOverlay
- **THEN** the Designer reopens with the same collapsed/expanded state

### Requirement: Designer canvas Labels/Values text modes
The `Designer` canvas SHALL render metric chips in one of two editor text modes: `Labels` (catalog title, e.g. `GPU Power`) as the default, or `Values` (mock telemetry example, e.g. `185 W`). A segmented toggle in the status footer, introduced by a visible `Canvas text:` label, SHALL switch modes, and pressing Ctrl+T while the Designer is the active page (and no text-entry control has focus) SHALL toggle the mode; the choice SHALL persist across restarts. Non-metric chips SHALL render as before in both modes.

#### Scenario: Fresh canvas identifies chips by name
- **WHEN** the user opens the Designer with default settings and a GPU Power chip is on the canvas
- **THEN** the chip displays `GPU Power` (its catalog name), not `185 W`

#### Scenario: Values mode restores mock telemetry display
- **WHEN** the user switches the footer toggle to `Values`
- **THEN** metric chips display their mock example values again across the whole canvas

#### Scenario: Ctrl+T toggles the canvas text mode
- **WHEN** the Designer is the active page, no text-entry control has focus, and the user presses Ctrl+T
- **THEN** the canvas switches between Labels and Values and the footer toggle reflects the new mode

#### Scenario: Mode choice survives a restart
- **WHEN** the user selects `Values`, restarts GOverlay, and reopens the Designer
- **THEN** the canvas still shows mock values and the toggle reflects `Values`

## ADDED Requirements

### Requirement: Designer status footer composition
The Designer status footer SHALL lay out its contents responsively at any canvas width: an elastic selection breadcrumb at left (empty levels hidden, active level in accent bold, full segment text in hints, click selects the level only on populated segments), the Canvas text toggle after the breadcrumb, a flexible live-status label (overflow truncates with full text in its hint), read-only document counts (`N win · N sec · N rows · N chips`) updated on document mutations, and the restore-theme action only when the document is empty. The footer SHALL have a 1px top divider matching the toolbar. Zoom, canvas resolution, undo/redo and preview state SHALL NOT be duplicated in the footer.

#### Scenario: Narrow canvas does not clip footer controls
- **WHEN** the Designer canvas is narrowed (palette/inspector expanded or window shrunk)
- **THEN** breadcrumb segments shrink first, the live label truncates with its full text in the hint, and toggle/counts/restore remain fully visible and clickable

#### Scenario: Counts track the document
- **WHEN** the user inserts or deletes chips in the Designer document
- **THEN** the footer counts update to the new window/section/row/chip totals without a restart

#### Scenario: Breadcrumb shows only the populated path
- **WHEN** only a window is selected
- **THEN** only the window segment is visible (accent bold), the other three segments are hidden, and clicking the window segment selects window level
