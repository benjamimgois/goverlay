# Spec Delta

## ADDED Requirements

### Requirement: Per-cell border edges with color and thickness

Each Designer chip SHALL carry optional border edges (`top`, `bottom`,
`left`, `right`, any combination) with a border color and thickness.
Compiled YAML SHALL emit scalar/list `border` plus color/thickness when
set, no border keys when unset, and thickness scaled like other spacing
values. Borders coexist independently with right-side separators.

#### Scenario: Single-edge border compiles to scalar

- **WHEN** a chip has only the top border edge selected
- **THEN** its compiled YAML cell contains `border: top` and no border list

#### Scenario: Multiple edges compile to a list

- **WHEN** a chip has top and bottom edges selected
- **THEN** its compiled YAML cell contains `border: [top, bottom]` with
  both edges listed

#### Scenario: Border color and thickness are emitted and scaled

- **WHEN** a chip has a border color and thickness set inside a section
  scaled 1.5x
- **THEN** the compiled YAML contains `border_color` and the thickness
  multiplied by the composed window×section scale

#### Scenario: No border keeps YAML unchanged

- **WHEN** a chip has no border edges selected (existing layouts)
- **THEN** its compiled YAML contains no `border`, `border_color`, or
  `border_thickness` keys and is identical to pre-change output

#### Scenario: Border is edited in the Chip Inspector

- **WHEN** the user selects a chip in `Designer`
- **THEN** the Chip Inspector shows labeled controls for each border edge,
  a paired color field, and a thickness field, and toggling an edge
  redraws the canvas chip with that edge in the chosen color/thickness

#### Scenario: Border coexists with right separator

- **WHEN** a chip has both a right border edge and a character separator
  configured
- **THEN** the compiled YAML contains both the `border` edge and the
  existing `separator_right`/`separator_char` keys unchanged
