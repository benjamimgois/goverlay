# mangohud-next-config-and-ui Specification

## Purpose

Defines Strategy A persistence, YAML compilation to `MangoHud.yml`, opt-in Custom YAML editing, and the 6-tab modular UI (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `YAML`) for configuring `mangohud-next` in Goverlay 2.2.

## Requirements

### Requirement: Strategy A state persistence and YAML compilation
GOverlay SHALL persist structured MangoHud Next UI settings in `mangohud-next.conf` inside Goverlay's configuration directory and compile them into valid YAML at `$XDG_CONFIG_HOME/MangoHud/MangoHud.yml` (falling back to `~/.config/MangoHud/MangoHud.yml` when `XDG_CONFIG_HOME` is unset or empty).

#### Scenario: Saving Next settings writes both state and MangoHud.yml
- **WHEN** the user modifies a setting in the MangoHud Next UI and saves (or triggers autosave)
- **THEN** GOverlay updates `mangohud-next.conf` and writes the compiled YAML configuration to `$XDG_CONFIG_HOME/MangoHud/MangoHud.yml` (or `~/.config/MangoHud/MangoHud.yml`)

#### Scenario: Reloading Next UI restores persisted state
- **WHEN** GOverlay opens the MangoHud Next view after a restart
- **THEN** GOverlay loads the saved state from `mangohud-next.conf` (or initializes defaults if absent) and synchronizes all Next UI controls without parsing arbitrary external YAML structures

### Requirement: Valid mangohud-next YAML schema output
The YAML compiler SHALL emit a valid `mangohud-next` configuration containing `options:` (`font`, `font_size`, `fps_limit`, `output`, `no_display`, `cpu_sensor`, `remember_focus`, `blacklist`) and either `hud_table:` or `hud.windows:` (`position`, `background`, `table` with `padding`, `col_gap`, `row_gap`, `trim_background`, `debug_cell_boxes`, and `rows` of `text`, `icon`, `value`, `format`, `graph`, and `exec` cells).

#### Scenario: Single-window layout emits hud_table or single window with options
- **WHEN** a single-window layout is configured with GPU, CPU, RAM, and FPS metrics enabled
- **THEN** the generated YAML includes the `options` map and valid `rows` referencing `mangohud-next` metric keys (`[GPU, 0, LOAD]`, `[CPU, LOAD]`, `[RAM, USED]`, `FPS`, `FRAMETIME`, `FRAMETIMES`) with hex color strings

#### Scenario: Multi-Window preset emits hud.windows list
- **WHEN** the user selects the Multi-Window preset
- **THEN** the generated YAML emits `hud.windows` with multiple window entries each specifying `position`, `background`, and a `table` with `rows`

#### Scenario: Blacklist entries are emitted as a YAML string list
- **WHEN** the user configures one or more blacklisted executable names for MangoHud Next
- **THEN** the generated YAML includes `options.blacklist` as a valid YAML sequence of non-empty executable strings

### Requirement: Opt-in Custom YAML manual editing mode
The `YAML` sub-tab SHALL display the live contents of `MangoHud.yml` and provide an opt-in "Custom YAML" toggle that, when enabled, allows direct editing and saving of `MangoHud.yml` while preventing GOverlay's structured UI saves from overwriting the manual YAML file.

#### Scenario: Enabling Custom YAML preserves manual edits
- **WHEN** the user enables Custom YAML mode, edits `MangoHud.yml` in the `YAML` tab, and saves
- **THEN** GOverlay writes the editor text directly to `MangoHud.yml` and skips overwriting `MangoHud.yml` from `mangohud-next.conf` on subsequent tab switches until Custom YAML mode is disabled or reset

#### Scenario: Disabling Custom YAML restores compiler output
- **WHEN** the user disables Custom YAML mode (or clicks Reset to Default)
- **THEN** GOverlay recompiles `MangoHud.yml` from the structured `mangohud-next.conf` state (or default preset)

### Requirement: Classic-aligned 6-tab MangoHud Next UI
GOverlay SHALL organize MangoHud Next controls into six sub-tabs matching Classic's navigation structure: `Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, and `YAML`, covering curated presets (*Default*, *FPS Only*, *Minimal Horizontal*, *Detailed*, *Multi-Window*) and all supported `mangohud-next` options and metrics.

#### Scenario: Selecting a curated Next preset updates controls and YAML
- **WHEN** the user clicks a preset card (such as *Default*, *FPS Only*, *Minimal Horizontal*, *Detailed*, or *Multi-Window*) on the Next `Presets` tab
- **THEN** GOverlay applies that preset's structured settings, updates the Visual, Performance, Metrics, and Extras controls, and regenerates `MangoHud.yml`

#### Scenario: Toggling metrics and visual options updates YAML
- **WHEN** the user toggles GPU/CPU/RAM/FPS/system metrics or changes `output` (`app`/`layer`/`inject`), `fps_limit`, `font_size`, `position`, or `background` across the Next sub-tabs
- **THEN** the regenerated `MangoHud.yml` reflects those changes immediately upon save

### Requirement: Live D-Bus HUD visibility control and hot-reload preview
While a `mangohud-next` preview or server is running, saving `MangoHud.yml` SHALL leverage `mangohud-next`'s automatic file-watch reload without restarting the preview process, and the Next UI SHALL provide a live `Toggle HUD` action invoking `mangohud-next toggle_hud` (via D-Bus `io.mangohud.socket`).

#### Scenario: Saving Next config hot-reloads running preview
- **WHEN** a preview cube is already running in `Next` mode and the user saves changes in the Next UI
- **THEN** GOverlay writes the updated `MangoHud.yml` without killing or relaunching the preview cube

#### Scenario: Live Toggle HUD invokes D-Bus control
- **WHEN** the user clicks the live `Toggle HUD` button in the Next UI while `mangohud-next` is available
- **THEN** GOverlay invokes `mangohud-next toggle_hud` (or `busctl --user call io.mangohud.socket /io/mangohud/socket io.mangohud.socket1 toggle_hud`) to toggle HUD visibility

### Requirement: Drop-in MangoHud Next theme discovery
GOverlay SHALL discover MangoHud Next themes from two directories using an identical per-theme folder structure: the bundled `data/mangohud-next/themes/<theme-id>/` directory and the user-local `<GoverlayConfigDir>/mangohud-next/themes/<theme-id>/` directory. Each theme folder SHALL contain a YAML layout file (`theme.yml` by default) and optional `theme.json` metadata and `preview.png` image, with user-local themes overriding bundled themes of the same ID.

#### Scenario: Discovering bundled and user-local themes
- **WHEN** GOverlay loads the MangoHud Next UI and both bundled and user-local theme directories contain theme folders
- **THEN** GOverlay lists all valid themes from both roots, marks user-local themes with a user source indicator, and gives a user-local theme precedence when it shares an ID with a bundled theme

#### Scenario: Graceful fallback when optional theme metadata or preview is absent
- **WHEN** a theme folder contains a valid YAML file but omits `theme.json` or `preview.png`
- **THEN** GOverlay still loads the theme using the folder name as its display title and renders a placeholder preview

### Requirement: Theme Mode options-and-hud composition
When a MangoHud Next theme is active (and Custom YAML mode is disabled), GOverlay SHALL persist the selected theme ID in `mangohud-next.conf` and compose `MangoHud.yml` by generating the user's `options:` block from GOverlay's structured settings and appending only the `hud:` section from the active theme's YAML file. Any `options:` block present inside a theme YAML file SHALL be ignored so user options are never overwritten.

#### Scenario: Applying a theme preserves user options
- **WHEN** the user has configured personal `options:` values (such as `fps_limit`, `output`, `font`, `font_size`, or `blacklist`) and applies a theme
- **THEN** GOverlay writes `MangoHud.yml` containing the user's `options:` block followed by the theme's `hud:` block, and persists the active theme ID in `mangohud-next.conf`

#### Scenario: Theme YAML containing an accidental options block is sanitized
- **WHEN** a theme's YAML file includes an `options:` section in addition to `hud:`
- **THEN** GOverlay strips or ignores the theme's `options:` section and emits only the user-managed `options:` block alongside the theme's `hud:` block

#### Scenario: Missing active theme falls back to Builder Mode
- **WHEN** GOverlay loads `mangohud-next.conf` referencing an active theme ID whose folder no longer exists on disk
- **THEN** GOverlay clears the missing active theme reference and falls back cleanly to standard Builder Mode compilation without failing

#### Scenario: Selecting a Layout or Color Theme exits Theme Mode
- **WHEN** Theme Mode is active and the user clicks any Layout card or Color Theme card on the `Presets` tab
- **THEN** GOverlay clears the active theme selection and recompiles `MangoHud.yml` from the structured Builder Mode settings

### Requirement: Bundled Horizontal Clean theme
GOverlay SHALL ship a built-in `horizontal-clean` theme under `data/mangohud-next/themes/horizontal-clean/` containing `theme.json`, `theme.yml`, and `preview.png`, with its GPU name cell bound dynamically to the active GPU name rather than a hardcoded GPU model string.

#### Scenario: Horizontal Clean theme is available out of the box
- **WHEN** GOverlay opens the MangoHud Next `Presets` tab on a fresh installation
- **THEN** the `Horizontal Clean` theme appears in the `Themes` section and its `theme.yml` uses `[GPU, 0, NAME]` for the GPU label

### Requirement: Presets tab Themes strip and active theme promotion
The MangoHud Next `Presets` tab SHALL be scrollable when viewport height is constrained and SHALL display a `Themes` section below `Color Theme` with a header, a `Browse All (<count>)` action, and up to three wide preview cards. If the currently active theme is not among the first three featured themes, GOverlay SHALL promote the active theme into the first card slot so it remains visible and highlighted.

#### Scenario: Active non-featured theme is promoted to slot 0
- **WHEN** the user applies a theme that is not among the first three featured themes and views the `Presets` tab
- **THEN** GOverlay displays the active theme in the first `Themes` card slot with the active selection highlight

### Requirement: Master-Detail Theme Gallery dialog
Activating `Browse All` on the `Presets` tab SHALL open a Theme Gallery modal dialog with text search, category filter controls (`All`, `Horizontal`, `Vertical`, `Minimal`, `User`), a scrollable theme list, and a detail pane showing an aspect-fit preview, metadata, and `Apply Theme`, `Edit in YAML`, and `Open User Themes Folder` actions.

#### Scenario: Filtering and searching themes in the gallery
- **WHEN** the user enters a search query or selects a category filter in the Theme Gallery dialog
- **THEN** the theme list updates to show only themes matching both the search text and the selected category

#### Scenario: Converting an active or gallery theme to manual YAML editing
- **WHEN** the user clicks `Edit in YAML` for a theme in the Theme Gallery dialog
- **THEN** GOverlay writes the composed YAML (`options:` plus the theme's `hud:`), enables Custom YAML mode, closes the gallery, and switches to the `YAML` tab displaying that YAML

#### Scenario: Opening the user themes folder
- **WHEN** the user clicks `Open User Themes Folder` in the Theme Gallery dialog
- **THEN** GOverlay ensures `<GoverlayConfigDir>/mangohud-next/themes/` exists on disk and opens it in the system file manager

### Requirement: Theme Mode guidance on managed sub-tabs
While Theme Mode is active, GOverlay SHALL keep all controls on the `Visual`, `Performance`, `Metrics`, and `Extras` tabs enabled so `options:` settings remain directly editable, and SHALL display a discreet info banner on those tabs indicating that the active theme controls the `hud:` layout.

#### Scenario: Info banner visibility in Theme Mode vs Builder Mode
- **WHEN** Theme Mode is active and the user views `Visual`, `Performance`, `Metrics`, or `Extras`
- **THEN** the Theme Mode info banner is visible and all controls remain interactive, and when the user switches back to a Layout card in Builder Mode, the banner is hidden
