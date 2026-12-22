# Spec Delta

## ADDED Requirements

### Requirement: Engine-aware MangoHud backend selection in bgmod
`bgmod` SHALL read `GOVERLAY_MANGOHUD_BACKEND` (`classic` or `next`, defaulting to `classic` when absent) from `[Config]` in `bgmod.conf` and configure MangoHud environment variables (`MANGOHUD=1` + `DISABLE_MANGOHUD_NEXT=1` + `MANGOHUD_CONFIGFILE` for `classic`; `MANGOHUD_NEXT=1` + `DISABLE_MANGOHUD=1` + `LD_PRELOAD` `libMangoHud-next.so` for `next`) with mutual layer suppression.

#### Scenario: bgmod launches game with MangoHud Next backend
- **WHEN** `bgmod.conf` has `GOVERLAY_MANGOHUD=1` and `GOVERLAY_MANGOHUD_BACKEND=next`
- **THEN** `bgmod` exports `MANGOHUD_NEXT=1` and `DISABLE_MANGOHUD=1`, does not export `MANGOHUD=1` or `MANGOHUD_CONFIGFILE`, and appends `libMangoHud-next.so` to `LD_PRELOAD` for OpenGL/Vulkan compatibility

#### Scenario: bgmod launches game with MangoHud Classic backend or legacy config
- **WHEN** `bgmod.conf` has `GOVERLAY_MANGOHUD=1` and `GOVERLAY_MANGOHUD_BACKEND=classic` (or the key is absent)
- **THEN** `bgmod` exports `MANGOHUD=1`, `DISABLE_MANGOHUD_NEXT=1`, and `MANGOHUD_CONFIGFILE` as before

#### Scenario: bgmod launches game with MangoHud disabled
- **WHEN** `bgmod.conf` has `GOVERLAY_MANGOHUD=0`
- **THEN** `bgmod` exports `MANGOHUD=0`, `DISABLE_MANGOHUD=1`, and `DISABLE_MANGOHUD_NEXT=1`

## MODIFIED Requirements

### Requirement: Harmonized segmented game profile pill
GOverlay SHALL render the active game profile mode using a compact segmented `Global | Custom` pill in the top-right header that matches Goverlay's rounded pill design language and adapts to both Dark and Light themes, and SHALL lock `Custom` selection with an explanatory tooltip on MangoHud tabs when MangoHud `Next` is active.

#### Scenario: Pill adapts to Dark and Light themes without clobbering
- **WHEN** GOverlay is in Dark or Light theme or the user switches themes while a game is selected
- **THEN** the segmented profile pill renders with its theme-appropriate emerald `Custom` accent and neutral `Global` surface, and refreshes immediately on theme toggle without being overwritten by generic panel theming

#### Scenario: Pill visibility is scoped to tool configuration tabs
- **WHEN** a game is selected and runtime profile switching is enabled
- **THEN** the segmented profile pill is visible on tool configuration tabs and hidden on the Games tab and the Status/Home tab

#### Scenario: Compact pill avoids tab bar crowding
- **WHEN** MangoHud's six configuration tabs are displayed at minimum window width alongside the `Next | Classic` engine pill
- **THEN** the segmented profile pill and engine pill occupy a compact top-right footprint without overlapping the `PasPlot` or `YAML` tab

#### Scenario: Profile pill locks to Global on MangoHud tabs in Next mode
- **WHEN** a game is selected and the user is on a MangoHud tab with the `Next` engine active
- **THEN** the segmented profile pill displays `Global` active, disables `Custom` clicks with a tooltip explaining that `mangohud-next` currently uses a single global `MangoHud.yml`, and restores normal `Global | Custom` behavior when switching to `Classic` or another tool section
