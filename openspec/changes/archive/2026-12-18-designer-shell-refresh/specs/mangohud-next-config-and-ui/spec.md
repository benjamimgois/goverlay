# Spec Delta

## ADDED Requirements

### Requirement: Unified Designer visual tokens and control styling
The `Designer` tab SHALL render toolbar, palette, quick-action, segment, and inspector controls from one token source shared with canvas painting, in both dark and light themes. Designer buttons and inputs SHALL show the same radius, hover, and visible focus treatment as the rest of GOverlay instead of native widget defaults.

#### Scenario: Dark theme Designer uses unified styling
- **WHEN** the user opens the `Designer` tab in the dark theme
- **THEN** panels, buttons, inputs, and canvas grid/selection share the same dark tokens with no hardcoded divergent surfaces

#### Scenario: Light theme Designer remains fully legible
- **WHEN** the user switches GOverlay to the light theme with the Designer open
- **THEN** every Designer control and the canvas grid/selection remain visible and consistent, with no dark-only hardcoded colors

### Requirement: Segmented pill controls for level and zoom
The Inspector level selector and the canvas zoom selector SHALL render as segmented pills whose active option is filled (not bold-only text), updating immediately when selection level or zoom mode changes by any input (click, keyboard, mouse wheel).

#### Scenario: Selecting a chip fills the Chip segment
- **WHEN** the user clicks a chip on the canvas
- **THEN** the Inspector segment shows Chip as the filled active pill and the chip's Basic group

#### Scenario: Mouse wheel zoom updates the zoom pill
- **WHEN** the user zooms with the mouse wheel over the canvas
- **THEN** the zoom selector leaves the Fit state and shows the current percentage mode without stale button states

### Requirement: Dot-grid canvas with single-accent selection and dimensions
The `Designer` canvas SHALL draw a dot grid (theme-aware) over the viewport, SHALL outline the current selection in one accent color at every hierarchy level, and SHALL paint a `W × H` dimension label for window and section selections using the already-measured element sizes.

#### Scenario: Window selection uses the common accent
- **WHEN** the user selects a window (no section selected)
- **THEN** its outline uses the same accent color as chip/row/section outlines, with a dimension label showing the window's pixel size

#### Scenario: Dot grid follows the theme
- **WHEN** the canvas repaints in the light theme
- **THEN** the dot grid remains visible against the light viewport background

### Requirement: Hex color fields paired with swatches
Every hex color field in the Inspector (Section background, Section accent color, Chip color, Chip background) SHALL be paired with a color swatch button that stays two-way synced: picking a color rewrites the hex text, and editing the hex text updates the swatch.

#### Scenario: Picking a section background color updates the hex field
- **WHEN** the user picks a color from the Section background swatch
- **THEN** the adjacent hex field shows the picked color and the section repaints with it after autosave

#### Scenario: Typing a hex value updates the swatch
- **WHEN** the user types a valid hex color into a paired field
- **THEN** the swatch beside it shows that color

### Requirement: Advanced settings as collapsible sections
Each Inspector level's advanced controls SHALL be grouped under a collapsible section header (chevron and label) instead of a standalone checkbox, preserving the existing collapsed-by-default behavior and persisted expanded state.

#### Scenario: Expanding Advanced reveals the former controls
- **WHEN** the user activates the Advanced section header for the Chip level
- **THEN** chip format/background/precision/columns/unit/alignment/separator/exec controls become visible under it, and collapsing the header hides them again with the choice persisted across restarts
