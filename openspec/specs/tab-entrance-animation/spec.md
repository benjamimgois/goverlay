# tab-entrance-animation Specification

## Purpose

Provides subtle, entrance-only rise-in animations when switching between tabs in Goverlay, matching the visual polish and timing of the MangoHud Next Themes mural without delaying navigation or disrupting layout stability.

## Requirements

### Requirement: Entrance-only motion matching mural parameters
The system SHALL animate only the newly activated tab's entrance on a tab switch, exiting the previous tab immediately, using a 180 ms cubic ease-out rise-in from 16 px below each target's resting vertical position at ~60 fps (16 ms timer interval) with a 15 ms per-card stagger capped at index 4 (maximum +60 ms delay). The animation clock SHALL start on the first animation timer tick after the initial shifted frame is queued for rendering rather than synchronously inside the navigation click handler, so the full 180 ms rise-in remains visible even after heavy tab or method preparation.

#### Scenario: Switching to a card-based tab
- **WHEN** the user switches from one tab to a different tab containing visible card panels
- **THEN** the previous tab hides immediately and the newly visible cards rise smoothly by 16 px into their final vertical positions over 180 ms with a 15 ms stagger (capped at 4).

#### Scenario: Same-tab data reload does not re-animate
- **WHEN** data on the already active tab is reloaded (such as switching between Global and per-game context while remaining on the same tab)
- **THEN** the entrance animation does not replay.

#### Scenario: First-frame paint latency does not consume the animation duration
- **WHEN** a newly activated tab or method switch takes substantial time to lay out and paint its first frame
- **THEN** the initial `+16 px` frame is shown before the 180 ms elapsed clock starts counting, so the user still sees the smooth rise-in motion.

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

### Requirement: Sidebar section-switch animation and non-blocking navigation
Clicking any sidebar navigation item (Games, MangoHud, Post Processing, Upscalers, Tweaks) SHALL suppress intermediate tab-change callbacks while updating tab visibility, SHALL avoid blocking the UI thread with synchronous sleeps or redundant post-switch config and reflow work, and SHALL trigger the entrance animation once after the target section finishes preparing its data and layout.

#### Scenario: Switching to MangoHud, Post Processing, Upscalers, or Tweaks from the sidebar
- **WHEN** the user clicks a different section button in the sidebar navigation rail
- **THEN** intermediate hidden tabs do not trigger redundant `OnChange` work, no synchronous UI-thread sleep runs during the switch, and the target tab's entrance animation plays visibly after its single setup and reflow pass completes.

#### Scenario: Post Processing switch does not stall on cube shutdown
- **WHEN** the user clicks the Post Processing sidebar item
- **THEN** cube preview shutdown runs asynchronously without blocking the UI thread for 200 ms, allowing the entrance animation to start immediately.

### Requirement: Batched layout updates and resize-safe method switching
Tab switches and layout reflows on card-based tabs (including OptiScaler, Frame Interpolation, and ReShade) SHALL batch layout and paint updates, eliminate duplicate reflow, status, update-check, stylesheet, and synchronous save work during method clicks, and prevent asynchronous scroll-container resize events triggered by scrollbar toggling or the `+16 px` animation offset from snapping animating cards back to their resting positions mid-animation.

#### Scenario: Switching Method in OptiScaler or Frame Interpolation
- **WHEN** the user selects a different Method in the OptiScaler or Frame Interpolation tab
- **THEN** the tab reflows once with batched layout/paint updates, avoids redundant disk writes or stylesheet re-application before animation starts, and animates the newly laid-out cards smoothly while keeping the Method selector card stationary.

#### Scenario: Scrollbar toggling does not cancel an active entrance animation
- **WHEN** a method switch or the `+16 px` starting offset causes a scroll container resize event while its entrance animation is active and the container width has not meaningfully changed
- **THEN** the active animation continues uninterrupted and is not snapped back to resting positions by a redundant reflow.

### Requirement: Game Mode and reduced-motion entrance bypass
Notwithstanding the entrance animation requirements in this capability, when Steam Game Mode / gamescope or reduced motion is active, the system SHALL skip non-essential tab and method-switch entrance animations and render the new content immediately at its final layout. Normal desktop mode SHALL retain the existing entrance animation behavior.

#### Scenario: Game Mode tab activation
- **WHEN** the user switches tabs while running in Steam Game Mode / gamescope
- **THEN** the destination tab appears immediately at its final layout with no rise-in animation or animation timer running

#### Scenario: Reduced motion override
- **WHEN** `GOVERLAY_REDUCE_MOTION=1` is set and the user switches tabs or changes Method
- **THEN** all entrance animations are bypassed and paint offsets start and remain at zero

#### Scenario: Normal desktop behavior preserved
- **WHEN** Goverlay runs outside Game Mode without reduced motion enabled and the user switches to a card-based tab
- **THEN** the existing 180 ms staggered entrance animation still runs

### Requirement: Time-based animation pacing with frame skipping
Remaining tab entrance animations SHALL compute progress from elapsed wall-clock time and SHALL skip intermediate frames when rendering falls behind, so delayed frames do not extend the animation beyond its nominal 180 ms duration.

#### Scenario: Low frame rate during entrance animation
- **WHEN** a tab entrance animation runs while frames take longer than the 16 ms timer interval
- **THEN** elapsed time determines the next positions and the animation settles within its nominal duration rather than stretching across many slow frames

#### Scenario: Delayed timer tick during animation
- **WHEN** an animation timer tick arrives after the 180 ms duration has already elapsed
- **THEN** all animated controls snap to their exact resting positions and the animation timer stops immediately
