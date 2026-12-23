# tab-entrance-animation Specification

## Purpose

Provides subtle, entrance-only rise-in animations when switching between tabs in Goverlay, matching the visual polish and timing of the MangoHud Next Themes mural without delaying navigation or disrupting layout stability.

## Requirements

### Requirement: Entrance-only motion matching mural parameters
The system SHALL animate only the newly activated tab's entrance on a tab switch, exiting the previous tab immediately, using a 180 ms cubic ease-out rise-in from 16 px below each target's resting vertical position at ~60 fps (16 ms timer interval) with a 15 ms per-card stagger capped at index 4 (maximum +60 ms delay).

#### Scenario: Switching to a card-based tab
- **WHEN** the user switches from one tab to a different tab containing visible card panels
- **THEN** the previous tab hides immediately and the newly visible cards rise smoothly by 16 px into their final vertical positions over 180 ms with a 15 ms stagger (capped at 4).

#### Scenario: Same-tab data reload does not re-animate
- **WHEN** data on the already active tab is reloaded (such as switching between Global and per-game context while remaining on the same tab)
- **THEN** the entrance animation does not replay.

### Requirement: Hybrid card-panel and custom-painted tab support
The system SHALL animate visible, unaligned (`Align = alNone`) card panels intersecting the active scroll viewport in order of vertical then horizontal position on card-based tabs, and SHALL animate a vertical paint offset on custom-painted tabs (`Tweaks` and `Launch Options`) that redraw via a single `TPaintBox`.

#### Scenario: Games tab animates only viewport-visible cards
- **WHEN** the user switches to the Games tab containing many game cards
- **THEN** only cards intersecting the current scroll viewport are animated into place, avoiding off-screen layout churn.

#### Scenario: Tweaks and Launch Options animate via vertical paint offset
- **WHEN** the user switches to the Tweaks (Env Vars) or Launch Options tab
- **THEN** the painted card contents rise smoothly by 16 px over 180 ms via the tab's vertical paint offset and land cleanly at offset 0.

### Requirement: Special tab coordination and Designer exclusion
The system SHALL coordinate with the MangoHud Next Themes mural animation so two animation timers never compete on the same controls, and SHALL exclude the MangoHud Next Designer tab from entrance animation.

#### Scenario: Switching to MangoHud Next Designer
- **WHEN** the user switches to the MangoHud Next Designer tab
- **THEN** the tab renders immediately with no entrance animation or canvas resize/repaint loop.

#### Scenario: Switching to MangoHud Next Themes
- **WHEN** the user switches to the MangoHud Next Themes tab
- **THEN** at most one animation timer drives the visible mural cards at any moment without conflicting bounds updates.

### Requirement: Safe cancellation, layout integrity, and test bypass
The system SHALL cancel any in-progress entrance animation and snap all affected controls/offsets to their exact final positions upon rapid tab switching, window resizing, or form destruction, SHALL never modify `Top` on aligned controls (`Align <> alNone`), and SHALL bypass animation with instant snap when `GOVERLAY_TEST=1`.

#### Scenario: Rapid tab switching or window resize mid-animation
- **WHEN** the user switches to another tab or resizes the window before the 180 ms entrance finishes
- **THEN** the active animation stops immediately and every animated control or paint offset is restored to its exact resting position before the next layout or animation starts.

#### Scenario: Automated GUI test mode bypasses animation
- **WHEN** the environment variable `GOVERLAY_TEST` is set to `1`
- **THEN** switching tabs snaps all controls and paint offsets immediately to their final resting positions without starting the animation timer.

### Requirement: Method-switch entrance animation on multi-method tabs
The system SHALL replay the staggered 180 ms rise-in entrance animation on method-specific cards whenever the user switches the selected Method in the ReShade, OptiScaler, or Frame Interpolation tabs, keeping the Method selector card itself stationary and skipping animation during configuration loading or `GOVERLAY_TEST=1`.

#### Scenario: User switches Method in ReShade, OptiScaler, or Frame Interpolation
- **WHEN** the user selects a different Method while already viewing the ReShade, OptiScaler, or Frame Interpolation tab
- **THEN** the Method selector card stays stationary and the newly laid-out cards rise smoothly by 16 px over 180 ms with a 15 ms stagger (capped at index 4).

#### Scenario: Programmatic config load does not trigger method-switch animation
- **WHEN** the selected Method is updated while loading configuration (`FLoading` / `FLoadingConfig`) or when `GOVERLAY_TEST=1`
- **THEN** cards render immediately at their resting positions without starting the animation timer.
