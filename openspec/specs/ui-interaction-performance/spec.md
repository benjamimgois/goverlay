# ui-interaction-performance Specification

## Purpose
Defines performance and responsiveness guarantees for interactive Goverlay UI flows, especially under software-rendered Steam Game Mode, covering sidebar navigation, tab layout/paint work, animation pacing, and opt-in telemetry.

## Requirements

### Requirement: Sidebar section switches avoid global reflow
Switching sections from the sidebar SHALL NOT reflow every tab or hidden tabs when the content width is unchanged. Only the destination tab's required setup and layout SHALL run before it becomes visible.

#### Scenario: Switching sections at an unchanged sidebar width
- **WHEN** the user clicks a different sidebar section while the sidebar width is unchanged
- **THEN** hidden tabs are not reflowed and the destination tab appears without a full-application layout pass

#### Scenario: Destination tab setup runs once
- **WHEN** a sidebar section switch activates a tab that also has a show callback
- **THEN** the destination tab's configuration reload and layout setup execute once, not once from the click path and again from the show callback

### Requirement: Sidebar width transitions avoid per-frame reflow of all tabs
During sidebar collapse or expansion, the content panel SHALL resize without reflowing every tab on each animation frame. Only the active tab may be reflowed, and its final layout pass SHALL run when the width transition settles.

#### Scenario: Collapsing the sidebar
- **WHEN** the user collapses or expands the sidebar
- **THEN** hidden tabs are not reflowed, the active tab settles at the final content width, and the animation does not extend indefinitely at low frame rates

#### Scenario: Window resize
- **WHEN** the main window is resized
- **THEN** the active tab and sidebar are reflowed for the new size while hidden tabs defer layout until shown or resized

### Requirement: Timing-critical animations progress by elapsed time
Sidebar collapse/expand and Library card hover animations SHALL compute progress from elapsed wall-clock time rather than incrementing a fixed step per timer tick. When rendering is slow, frames SHALL be skipped so the animation completes in its nominal duration.

#### Scenario: Sidebar toggle under low frame rate
- **WHEN** the UI renders at 3–4 fps while the sidebar collapse/expand animation runs
- **THEN** the animation reaches its target within its intended wall-clock duration instead of stretching across several seconds

#### Scenario: Library card hover under low frame rate
- **WHEN** the user hovers or leaves a Library game card while rendering is slow
- **THEN** the hover feedback completes within its intended wall-clock duration and does not accumulate a long queue of intermediate frames

### Requirement: Library hover feedback avoids per-frame cover bitmap reconstruction
Library card hover feedback SHALL NOT rebuild or reprocess the full cover bitmap on every animation frame. Transitioning between hovered and resting states SHALL reuse cached cover imagery and finish in a bounded number of paints.

#### Scenario: Repeated hover enter and leave on a game card
- **WHEN** the user repeatedly moves the pointer over and away from Library game cards
- **THEN** each transition reuses prepared cover imagery, does not multiply CPU work per frame, and returns the card to its exact resting appearance

### Requirement: Sidebar repaints reuse cached background and thumbnail assets
Sidebar painting during hover, collapse, or tab changes SHALL reuse cached background and scaled thumbnail assets unless the theme, sidebar size, or thumbnail content changes, rather than allocating a full sidebar bitmap on every repaint.

#### Scenario: Sidebar repaint during navigation animation
- **WHEN** the sidebar repaints repeatedly while hovered or resized
- **THEN** the background and thumbnail are reused from cache and no full-size bitmap allocation occurs for every paint

### Requirement: Opt-in interaction performance telemetry
When the environment variable `GOVERLAY_PERF` is set to `1`, the system SHALL emit timing records for sidebar section-switch phases and animation frame intervals so performance can be measured on target hardware. When unset or not equal to `1`, this telemetry SHALL be disabled with no per-frame logging overhead.

#### Scenario: Measuring a sidebar switch on Steam Deck
- **WHEN** Goverlay runs with `GOVERLAY_PERF=1` and the user switches sidebar sections
- **THEN** timing records identify the duration of section state/header updates, destination setup, layout, and first painted frame

#### Scenario: Normal run without telemetry
- **WHEN** Goverlay runs without `GOVERLAY_PERF=1`
- **THEN** no interaction-performance timing records are emitted and animation/navigation paths do not perform logging work per frame

### Requirement: Cached per-tab theme application
Tab show paths SHALL cache applied theme state per tab and SHALL skip repeated card/control theme-color and Qt stylesheet application when the active theme and theme revision are unchanged. Applying a new application theme SHALL invalidate the cache and reapply styling on the next update or show.

#### Scenario: Revisiting a tab with unchanged theme
- **WHEN** a user switches away from and back to the Visual, Performance, Metrics, Extras, vkBasalt, or ReShade tab without changing the application theme
- **THEN** the tab's theme/QSS application pass is skipped while data/toggle synchronization still runs

#### Scenario: Theme change invalidates styling cache
- **WHEN** the user changes the application theme or `ApplyTheme` runs
- **THEN** cached theme state no longer matches and the next tab update/show reapplies theme colors and styles

### Requirement: Batched sidebar visibility updates
Sidebar section switches SHALL batch tab visibility and active-page updates inside a single update-disabled/alignment-disabled region, coalescing intermediate page-control layout and repaint work while preserving the final visible tab set and active page.

#### Scenario: Switching sidebar sections updates visibility in one batch
- **WHEN** the user selects a different sidebar section
- **THEN** intermediate visibility changes do not trigger repeated page-control repaints/layouts, and after the switch only the section's allowed tabs are visible with the correct active page
