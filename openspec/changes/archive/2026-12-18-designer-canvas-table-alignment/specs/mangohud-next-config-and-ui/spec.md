# Spec Delta

## MODIFIED Requirements

### Requirement: Hover floating chip tag
While the mouse hovers a chip without dragging, the canvas SHALL draw a floating tag above that chip combining its name and example value (`GPU Power · 185 W`, emphasis following the representation not currently shown) and its rendered dimensions as `W × H`. The tag SHALL be hidden when name and value are identical, and SHALL NOT appear during chip/window drags.

#### Scenario: Hovering a metric chip shows name and example
- **WHEN** the user moves the mouse over a GPU Power chip in Labels mode
- **THEN** a floating tag appears above the chip showing its example value `185 W` together with its name

#### Scenario: Hover tag shows chip dimensions
- **WHEN** the user hovers a chip in either editor text mode
- **THEN** the floating tag also shows the chip's rendered width and height as `W × H`

#### Scenario: No tag during drag
- **WHEN** the user drags a chip across the canvas
- **THEN** no hover tag is shown for the duration of the drag

## ADDED Requirements

### Requirement: Table-aligned chip layout on canvas
The canvas SHALL lay out chips using the engine's table model for any column count (counting `colspan`): each column's width is its widest span-1 cell, a spanning cell's excess width goes to its last spanned column, and section width is the sum of column widths plus gaps. Text inside a cell SHALL follow the chip's `align` state (default, left, center, right).

#### Scenario: Label-value values share the section right edge
- **WHEN** a section contains label→value rows such as `Load`, `Temp / Power`, and `VRAM` paired with metric chips
- **THEN** all value cells share the same right edge at the section's right inner edge, regardless of each label's length

#### Scenario: Chip align moves text inside its cell
- **WHEN** the user sets a value chip's Alignment to Left, Center, or Right
- **THEN** the chip text sits at the left, center, or right of its cell respectively, and changing the property visibly moves the text

#### Scenario: Default alignment follows engine column rule
- **WHEN** a value chip's Alignment is Default
- **THEN** its text sits at the left in the first column and flush right in later columns, matching the engine, and the exported YAML omits `align` for that chip

#### Scenario: Long single-chip row inflates its column
- **WHEN** a section contains a long single-chip row such as a CPU name above label→value rows
- **THEN** the first column widens to that chip's width, pushing the value cells right, as in the live preview

#### Scenario: Negative row gap tightens row spacing
- **WHEN** the user sets a section's Row gap below zero in the Designer
- **THEN** canvas rows move closer together by that amount (never overlapping), matching the engine, and the control is visible in the Section Basic group without expanding Advanced

#### Scenario: Three-column section aligns by column
- **WHEN** a section's widest row spans three columns (e.g. a name chip with `colspan` 2 beside another chip)
- **THEN** cells align by column across rows instead of sequential flow

### Requirement: Editor-visible chip rectangles
The Designer canvas SHALL draw every chip as a visible rectangle in the editor, sized to the chip's table cell, including spacer chips. Chip rectangles SHALL distinguish the selected chip from unselected ones, and SHALL NOT appear in exported preview images.

#### Scenario: Chip pieces are legible in the editor
- **WHEN** the user views a section on the canvas
- **THEN** each chip, including spacers, renders as a rectangle showing its width and height, with gaps between adjacent pieces

#### Scenario: Preview export stays rectangle-free
- **WHEN** the user saves a preset and its `preview.png` is rendered
- **THEN** the exported image contains no chip rectangles, even though the editor shows them
