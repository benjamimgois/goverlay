# high-resolution-scroll-input Specification

## Purpose

Provides reliable scrolling from touchpads and high-resolution/smooth wheel devices across all Goverlay scrollable surfaces, including standard scroll boxes and custom-painted lists.

## Requirements

### Requirement: High-resolution smooth wheel input scrolls all surfaces
The system SHALL handle wheel events carrying `pixelDelta` and/or `angleDelta`, normalize them into pixel scroll movement, and scroll the nearest scrollable surface under the pointer on every tab regardless of gamepad focus navigation state.

#### Scenario: Steam Deck touchpad smooth scroll over a scrollable tab
- **WHEN** the user scrolls the Steam Deck left touchpad over any scrollable Goverlay tab and the event reaches Goverlay as a high-resolution wheel event
- **THEN** the surface under the pointer scrolls in the matching direction even when the wheel event has only high-resolution pixel deltas

#### Scenario: Small or fractional touchpad deltas accumulate
- **WHEN** touchpad scroll events deliver small fractional deltas that individually round below one pixel
- **THEN** the system accumulates them per target and advances scrolling once the threshold is reached rather than dropping every event

#### Scenario: No scroll target under pointer
- **WHEN** a wheel event occurs with no scrollable target under the pointer
- **THEN** the system does not consume it as a scroll action and normal UI behavior is preserved

### Requirement: Custom-painted scrollable lists use normalized wheel deltas
Custom-painted lists (`Tweaks`, `Launch Arguments`, ReShade effects/pipeline, MangoHud Next mural/designer, and vkPost pipeline) SHALL use the shared normalized wheel-delta logic instead of truncating small deltas, and SHALL scroll one target without double-handling the same event.

#### Scenario: Small wheel delta over custom-painted list
- **WHEN** a touchpad emits a small wheel delta over a custom-painted scrollable list
- **THEN** the list scrolls by the accumulated normalized amount and is not skipped due to integer division

### Requirement: Standard mouse wheel compatibility
Ordinary mouse wheel events SHALL continue to scroll standard `TScrollBox` and custom-painted surfaces by a sensible step without double-scrolling or changing unrelated control behavior.

#### Scenario: Standard mouse wheel over a scroll box
- **WHEN** a normal mouse wheel notch is delivered over a standard scrollable tab
- **THEN** the scroll position changes once by the expected step and does not jump twice
