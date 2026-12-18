# Spec Delta

## ADDED Requirements

### Requirement: Designer canvas Labels/Values text modes
The `Designer` canvas SHALL render metric chips in one of two editor text modes: `Labels` (catalog title, e.g. `GPU Power`) as the default, or `Values` (mock telemetry example, e.g. `185 W`). A segmented toggle in the status footer SHALL switch modes, and the choice SHALL persist across restarts. Non-metric chips SHALL render as before in both modes.

#### Scenario: Fresh canvas identifies chips by name
- **WHEN** the user opens the Designer with default settings and a GPU Power chip is on the canvas
- **THEN** the chip displays `GPU Power` (its catalog name), not `185 W`

#### Scenario: Values mode restores mock telemetry display
- **WHEN** the user switches the footer toggle to `Values`
- **THEN** metric chips display their mock example values again across the whole canvas

#### Scenario: Mode choice survives a restart
- **WHEN** the user selects `Values`, restarts GOverlay, and reopens the Designer
- **THEN** the canvas still shows mock values and the toggle reflects `Values`

### Requirement: Hover floating chip tag
While the mouse hovers a chip without dragging, the canvas SHALL draw a floating tag above that chip combining its name and example value (`GPU Power · 185 W`, emphasis following the representation not currently shown). The tag SHALL be hidden when name and value are identical, and SHALL NOT appear during chip/window drags.

#### Scenario: Hovering a metric chip shows name and example
- **WHEN** the user moves the mouse over a GPU Power chip in Labels mode
- **THEN** a floating tag appears above the chip showing its example value `185 W` together with its name

#### Scenario: No tag during drag
- **WHEN** the user drags a chip across the canvas
- **THEN** no hover tag is shown for the duration of the drag

### Requirement: Preview and anchoring keep mock-value semantics
Preset preview rendering SHALL always use mock example values regardless of the editor text mode, and anchored-window recalculation SHALL always measure with mock values, so neither preview images nor window positions change when the editor mode toggles.

#### Scenario: Preview image ignores Labels mode
- **WHEN** the user saves a preset while the editor is in Labels mode
- **THEN** the generated `preview.png` shows mock values (e.g. `185 W`), not chip names

#### Scenario: Toggling mode does not move anchored windows
- **WHEN** the user switches between Labels and Values with anchored windows on the canvas
- **THEN** window positions remain unchanged (only editor text/measurement presentation changes)
