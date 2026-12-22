# mangohud-next-config-and-ui Specification

## Purpose

Defines Strategy A persistence, YAML compilation to `MangoHud.yml`, opt-in Custom YAML editing, and the 6-tab modular UI (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `YAML`) for configuring `mangohud-next` in Goverlay 2.2.

## ADDED Requirements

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
