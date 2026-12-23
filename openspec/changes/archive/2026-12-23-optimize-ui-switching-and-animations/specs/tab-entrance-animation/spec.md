# Spec Delta

## MODIFIED Requirements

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

## ADDED Requirements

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
