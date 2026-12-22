# Spec Delta: mangohud-next-config-and-ui

## ADDED Requirements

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
