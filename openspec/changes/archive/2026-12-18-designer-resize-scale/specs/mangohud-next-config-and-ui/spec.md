# Spec Delta

## ADDED Requirements

### Requirement: Window and Section scale factor
Each Designer window and section SHALL carry a uniform scale factor (default 1.0) persisted in the layout document and copied by clone/assign. Effective chip font size, section padding/gaps, and window section gaps SHALL be the stored values multiplied by the composed window×section scale (window gap by window scale only).

#### Scenario: Legacy layout loads at scale 1
- **WHEN** a layout JSON written before this change is loaded
- **THEN** every window and section scale is 1.0 and the canvas renders exactly as before

#### Scenario: Scaled section renders larger chips
- **WHEN** a section scale is set to 1.5 and the canvas repaints
- **THEN** that section's chips, padding, and gaps render 1.5× larger than at scale 1.0, while sibling sections are unchanged

### Requirement: Border and corner drag resizing
Dragging the border or corner handles of the selected window or section SHALL adjust that level's scale uniformly, clamped to 0.5–3.0 and snapped to 0.05 steps, with a resize cursor over handles. One drag SHALL produce exactly one undo step. Dragging chips or moving windows outside handle zones SHALL behave as before.

#### Scenario: Dragging a window corner scales its contents
- **WHEN** a window is selected and the user drags its bottom-right corner outward
- **THEN** the window scale increases (contents grow proportionally) and a single Undo restores the pre-drag scale

#### Scenario: Chip drag still reorders
- **WHEN** the user drags a chip by its interior (not a border handle of the selected section)
- **THEN** the chip is reordered as before and no scale changes

### Requirement: Scale baked into compiled YAML
YAML compilation SHALL bake scale into runtime values: chip `font_size` SHALL be emitted as the effective font size (chip font size, or the global options font size when inheriting) multiplied by window×section scale, and section padding/gaps and window section gap SHALL be emitted scaled. At scale 1.0 the compiled YAML SHALL be identical to pre-change output.

#### Scenario: Scaled window compiles larger font sizes
- **WHEN** a window scale is 2.0 (section scale 1.0) and YAML is compiled
- **THEN** its chips emit `font_size` values twice their effective base size

#### Scenario: Scale 1 output unchanged
- **WHEN** all window/section scales are 1.0 and YAML is compiled
- **THEN** no new `font_size` entries appear for inheriting chips and spacing values match the stored values

### Requirement: Inspector scale percentage
The Window and Section Basic groups SHALL each provide a `Scale %` spin (50–300%) two-way synced with border dragging: dragging updates the spin, and editing the spin rescales the element on canvas.

#### Scenario: Spin reflects drag result
- **WHEN** the user finishes dragging a section corner to scale 1.45
- **THEN** the Section Basic `Scale %` shows 145

#### Scenario: Spin edit rescales without dragging
- **WHEN** the user sets a window's `Scale %` to 80
- **THEN** the window's contents render at 0.8× and the value persists in the layout document
