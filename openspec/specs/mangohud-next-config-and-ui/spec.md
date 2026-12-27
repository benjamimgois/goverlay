# mangohud-next-config-and-ui Specification

## Purpose

Defines Strategy A persistence, YAML compilation to `MangoHud.yml`, opt-in Custom YAML editing, and the 3-tab modular UI (`Presets`, `Designer`, `Settings`) for configuring `mangohud-next` in Goverlay 2.2.

## Requirements

### Requirement: Strategy A state persistence and YAML compilation
GOverlay SHALL persist structured MangoHud Next options in `mangohud-next.conf` and visual Designer layouts in `mangohud-next-layout.json` inside Goverlay's configuration directory, compiling both into valid YAML at `$XDG_CONFIG_HOME/MangoHud/MangoHud.yml` (falling back to `~/.config/MangoHud/MangoHud.yml` when `XDG_CONFIG_HOME` is unset or empty).

#### Scenario: Saving Next settings writes both state and MangoHud.yml
- **WHEN** the user modifies a layout in `Designer` or an option in `Settings` and the debounced autosave (or explicit save) runs
- **THEN** GOverlay updates `mangohud-next.conf`, `mangohud-next-layout.json`, and writes the compiled YAML configuration to `$XDG_CONFIG_HOME/MangoHud/MangoHud.yml` (or `~/.config/MangoHud/MangoHud.yml`)

#### Scenario: Reloading Next UI restores persisted state
- **WHEN** GOverlay opens the MangoHud Next view after a restart
- **THEN** GOverlay loads `mangohud-next.conf` and `mangohud-next-layout.json` (or initializes defaults if absent) and synchronizes the `Designer` and `Settings` tabs without parsing arbitrary external YAML structures

### Requirement: Valid mangohud-next YAML schema output
The YAML compiler SHALL emit a valid `mangohud-next` configuration containing `options:` (`font`, `font_size`, `fps_limit`, `output`, `no_display`, `cpu_sensor`, `remember_focus`, `blacklist`) and top-level `windows:` with `position`, `background`, nested section `table` entries, and `rows` of supported cells (`text`, `icon`, `value`, `format`, `graph`, `progress`, `exec`).

#### Scenario: Single-window layout emits hud_table or single window with options
- **WHEN** a single-window sectioned layout is configured with GPU, CPU, RAM, and FPS metrics, progress bars, or graphs
- **THEN** the generated YAML includes the `options` map and top-level `windows` (not deprecated `hud.windows`) with valid nested `table` structures, section styling (`padding`, `col_gap`, `row_gap`, `background_color`, `separator`), and metric cells with `color`, `font_size`, `align`, `colspan`, `truncate`, and `value_reserve`

#### Scenario: Multi-Window preset emits hud.windows list
- **WHEN** the Designer document contains two or more windows at different canvas coordinates
- **THEN** the generated YAML emits top-level `windows` with multiple window entries each specifying `position`, `background`, and section `table` rows

#### Scenario: Blacklist entries are emitted as a YAML string list
- **WHEN** the user configures one or more blacklisted executable names for MangoHud Next in `Settings`
- **THEN** the generated YAML includes `options.blacklist` as a valid YAML sequence of non-empty executable strings

### Requirement: Opt-in Custom YAML manual editing mode
The `Settings` tab SHALL expose a compact `Advanced YAML` card with an `Open YAML Editor...` button that opens a dedicated syntax-highlighted YAML editor modal (`Custom YAML Mode` toggle, `Apply YAML`, `Reset to Default`, `Open in External Editor`, `Close`) to edit `MangoHud.yml` without structured saves overwriting manual edits.

#### Scenario: Opening standalone YAML editor from Settings or Themes
- **WHEN** the user clicks `Open YAML Editor...` in `Settings` or `Edit YAML` on a theme card in `Themes`
- **THEN** GOverlay opens the standalone YAML editor modal populated with `MangoHud.yml` (or live compiler output), syntax-highlighted for the active Dark or Light theme

#### Scenario: Enabling Custom YAML preserves manual edits
- **WHEN** the user enables `Custom YAML Mode` in the YAML editor modal, edits `MangoHud.yml`, and clicks `Apply YAML`
- **THEN** GOverlay writes the editor text directly to `MangoHud.yml` and skips overwriting `MangoHud.yml` from `Designer` or `Settings` autosave until `Custom YAML Mode` is disabled or reset

#### Scenario: Disabling Custom YAML restores compiler output
- **WHEN** the user disables `Custom YAML Mode` or clicks `Reset to Default` in the YAML editor modal
- **THEN** GOverlay recompiles `MangoHud.yml` from `mangohud-next.conf` and `mangohud-next-layout.json` and refreshes the editor contents

### Requirement: Live D-Bus HUD visibility control and hot-reload preview
While a `mangohud-next` preview or server is running, saving `MangoHud.yml` SHALL leverage `mangohud-next`'s automatic file-watch reload without restarting the preview process, and the `Settings` tab SHALL provide `Live HUD Control` buttons (`Toggle HUD`, `Show`, `Hide`) invoking `mangohud-next` D-Bus commands.

#### Scenario: Saving Next config hot-reloads running preview
- **WHEN** a preview cube is already running in `Next` mode and the user saves changes in the Next UI
- **THEN** GOverlay writes the updated `MangoHud.yml` without killing or relaunching the preview cube

#### Scenario: Live Toggle HUD invokes D-Bus control
- **WHEN** the user clicks `Toggle HUD`, `Show`, or `Hide` in `Settings` while `mangohud-next` is available
- **THEN** GOverlay invokes `mangohud-next toggle_hud`, `mangohud-next show_hud`, or `mangohud-next hide_hud` respectively

### Requirement: Drop-in MangoHud Next theme discovery
GOverlay SHALL discover MangoHud Next themes from two directories using an identical per-theme folder structure: the bundled `data/mangohud-next/themes/<theme-id>/` directory and the user-local `<GoverlayConfigDir>/mangohud-next/themes/<theme-id>/` directory. Each theme folder SHALL contain `theme.yml` and/or `layout.json` and optional `theme.json` metadata and `preview.png` image, with user-local themes overriding bundled themes of the same ID.

#### Scenario: Discovering bundled and user-local themes
- **WHEN** GOverlay scans bundled and user-local theme directories
- **THEN** GOverlay lists all valid themes from both roots, marks themes with `layout.json` as editable Designer templates and `theme.yml`-only themes as YAML-only, marks user-local themes with a user source indicator, and gives user-local themes precedence on ID collision

#### Scenario: Graceful fallback when optional theme metadata or preview is absent
- **WHEN** a theme folder contains a valid `layout.json` or `theme.yml` but omits `theme.json` or `preview.png`
- **THEN** GOverlay still loads the theme using the folder name as its display title and renders a placeholder preview

### Requirement: Theme Mode options-and-hud composition
When a YAML-only MangoHud Next theme is active and `CustomYaml` mode is disabled, GOverlay SHALL compose `MangoHud.yml` from `Settings` `options:` and the theme's window layout emitted as top-level `windows:`, applying global Scale, Position, and Active GPU overrides non-destructively without mutating theme files on disk.

#### Scenario: Applying a theme preserves user options
- **WHEN** the user has configured personal `options:` values in `Settings` and applies a YAML-only theme (whether written with `windows:` or legacy `hud.windows:`)
- **THEN** GOverlay writes `MangoHud.yml` containing the user's `options:` block followed by top-level `windows:` from the theme, leaves the original theme file untouched on disk, and persists the active theme ID in `mangohud-next.conf`

#### Scenario: Theme YAML containing an accidental options block is sanitized
- **WHEN** a YAML-only theme file includes an `options:` section in addition to `hud:` or `windows:`
- **THEN** GOverlay strips or ignores the theme's `options:` section and emits only the user-managed `options:` block alongside the theme's `windows:` block

#### Scenario: Missing active theme falls back to Builder Mode
- **WHEN** GOverlay loads `mangohud-next.conf` referencing an active YAML-only theme ID whose folder no longer exists on disk
- **THEN** GOverlay clears the missing active theme reference and falls back cleanly to compiling `mangohud-next-layout.json`

#### Scenario: Selecting a Layout or Color Theme exits Theme Mode
- **WHEN** a YAML-only theme is active and the user loads an editable preset or edits the layout in `Designer`
- **THEN** GOverlay clears the YAML-only theme override and recompiles `MangoHud.yml` from `mangohud-next-layout.json`

### Requirement: Bundled Horizontal Clean theme
GOverlay SHALL ship a built-in `horizontal-clean` theme under `data/mangohud-next/themes/horizontal-clean/` containing `theme.json`, `layout.json`, `theme.yml`, and `preview.png`, with its GPU name cell bound dynamically to `[GPU, 0, NAME]` rather than a hardcoded GPU model string.

#### Scenario: Horizontal Clean theme is available out of the box
- **WHEN** GOverlay opens the MangoHud Next `Designer` tab on a fresh installation and the user selects `Horizontal Clean`
- **THEN** the `Designer` canvas loads the editable `horizontal-clean` sections and chips with its GPU label bound to `[GPU, 0, NAME]`

### Requirement: Three-tab MangoHud Next UI architecture
GOverlay SHALL organize MangoHud Next configuration into `Themes` (categorized mural), `Designer` (visual HUD layout composition), and `Settings` (theme-independent global options, Global Scale, Global Position override, Active GPU & CPU Sensor, blacklist, Live HUD Control, and launching the standalone YAML Editor modal).

#### Scenario: Entering MangoHud Next displays Presets, Designer and Settings tabs
- **WHEN** the user activates the MangoHud Next engine
- **THEN** GOverlay displays only the `Themes`, `Designer`, and `Settings` sub-tabs with `Themes` active by default

#### Scenario: Presets tab exposes editable layout and color theme cards
- **WHEN** the user views the `Themes` sub-tab
- **THEN** GOverlay displays the search field, category filters, and the categorized theme mural — and no activation toggle, layout-preset cards, color-theme cards, or active-theme strip

#### Scenario: Selecting a preset card updates Designer and YAML
- **WHEN** the user applies a starter layout in `Designer`
- **THEN** GOverlay replaces the current Designer document with the starter layout (clearing any active theme selection), refreshes `Designer` and `Settings`, and triggers debounced `MangoHud.yml` compilation

#### Scenario: Always a theme selected in the Themes field
- **WHEN** no YAML-only theme is active, including after clicking `Clear` or selecting the `Stock` theme
- **THEN** GOverlay displays the `Stock` card as the active (pinned) card in the mural, customizable in `Designer`

#### Scenario: Settings card headers render ampersands literally
- **WHEN** the user views the `Settings` sub-tab
- **THEN** card headers display `Engine & Global Options` and `Hardware & Blacklist` without keyboard-accelerator underscores

### Requirement: Hierarchical Designer document model
GOverlay SHALL represent editable MangoHud Next HUD layouts as a 3-level hierarchy of `Windows` (with free position, section direction, gap, and optional window background/accent), `Sections` (with RGBA background, padding, gaps, accent edges, and separator), `Rows` (with optional row background and padding), and atomic `Chips`, persisted as JSON in `mangohud-next-layout.json`.

#### Scenario: Designer layout persists and restores across restarts
- **WHEN** the user arranges windows, sections, rows, and chips in the `Designer` tab and restarts GOverlay
- **THEN** GOverlay reloads `mangohud-next-layout.json` and restores the exact window positions, sections, rows, and chip properties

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

### Requirement: Contextual Inspector and Undo/Redo history
The `Designer` tab SHALL provide a contextual Inspector displaying a 4-level selection breadcrumb (`Window › Section › Row › Chip`) whose segments select that hierarchy level, editable properties for the selected element only, reorder controls, and Undo/Redo history for layout edits. Every editable field SHALL have a visible, concise label associated with its control. The Inspector SHALL present properties grouped by category — Appearance, Spacing, Text, and (where applicable) a collapsible Advanced category — with controls placed in their natural category (e.g. Section accent under Appearance, Window section gap under Spacing), and SHALL NOT hide primary appearance or spacing controls behind a generic Basic/Advanced split.

#### Scenario: Undo and Redo revert and restore layout edits
- **WHEN** the user moves or deletes a chip and triggers Undo followed by Redo
- **THEN** the Designer restores the previous document state on Undo and reapplies the edit on Redo, recompiling `MangoHud.yml` each time

#### Scenario: Selecting a chip shows chip properties, prominently labeled
- **WHEN** the user clicks a chip on the canvas
- **THEN** the Inspector shows the Chip categories (Text, Appearance, Spacing/Layout, Advanced) with a visible label on every field, and section/window properties are not shown until that level is selected

#### Scenario: Typing in a field creates one undo step
- **WHEN** the user types a multi-character value into an Inspector text field
- **THEN** a single Undo restores the value from before the edit began, instead of one undo step per character

#### Scenario: Section accent is visible without expanding Advanced
- **WHEN** the user selects a section on the canvas
- **THEN** the Inspector Appearance category shows the accent edge and accent color controls directly, with no disclosure activation required

### Requirement: Editable migration of built-in presets and bundled themes
GOverlay SHALL provide editable Designer `layout.json` templates for all built-in presets (*Default*, *FPS Only*, *Minimal Horizontal*, *Detailed*, *Multi-Window*) and all bundled themes (`horizontal-clean`, `horizontal-compact-ribbon`, `horizontal-telemetry-deck`, `horizontal-trio-cards`, `vertical-minimal-stack`, `vertical-neon-rail`, `vertical-next-telemetry`) so selecting any of them populates the `Designer` canvas for direct customization.

#### Scenario: Selecting a bundled theme loads editable chips into Designer
- **WHEN** the user selects a bundled theme such as `horizontal-trio-cards` or `vertical-next-telemetry`
- **THEN** GOverlay loads its `layout.json` into the `Designer` canvas with all windows, sections, accent bars, and chips immediately editable

### Requirement: Save as Preset user export
The `Designer` toolbar SHALL provide a `Save as Preset` action that prompts for a preset name and writes `layout.json`, compiled `theme.yml`, `theme.json`, and a rendered `preview.png` into `<GoverlayConfigDir>/mangohud-next/themes/<slug>/`, making it immediately selectable in the preset and theme pickers.

#### Scenario: Saving a custom layout as a user preset
- **WHEN** the user clicks `Save as Preset`, enters a valid name, and confirms
- **THEN** GOverlay creates `<GoverlayConfigDir>/mangohud-next/themes/<slug>/` containing `layout.json`, `theme.yml`, `theme.json`, and `preview.png` and selects the new preset

### Requirement: Debounced automatic YAML persistence
Changes made in the `Presets`, `Designer`, or `Settings` tabs SHALL trigger a debounced autosave timer that persists `mangohud-next-layout.json` and `mangohud-next.conf` and recompiles `MangoHud.yml` automatically, unless `CustomYaml` mode is active.

#### Scenario: Editing a chip autosaves and hot-reloads preview
- **WHEN** the user adds, moves, or edits a chip in the `Designer` tab while `CustomYaml` is disabled
- **THEN** after the debounce interval elapses, GOverlay persists the layout and writes `MangoHud.yml` automatically without restarting any running `pascube` preview

#### Scenario: CustomYaml mode prevents automatic overwrite
- **WHEN** `CustomYaml` mode is enabled in `Settings` and the user switches tabs or edits settings
- **THEN** GOverlay does not overwrite the manual `MangoHud.yml` file

### Requirement: Designer keyboard editing
The `Designer` canvas SHALL support keyboard editing without the mouse: Ctrl+Z/Ctrl+Y undo/redo, Delete removes the selection, and arrow keys move the current selection within its parent.

#### Scenario: Delete key removes the selected chip
- **WHEN** a chip is selected on the canvas and the user presses Delete
- **THEN** the chip is removed from its row and the deletion can be undone with Ctrl+Z

#### Scenario: Arrow keys move the selection
- **WHEN** a chip is selected and the user presses an arrow key
- **THEN** the chip moves in that direction within its row/section and the canvas and Inspector stay in sync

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
Every hex color field in the Inspector (Section background, Section accent color, Chip color, Chip background, Row background) SHALL be paired with a color swatch button placed before the hex field, staying two-way synced: picking a color rewrites the hex text preserving the full RGBA value including alpha, and editing the hex text updates the swatch. Invalid hex input SHALL be rejected in the Inspector with visible feedback and SHALL NOT be written to the document model.

#### Scenario: Picking a section background color updates the hex field
- **WHEN** the user picks a color from the Section background swatch
- **THEN** the adjacent hex field shows the picked color with its alpha channel, and the section repaints with it after autosave

#### Scenario: Typing a hex value updates the swatch
- **WHEN** the user types a valid hex color into a paired field
- **THEN** the swatch beside it shows that color

#### Scenario: Invalid hex is rejected without touching the model
- **WHEN** the user types text that is not a valid 6- or 8-digit hex color into a paired field
- **THEN** the field shows an invalid state, the document model keeps the previous color, and the canvas does not change to a fallback color

### Requirement: Advanced settings as collapsible sections
Controls that are not part of the primary Appearance, Spacing, or Text categories SHALL be grouped under a collapsible Advanced category header (chevron and label) instead of a standalone checkbox. Collapse state SHALL be independent per Inspector level, collapsed by default. Primary category controls SHALL remain visible without activating Advanced.

#### Scenario: Expanding Advanced reveals the former controls
- **WHEN** the user activates the Advanced category header for the Chip level
- **THEN** the chip exec control becomes visible under it, and collapsing the header hides it again

#### Scenario: Advanced state is independent per level
- **WHEN** the user expands Advanced on the Chip level, switches to the Section level, and restarts GOverlay
- **THEN** the Section Advanced category remains collapsed while the Chip choice is preserved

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

### Requirement: Preview and anchoring keep mock-value semantics
Preset preview rendering SHALL always use mock example values regardless of the editor text mode, and anchored-window recalculation SHALL always measure with mock values, so neither preview images nor window positions change when the editor mode toggles.

#### Scenario: Preview image ignores Labels mode
- **WHEN** the user saves a preset while the editor is in Labels mode
- **THEN** the generated `preview.png` shows mock values (e.g. `185 W`), not chip names

#### Scenario: Toggling mode does not move anchored windows
- **WHEN** the user switches between Labels and Values with anchored windows on the canvas
- **THEN** window positions remain unchanged (only editor text/measurement presentation changes)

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

### Requirement: Inspector grid layout without overlap or truncation
The Inspector SHALL lay out controls on a fixed grid with a single control height and uniform row rhythm, at most two numeric fields per row, and a minimum panel width that keeps labels and controls fully visible. Resizing the panel or the window SHALL reposition Inspector content to the new width; no control SHALL overlap another control and no label SHALL be truncated at the minimum supported window size.

#### Scenario: Narrow window keeps the full grid legible
- **WHEN** the user shrinks the main window to its minimum supported width with the Designer open
- **THEN** every Inspector label and control remains fully visible, with no overlap and no clipped text

#### Scenario: Tab order follows the visual order
- **WHEN** the user tabs through the Section Inspector from the first field
- **THEN** focus moves through fields in the same order they appear visually, and activating a field's label focuses that field

### Requirement: Segmented controls for small option sets
Inspector enum options with a small, visual option set SHALL be presented as segmented controls with the active option highlighted: Window layout direction, Section accent edge, Chip alignment, and Chip separator. Combo boxes SHALL be reserved only for option sets that do not fit segmented presentation.

#### Scenario: Changing accent edge updates the section immediately
- **WHEN** the user selects the left-bar segment for the Section accent edge
- **THEN** the segmented control highlights that option and the canvas section shows a left accent bar with the configured accent color

#### Scenario: Layout direction segment switches orientation
- **WHEN** the user selects Horizontal on the Window layout segmented control
- **THEN** the window lays out its sections horizontally on the canvas

### Requirement: Editable Row properties in the Inspector
The Row level of the Inspector SHALL expose the Row document fields — background color, padding, and column gap — where padding and column gap accept the inherit sentinel (`-1`) meaning "inherit from Section". The Row Inspector SHALL also provide working actions to move the row up/down, add a row below, and delete the row, without requiring canvas context-menu or keyboard interaction.

#### Scenario: Row padding can be set to inherit
- **WHEN** the user sets the Row padding field to `-1`
- **THEN** the row uses the section padding and the Inspector shows the value as inherited rather than as a literal negative spacing

#### Scenario: Row actions work from the Inspector
- **WHEN** the user activates the move-down action in the Row Inspector
- **THEN** the row moves below the next row on the canvas and the change is undoable

### Requirement: Functional Chip custom unit
Selecting `Custom` in the Chip unit control SHALL reveal a text field bound to the chip custom unit, and the entered unit SHALL be applied to the chip value rendering. Selecting `Auto` or `None` SHALL hide the custom unit field.

#### Scenario: Custom unit text is editable and applied
- **WHEN** the user selects Custom unit and types a unit suffix
- **THEN** the field remains visible while Custom is active and chips with that unit render values with the typed suffix

### Requirement: Inspector empty-selection state
When nothing is selected on the Designer canvas, the Inspector SHALL show a single explicit no-selection message and SHALL NOT display editable-looking property groups carrying stale values from a previous selection.

#### Scenario: Clearing selection shows the empty state
- **WHEN** the user clicks empty canvas so no element is selected
- **THEN** the Inspector shows the no-selection message and no property fields from the previous selection remain editable

### Requirement: Palette role-colour dot
Each chip card in the Designer palette SHALL show a dot coloured by the chip's hardware role with fixed colours that do not change with the active colour theme: VRAM/GTT metrics use the fixed VRAM colour, other GPU metrics the fixed GPU colour, CPU metrics the fixed CPU colour, RAM metrics the fixed RAM colour, and the engine metric the fixed engine colour. All other chips use a fixed muted grey. The sample value on the card SHALL keep the chip's own default colour, so the preview stays faithful to the chip that will be inserted.

#### Scenario: GPU chip dot follows GPU role colour
- **WHEN** the user views the palette with a colour theme active and looks at a GPU metric card (e.g. GPU Temp)
- **THEN** its dot uses the fixed GPU role colour, while its sample value keeps the chip's default (white) colour

#### Scenario: VRAM chip dot differs from GPU dot
- **WHEN** the user views a VRAM metric card (e.g. VRAM Used/Total)
- **THEN** its dot uses the fixed VRAM role colour, distinct from the GPU colour on neighbouring GPU cards

#### Scenario: Dot recolours on theme switch
- **WHEN** the user switches the active colour theme in Presets
- **THEN** palette dots keep their fixed role colours unchanged across the switch

#### Scenario: Performance chips stay neutral
- **WHEN** the user views a Performance card (e.g. FPS, Frametime)
- **THEN** its dot uses the fixed muted grey, matching its white sample value

#### Scenario: Text-role dot visible on light cards
- **WHEN** the user views the palette under the light app theme
- **THEN** text-role dots remain visible against the light card background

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

### Requirement: Classic-aligned MangoHud Next color themes with hardware vendor detection
`ApplyColorTheme` SHALL align MangoHud Next's four `Color Theme` presets (`Next Stock`, `Goverlay`, `Simple White`, `Old Afterburner`) with Classic GOverlay's palettes, including dynamic GPU and CPU hardware vendor detection for `Goverlay`.

#### Scenario: Next Stock palette matches upstream defaults
- **WHEN** the user selects `Next Stock`
- **THEN** GOverlay sets `GpuColor = '2e9762'`, `CpuColor = '2e97cb'`, `VramColor = 'ad64c1'`, `RamColor = 'c26693'`, `EngineColor = 'eb5b5b'`, and `TextColor = 'ffffff'`

#### Scenario: Goverlay palette detects GPU and CPU vendors
- **WHEN** the user selects `Goverlay`
- **THEN** GOverlay sets `EngineColor = 'c0c0c0'` and `TextColor = 'c0c0c0'`, sets `GpuColor` and `VramColor` by GPU vendor (AMD `f1003b`, NVIDIA `75b800`, Intel `01c6fe`, unknown `30bef0`), and sets `CpuColor` and `RamColor` by `/proc/cpuinfo` `vendor_id` (`AuthenticAMD` `fa8000`, `GenuineIntel` `0055ff`, unknown `30bef0`)

#### Scenario: Simple White and Old Afterburner palettes match Classic
- **WHEN** the user selects `Simple White` or `Old Afterburner`
- **THEN** `Simple White` sets all six colors (`GpuColor`, `CpuColor`, `VramColor`, `RamColor`, `EngineColor`, `TextColor`) to `'ffffff'`, and `Old Afterburner` sets all six colors to `'ff00ff'`

### Requirement: TextColor propagation to metric value cells in compiled YAML
`GenerateYaml` SHALL emit `color: "<TextColor>"` on metric `{value: ...}`, `{format: ...}`, and `{exec: ...}` cells when `TextColor` differs from `'ffffff'`, across vertical, horizontal, and multi-window layouts, while leaving `{graph: FRAMETIMES, colspan: 3}` without a `color:` key.

#### Scenario: Non-white TextColor styles metric value cells in generated YAML
- **WHEN** `Old Afterburner` (`TextColor = 'ff00ff'`), `Goverlay` (`TextColor = 'c0c0c0'`), or a custom non-white `TextColor` is active and `GenerateYaml` compiles `MangoHud.yml`
- **THEN** generated `{value: ...}`, `{format: ...}`, and `{exec: ...}` cells include `color: "<TextColor>"` across vertical, horizontal, and multi-window layouts

#### Scenario: Frametime graph cell omits unsupported color key
- **WHEN** `ShowFrametimeGraph` is enabled and `TextColor` is non-white
- **THEN** `GenerateYaml` emits `{graph: FRAMETIMES, colspan: 3}` without adding a `color:` attribute

### Requirement: Themes mural grouped by category with real previews
The `Themes` tab SHALL render every discovered theme as a card in a scrollable mural grouped under counted category headers in the order: `Stock · <n>`, `User · <n>` (omitted when no user themes match), `Vertical · <n>`, and `Horizontal · <n>`. The mural SHALL scroll by mouse wheel regardless of which card child is under the cursor, and SHALL show an always-visible vertical scrollbar whose thumb size and range track the full content height. Each card SHALL show its real preview (`preview.png`, placeholder when absent) contain-fit — never cropped or stretched — inside a matte preview frame, with the preview area height sized per section (short and wide for `Horizontal`, tall for `Vertical`, medium for `Stock`/`User`), plus name, creator/source metadata and category. Card density SHALL adapt to the available width (about 240px minimum card width). The active theme's card SHALL carry the `Active` badge and selection highlight, and card widgets SHALL persist across filter and search changes without reloading preview images from disk.

#### Scenario: Fresh open shows categorized mural with Stock pinned
- **WHEN** the user opens the `Themes` tab with no search text and `All` selected
- **THEN** GOverlay shows the `Stock` section first with the four classic layout cards (`Basic`, `Full`, `Basic Horizontal`, `FPS Only`), followed by `User` (if user themes exist), `Vertical`, and `Horizontal`, with the active theme highlighted with its `Active` badge

#### Scenario: User section appears directly below Stock when user themes exist
- **WHEN** at least one user-created theme exists in `<GoverlayConfigDir>/mangohud-next/themes/`
- **THEN** the `User` section is rendered immediately below `Stock` and above `Vertical`

#### Scenario: Active theme is identifiable from any category view
- **WHEN** a theme is active and the user switches category filters on `Themes`
- **THEN** that theme's card remains visibly marked active wherever it appears, with no separate summary strip needed

#### Scenario: Missing preview falls back to placeholder
- **WHEN** a theme folder has no `preview.png`
- **THEN** its mural card renders a placeholder preview with the theme's name from the folder, and remains selectable like any other card

### Requirement: Clicking a mural card applies the theme immediately
Activating a mural card — by click or by navigation confirm (Enter / gamepad south) — SHALL apply that theme immediately through the existing theme-application semantics (editable themes, including all four `Stock` themes, load `layout.json` into `Designer`; YAML-only themes enter Theme Mode), trigger the debounced `MangoHud.yml` recompilation, and be undoable in `Designer`. No separate Apply step SHALL be required on this tab.

#### Scenario: Clicking an editable theme card loads it into Designer
- **WHEN** the user clicks any editable theme card (including `Basic`, `Full`, `Basic Horizontal`, or `FPS Only`)
- **THEN** GOverlay applies the theme, loads its `layout.json` into the `Designer` canvas, highlights its card as active, and recompiles `MangoHud.yml` via autosave

#### Scenario: Clicking a YAML-only theme card enters Theme Mode
- **WHEN** the user clicks a YAML-only theme card
- **THEN** GOverlay composes `MangoHud.yml` from the user's `options:` plus the theme's `windows:`/`hud:`, persists the active theme ID, and marks the card active

#### Scenario: Clicking the pinned Stock card returns to Builder Mode
- **WHEN** a YAML theme is active and the user clicks a `Stock` layout card (such as `Basic`)
- **THEN** GOverlay applies that Stock theme's `layout.json` into `Designer`, recompiles `MangoHud.yml`, and marks that card active

### Requirement: Mural search and category filtering
The `Themes` mural SHALL provide a text search field and category filter chips (`All`, `Stock`, `Vertical`, `Horizontal`, `Minimal`, `User`) on a single toolbar row, with the search field flexing to fill the available width; search text and the selected category SHALL narrow visible cards together (AND), `Minimal` SHALL match themes tagged `minimal`, empty sections SHALL be hidden, and zero matches SHALL show an explicit no-results state.

#### Scenario: Filtering by category shows only that section
- **WHEN** the user selects the `Vertical` or `Stock` chip
- **THEN** only matching theme cards are visible, under their section header, with other sections hidden

#### Scenario: Minimal filter matches minimal-tagged themes
- **WHEN** the user selects the `Minimal` chip
- **THEN** themes tagged `minimal` (such as `FPS Only`, `Basic Horizontal`, `Minimal Stack`, `Compact Ribbon`) remain visible

#### Scenario: Searching narrows by text and category together
- **WHEN** the user types a query (e.g. `fps`) and a category is selected
- **THEN** only cards matching both the query and the category remain visible

#### Scenario: No matches shows an empty state
- **WHEN** the search/filter combination matches no theme
- **THEN** GOverlay shows a no-results message in place of the mural rather than a blank panel

### Requirement: Mural card and toolbar secondary actions
Each mural card SHALL offer an `Edit YAML` secondary action with the existing conversion semantics as a subtle ghost button in the card footer, and the mural toolbar SHALL offer `Open User Themes Folder` right-aligned on the same row as the search field and chips; neither SHALL replace click-to-apply as the primary card interaction.

#### Scenario: Edit in YAML from a card converts to manual YAML
- **WHEN** the user activates `Edit YAML` on any theme card (including a `Stock` theme card)
- **THEN** GOverlay writes the composed/live YAML, enables Custom YAML mode, and switches to the `Settings` tab showing that YAML

#### Scenario: Opening the user themes folder from the mural
- **WHEN** the user activates `Open User Themes Folder` on the `Themes` tab
- **THEN** GOverlay ensures `<GoverlayConfigDir>/mangohud-next/themes/` exists on disk and opens it in the system file manager

### Requirement: Theme selection lives only on the Themes tab
Theme selection SHALL occur only on the `Themes` mural; `Designer` and `Settings` SHALL NOT contain theme pickers, gallery buttons, or a `Browse All` control.

#### Scenario: Designer and Settings have no theme picker
- **WHEN** the user views the `Designer` or `Settings` sub-tab
- **THEN** no theme-selection control is shown, while the currently applied theme (chosen on `Themes`) is what the canvas/YAML reflect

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

### Requirement: Mouse wheel scrolling and visible scrollbar affordance

Scrolling the mouse wheel anywhere over the mural (toolbar excluded) SHALL
scroll the mural content, and the vertical scrollbar SHALL remain visible
whenever content exceeds the viewport, with thumb size proportional to the
visible fraction. No bottom fade, pill, or equivalent "more below" hint
SHALL be shown.

#### Scenario: Wheel over a card scrolls the mural

- **WHEN** the user rotates the mouse wheel while the cursor is over any
  theme card, preview, or section header
- **THEN** the mural scrolls by the wheel delta and the scrollbar thumb
  moves proportionally

#### Scenario: Scrollbar indicates total content height

- **WHEN** the mural content is taller than the viewport at default window
  size
- **THEN** a vertical scrollbar is visible with a thumb smaller than the
  track, growing to fill the track when the window is tall enough for all
  content

### Requirement: Keyboard and gamepad focus navigation on the mural

While the `Themes` tab is active and focus is not in a text-entry control,
arrow keys / D-Pad SHALL move a visible focus ring spatially between the
pinned Stock card and theme cards, scrolling the focused card fully into
view; Enter / gamepad confirm SHALL apply the focused card exactly like
clicking it; PgUp/PgDn SHALL scroll by page. The focus ring and hint bar
(English labels) SHALL be shown only while keyboard/gamepad navigation is
the active input mode, and SHALL hide on mouse click.

#### Scenario: Directional input moves focus and scrolls into view

- **WHEN** the user presses Down or D-Pad Down repeatedly on the `Themes`
  tab until moving past the visible rows
- **THEN** the focus ring moves card by card and the mural auto-scrolls so
  the focused card is fully visible

#### Scenario: Confirm applies the focused theme

- **WHEN** a theme card holds the focus ring and the user presses Enter (or
  gamepad south)
- **THEN** that theme is applied with the same semantics as clicking its
  card, and its `Active` badge updates

#### Scenario: Mouse use hides navigation chrome

- **WHEN** the user clicks a card with the mouse after navigating by keys
- **THEN** the theme applies and the focus ring and hint bar are hidden
  until the next directional key

### Requirement: Responsive mural density at default window sizes

The mural SHALL adapt column count and hero size to the available space:
at the default window size it SHALL show three columns, widening to four
columns on wide windows without exceeding four, and the pinned Stock hero
SHALL compact (shorter panel and preview) when the viewport height is
small, expanding again at taller heights.

#### Scenario: Three columns at default size

- **WHEN** the `Themes` tab is open at the default window size
- **THEN** theme cards lay out in three columns within each section

#### Scenario: Compact hero at low height

- **WHEN** the window height is small (default size)
- **THEN** the pinned Stock hero card is shorter than at tall window
  heights, with its preview still fully visible inside the matte frame

### Requirement: Theme-independent Global Scale override
The `Settings` tab SHALL provide a `Global Scale` control (`50%` to `200%`, default `100%`) persisted in `mangohud-next.conf` that scales `options.font_size`, per-cell `font_size`, `padding`, `col_gap`, `row_gap`, and `graph`/`progress` dimensions non-destructively during `MangoHud.yml` compilation across all themes without modifying theme files on disk.

#### Scenario: Scaling applies to both Designer and YAML-only themes without mutating theme files
- **WHEN** the user sets `Global Scale` to `150%` while any theme is active
- **THEN** `MangoHud.yml` is compiled with scaled font sizes, spacing, and widget dimensions, while `theme.yml` and `layout.json` remain unmodified and resetting to `100%` restores original sizes

### Requirement: Theme-independent Global Position override
The `Settings` tab SHALL provide an `Override Position` toggle (default disabled) with `X` and `Y` pixel coordinates persisted in `mangohud-next.conf` that overrides window `position:` in the compiled `MangoHud.yml` across all themes while preserving relative offsets in multi-window themes.

#### Scenario: Single-window and multi-window position override
- **WHEN** `Override Position` is enabled with `[120, 48]` on a multi-window theme whose original positions are `[10, 10]` and `[10, 160]`
- **THEN** the compiled `MangoHud.yml` emits `[120, 48]` for the first window and `[120, 198]` for the second window without modifying the theme on disk

#### Scenario: Disabling Override Position restores theme positions
- **WHEN** the user disables `Override Position`
- **THEN** `MangoHud.yml` uses the active theme's or Designer document's original window positions

### Requirement: Active GPU selector with ACTIVE and fixed indices
The `Settings` tab SHALL provide an `Active GPU` selector offering `ACTIVE` (auto-follow the application's GPU) and detected GPU indices `0..9`, rewriting `[GPU, <index>, ...]` metric references in the compiled `MangoHud.yml` to the selected `ACTIVE` or numeric index across both Designer layouts and YAML-only themes.

#### Scenario: Selecting ACTIVE rewrites GPU metric references non-destructively
- **WHEN** `Active GPU` is set to `ACTIVE` and a theme using `[GPU, 0, LOAD]` is compiled
- **THEN** the compiled `MangoHud.yml` emits `[GPU, ACTIVE, LOAD]` without mutating the source theme file

### Requirement: Assisted Font and CPU Sensor pickers
The `Settings` tab SHALL provide a file-browser picker (`.ttf`/`.otf`) and `Reset` button (returning to `default`) for `Font`, and a `CPU Sensor` selector populated with discovered `/sys/class/hwmon` temperature sensors (`<hwmon_name>,<tempN_input>`) alongside an `Auto` option and manual entry support.

#### Scenario: Selecting a font file and resetting to default
- **WHEN** the user picks a `.ttf` font file via `Browse...` and later clicks `Reset`
- **THEN** `Font` updates to the chosen file path on selection and reverts to `default` on `Reset`

#### Scenario: Discovering hwmon CPU temperature sensors
- **WHEN** `/sys/class/hwmon/hwmon*` exposes readable `name` and `temp*_input` entries
- **THEN** the `CPU Sensor` dropdown lists `Auto (empty)` plus discovered `<name>,<tempN_input>` candidates while allowing manual override

### Requirement: Bundled Vertical Racing Telemetry Theme
GOverlay SHALL bundle a vertical MangoHud Next theme at `data/mangohud-next/themes/vertical-racing-telemetry/` featuring a Solar Gold (`#F59E0B`) motorsport telemetry design with `theme.json`, `theme.yml`, `layout.json`, and `preview.png`.

#### Scenario: Theme discovery in Vertical section
- **WHEN** `TMangoHudNextThemeRegistry` scans `data/mangohud-next/themes/`
- **THEN** it loads `vertical-racing-telemetry` with `Name = 'PASrace'`, `Category = 'vertical'`, `IsEditable = True`, and a valid `PreviewPath` pointing to `preview.png`, appearing in the Vertical section of the Themes mural.

#### Scenario: Designer loading and YAML compilation
- **WHEN** the user selects `vertical-racing-telemetry`
- **THEN** the Designer loads its `layout.json` (Solar Gold header strip with `ENGINE_NAME` and `RESOLUTION`, hero `FPS` + `FRAMETIME` + `FRAMETIMES` graph, and `GPU`, `CPU`, `VRAM`, `RAM` sections with `progress` bars) and compiles a valid `MangoHud.yml` with top-level `windows:`.

### Requirement: Bundled Stock layout themes
GOverlay SHALL ship four bundled editable Stock layout themes (`stock-basic`, `stock-full`, `stock-horizontal`, `stock-fps-only`) under `data/mangohud-next/themes/`, each containing `theme.json` (with category `stock`), `layout.json`, `theme.yml`, and `preview.png`, and using dynamic GPU/CPU metric bindings. For `stock-full`, `layout.json` serves only as fallback metadata; selecting or refreshing `stock-full` generates the live layout dynamically via `BuildFullDesignerDoc`.

#### Scenario: Bundled Stock themes are discovered and editable
- **WHEN** GOverlay loads the bundled MangoHud Next theme registry
- **THEN** `Basic` (`stock-basic`), `Full` (`stock-full`), `Basic Horizontal` (`stock-horizontal`), and `FPS Only` (`stock-fps-only`) are discovered under the `stock` category with `IsEditable = true`

#### Scenario: Legacy Stock selection migrates to Basic
- **WHEN** a persisted configuration has an empty `ActiveTheme` or legacy `'__stock__'`
- **THEN** GOverlay resolves the active theme to `stock-basic` (`Basic`) without breaking existing user configurations

### Requirement: Smooth animated mural filter transitions
Switching category filters or search queries on the `Themes` mural SHALL animate visible card transitions smoothly (hiding outgoing cards, sliding staying cards to their new grid coordinates, and sliding in newly visible cards), except when `GOVERLAY_TEST=1` is active where cards snap immediately to their final positions.

#### Scenario: Switching filter animates cards smoothly
- **WHEN** the user selects a different category filter chip in normal interactive mode
- **THEN** outgoing cards hide cleanly, staying cards slide to their new grid positions, and newly visible cards slide into place

#### Scenario: Automated tests snap without animation delay
- **WHEN** `GOVERLAY_TEST=1` is set and the user switches category filters
- **THEN** all cards snap immediately to their final visibility and grid coordinates

### Requirement: Dynamic Full theme covers all catalog and discovered metrics
When the bundled `stock-full` (`Full`) theme is selected or refreshed, GOverlay SHALL generate its Designer document dynamically via a hybrid builder that combines curated Classic-Full-style sections (`GPU`, `VRAM`, `CPU`, per-core `CPU`, `RAM`, `Performance`, `Engine & Display`, `System & Media`) with an automatic append pass covering every remaining non-redundant metric chip in the built-in catalog and any runtime-discovered metrics from `mangohud-next`.

#### Scenario: Selecting Full includes all built-in metrics
- **WHEN** the user selects the `Full` (`stock-full`) theme on the `Themes` tab
- **THEN** GOverlay populates the `Designer` document with every non-redundant metric chip from the built-in catalog (excluding layout-only widgets and the redundant extra frametime graph chips `APP_FRAMETIMES`, `HUD_FRAMETIMES`, `REFRESH_FRAMETIMES`) and compiles `MangoHud.yml`

#### Scenario: Newly added catalog or runtime-discovered metric appears automatically
- **WHEN** a new metric chip exists in the built-in catalog or is added by runtime discovery (`get_metrics` / binary fallback) and is not placed by the curated sections
- **THEN** `BuildFullDesignerDoc` automatically appends that chip into its matching category section (or a trailing `Discovered` section when the category has no curated section)

### Requirement: Dynamic per-core CPU expansion in Full theme
The dynamically generated `stock-full` layout SHALL emit one row per detected CPU core pairing `CPU.CORE_LOAD` and `CPU.CORE_FREQ` for the host machine (or the supplied core count parameter in tests).

#### Scenario: Per-core rows match detected core count
- **WHEN** `BuildFullDesignerDoc` runs with a core count of `N` (with `N >= 1`)
- **THEN** the `CPU` section contains `N` per-core rows referencing cores `0..N-1` for both load and frequency

### Requirement: Single frametime graph with compact numeric rows in Full theme
The dynamically generated `stock-full` layout SHALL include only the primary `FRAMETIMES` graph chip, while representing `APP`, `HUD`, and `REFRESH` FPS and frametime metrics as compact numeric rows.

#### Scenario: Extra graph chips are excluded from auto-append
- **WHEN** `BuildFullDesignerDoc` runs with the full built-in catalog
- **THEN** the document contains `FRAMETIMES` as its frametime graph and does NOT auto-append `APP_FRAMETIMES`, `HUD_FRAMETIMES`, or `REFRESH_FRAMETIMES`

### Requirement: Runtime discovery refresh preserves manual Designer edits
When runtime metric discovery finishes while `stock-full` is the active theme and the user has NOT manually edited the layout in Designer, GOverlay SHALL regenerate the `stock-full` document and recompile `MangoHud.yml`. When the user edits the layout in Designer, GOverlay SHALL detach `ActiveTheme` from `stock-full` so future discovery runs do not overwrite user modifications.

#### Scenario: Active unmodified Full refreshes on new discovered metric
- **WHEN** `stock-full` is active with no user edits and runtime discovery adds a new metric
- **THEN** GOverlay rebuilds the `Designer` document via `BuildFullDesignerDoc`, updates the canvas, and recompiles `MangoHud.yml`

#### Scenario: Editing Full in Designer detaches auto-regeneration
- **WHEN** the user modifies the `stock-full` layout in `Designer` (e.g., moves, deletes, or adds a chip)
- **THEN** `ActiveTheme` is cleared from `stock-full` and subsequent runtime discovery runs leave the user's customized layout untouched

### Requirement: Bundled Afterburner vertical theme
GOverlay SHALL bundle a vertical MangoHud Next theme at `data/mangohud-next/themes/vertical-afterburner/` named `Afterburner` with `category: "vertical"`, `author: "Goverlay"`, `theme.json`, `layout.json`, `theme.yml`, and `preview.png`. It SHALL use a fully transparent background (`00000000`), component-colored rows (`GPU` `#FF8000`, `MEM` `#FF4081`, `CPU` `#00D4FF`, `RAM` `#FFD600`, `ENGINE_NAME` + `FPS` + `FRAMETIME` `#FF9800`), and a slim orange `FRAMETIMES` graph below.

#### Scenario: Theme discovery in Vertical section
- **WHEN** `TMangoHudNextThemeRegistry` scans `data/mangohud-next/themes/`
- **THEN** it loads `vertical-afterburner` with `Name = 'Afterburner'`, `Category = 'vertical'`, `IsEditable = True`, and a valid `PreviewPath` pointing to `preview.png`, appearing in the Vertical section of the Themes mural.

#### Scenario: Designer loading and YAML compilation
- **WHEN** the user selects `vertical-afterburner`
- **THEN** the Designer loads its `layout.json` and compiles a valid `MangoHud.yml` with top-level `windows:` containing transparent background (`00000000`), aligned `GPU`/`MEM`/`CPU`/`RAM`/`ENGINE_NAME`+`FPS`+`FRAMETIME` rows, and a `FRAMETIMES` graph.

### Requirement: Bundled GreenAPP vertical theme
GOverlay SHALL bundle a vertical MangoHud Next theme at `data/mangohud-next/themes/vertical-greenapp/` named `GreenAPP` with `category: "vertical"`, `author: "Goverlay"`, `theme.json`, `layout.json`, `theme.yml`, and `preview.png`. It SHALL use a compact matte dark card (`111315DB`), a `#76B900` top accent strip, and a 2-column key/value stack (`FPS`, `FRAMETIME`, divider, `GPU` load, `GPU TEMP`, `GPU POWER`, `CPU` load) with muted `#A0A6AD` labels and `#FFFFFF` values.

#### Scenario: Theme discovery in Vertical section
- **WHEN** `TMangoHudNextThemeRegistry` scans `data/mangohud-next/themes/`
- **THEN** it loads `vertical-greenapp` with `Name = 'GreenAPP'`, `Category = 'vertical'`, `IsEditable = True`, and a valid `PreviewPath` pointing to `preview.png`, appearing in the Vertical section of the Themes mural.

#### Scenario: Designer loading and YAML compilation
- **WHEN** the user selects `vertical-greenapp`
- **THEN** the Designer loads its `layout.json` and compiles a valid `MangoHud.yml` with top-level `windows:` containing the `#76B900` top accent strip and the compact 2-column `FPS`, `FRAMETIME`, `GPU`, and `CPU` readout stack.

### Requirement: Bundled RedAdrenalin vertical theme
GOverlay SHALL bundle a vertical MangoHud Next theme at `data/mangohud-next/themes/vertical-redadrenalin/` named `RedAdrenalin` with `category: "vertical"`, `author: "Goverlay"`, `theme.json`, `layout.json`, `theme.yml`, and `preview.png`. It SHALL use a dark technical 2-column grid (`141416E0`), a bold `#ED1C24` top header (`PERFORMANCE` + `ENGINE_NAME`), an `FPS` / `FRAMETIME` split row, a red `FRAMETIMES` graph, and a 2x3 metric grid (`GPU UTIL`, `TEMP`, `GPU PWR`, `VRAM`, `CPU UTIL`, `RAM`) separated by `#2B2B30` dividers.

#### Scenario: Theme discovery in Vertical section
- **WHEN** `TMangoHudNextThemeRegistry` scans `data/mangohud-next/themes/`
- **THEN** it loads `vertical-redadrenalin` with `Name = 'RedAdrenalin'`, `Category = 'vertical'`, `IsEditable = True`, and a valid `PreviewPath` pointing to `preview.png`, appearing in the Vertical section of the Themes mural.

#### Scenario: Designer loading and YAML compilation
- **WHEN** the user selects `vertical-redadrenalin`
- **THEN** the Designer loads its `layout.json` and compiles a valid `MangoHud.yml` with top-level `windows:` containing the `#ED1C24` header strip, `FPS`/`FRAMETIME` split row, red `FRAMETIMES` graph, and the 2x3 metric grid with `#2B2B30` dividers.

### Requirement: Bundled Redmond Bar vertical theme
GOverlay SHALL bundle a vertical MangoHud Next theme at `data/mangohud-next/themes/vertical-redmond-bar/` named `Redmond Bar` with `category: "vertical"`, `author: "Goverlay"`, `theme.json`, `layout.json`, `theme.yml`, and `preview.png`. It SHALL use a dark graphite vertical card (`1F1F1FDB`) with a `PERFORMANCE` header, `#333333` dividers, four standardized `#2ECC71` progress-bar rows (`CPU`, `GPU`, `VRAM`, `RAM`), a bottom `FPS` hero readout, and a green `FRAMETIMES` graph.

#### Scenario: Theme discovery in Vertical section
- **WHEN** `TMangoHudNextThemeRegistry` scans `data/mangohud-next/themes/`
- **THEN** it loads `vertical-redmond-bar` with `Name = 'Redmond Bar'`, `Category = 'vertical'`, `IsEditable = True`, and a valid `PreviewPath` pointing to `preview.png`, appearing in the Vertical section of the Themes mural.

#### Scenario: Designer loading and YAML compilation
- **WHEN** the user selects `vertical-redmond-bar`
- **THEN** the Designer loads its `layout.json` and compiles a valid `MangoHud.yml` with top-level `windows:` containing the `PERFORMANCE` header, `#2ECC71` progress bars for `CPU`, `GPU`, `VRAM`, and `RAM`, bottom `FPS` hero readout, and green `FRAMETIMES` graph.
