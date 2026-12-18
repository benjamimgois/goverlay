# mangohud-engine-selector Specification

## Purpose

Provides a global `Next | Classic` segmented pill selector for switching Goverlay's active MangoHud backend between `mangohud-next` (YAML) and Classic `mangohud` (`MangoHud.conf`), coordinating UI tabs, preview launching, Global Enable, and persistence.

## Requirements

### Requirement: Segmented MangoHud engine pill in header
GOverlay SHALL render a compact segmented `Next | Classic` pill in the top-right header of the main panel, positioned immediately to the left of the `Global | Custom` game profile pill (or at the top-right margin when the profile pill is hidden), visible only when the MangoHud navigation section is active and adapting to Dark and Light themes.

#### Scenario: Pill visibility scoped to MangoHud section
- **WHEN** the user navigates to the MangoHud section
- **THEN** the `Next | Classic` engine pill is visible to the left of the game profile pill
- **AND** when the user navigates to Games, Post processing, Upscalers, Tweaks, or Home/Status, the engine pill is hidden

#### Scenario: Pill adapts to Dark and Light themes
- **WHEN** the user toggles between Dark and Light themes while the engine pill is visible
- **THEN** the engine pill refreshes its palette immediately without being overwritten by generic panel theming

#### Scenario: Pill repositions when profile pill is hidden
- **WHEN** automatic game profile switching is disabled or no game is selected so the game profile pill is hidden
- **THEN** the `Next | Classic` engine pill aligns cleanly at the top-right header margin without leaving an empty gap

### Requirement: First-run auto-detection and global persistence
GOverlay SHALL persist the selected MangoHud engine globally in `goverlay.conf` (`[General] MangoHudEngine=classic|next`) and, when no persisted preference exists, auto-detect `next` if `mangohud-next` (or its Flatpak runtime library) is available on the system and `classic` otherwise.

#### Scenario: First run with mangohud-next installed
- **WHEN** GOverlay starts without an existing `MangoHudEngine` entry in `goverlay.conf` and `mangohud-next` is detected
- **THEN** GOverlay selects `Next` as the active MangoHud engine and persists `MangoHudEngine=next` in `goverlay.conf`

#### Scenario: First run without mangohud-next installed
- **WHEN** GOverlay starts without an existing `MangoHudEngine` entry in `goverlay.conf` and `mangohud-next` is not detected
- **THEN** GOverlay selects `Classic` as the active MangoHud engine and persists `MangoHudEngine=classic` in `goverlay.conf`

#### Scenario: Persisted selection restored on startup
- **WHEN** GOverlay starts and `goverlay.conf` contains `MangoHudEngine=next` (or `classic`)
- **THEN** GOverlay restores that engine selection regardless of auto-detection

### Requirement: Sub-tab switching between Classic and Next
Selecting `Classic` or `Next` on the engine pill SHALL switch the MangoHud sub-tab bar between the Classic 6-tab set (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `PasPlot`) and the Next 3-tab set (`Presets`, `Designer`, `Settings`) without modifying `MangoHud.conf` when entering or editing `Next`.

#### Scenario: Switching from Classic to Next
- **WHEN** the user clicks `Next` on the engine pill while viewing MangoHud Classic tabs
- **THEN** Classic sub-tabs are hidden, Next's `Presets`, `Designer`, and `Settings` sub-tabs are shown with `Presets` active, and `MangoHud.conf` is left untouched

#### Scenario: Switching from Next to Classic
- **WHEN** the user clicks `Classic` on the engine pill while viewing MangoHud Next tabs
- **THEN** Next sub-tabs are hidden, Classic sub-tabs are shown with `Presets` active, and `MangoHud.conf` is reloaded

### Requirement: Global-only profile pill lock in Next mode
While `Next` is the active MangoHud engine and the user is on a MangoHud tab, GOverlay SHALL lock the `Global | Custom` game profile pill to `Global` mode and display a tooltip explaining that MangoHud Next currently uses a single global `MangoHud.yml` configuration.

#### Scenario: Game with custom profile opens MangoHud in Next mode
- **WHEN** a game with an active custom profile is selected and the user views MangoHud with `Next` active
- **THEN** the `Global | Custom` pill displays `Global` active, clicking `Custom` is disabled with an explanatory tooltip, and GOverlay edits the global Next configuration

#### Scenario: Switching to Classic restores per-game profile switching
- **WHEN** the user switches the engine pill back to `Classic` while a game with an active custom profile is selected
- **THEN** the `Global | Custom` pill re-enables `Custom` switching and loads that game's `MangoHud.conf`

### Requirement: Engine-aware preview launch and mutual layer suppression
GOverlay SHALL launch preview applications (`pascube` / `vkcube`) with `MANGOHUD_NEXT=1 DISABLE_MANGOHUD=1` when `Next` is active and MangoHud is enabled, `MANGOHUD=1 DISABLE_MANGOHUD_NEXT=1` when `Classic` is active and MangoHud is enabled, and `MANGOHUD=0 DISABLE_MANGOHUD=1 DISABLE_MANGOHUD_NEXT=1` when MangoHud is disabled, restarting any running preview cube when the engine changes.

#### Scenario: Preview launched in Next mode
- **WHEN** MangoHud is enabled, `Next` is selected, and the user clicks Preview
- **THEN** the preview process is launched with `MANGOHUD_NEXT=1 DISABLE_MANGOHUD=1`

#### Scenario: Engine switched while preview cube is running
- **WHEN** a preview cube is running and the user toggles the engine pill between `Classic` and `Next`
- **THEN** GOverlay terminates the running preview cube and relaunches it using the newly selected engine's environment variables

### Requirement: Engine-aware Global Enable environment configuration
When the user toggles Global Enable for MangoHud (`/etc/environment`), GOverlay SHALL write `MANGOHUD_NEXT=1` (removing `MANGOHUD=1`) when `Next` is active, and `MANGOHUD=1` (removing `MANGOHUD_NEXT=1`) when `Classic` is active, and SHALL remove both when disabling Global Enable.

#### Scenario: Enabling Global MangoHud in Next mode
- **WHEN** `Next` is the active engine and the user enables Global MangoHud
- **THEN** `/etc/environment` is updated to contain `MANGOHUD_NEXT=1` without `MANGOHUD=1`
