# Spec Delta

## ADDED Requirements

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
