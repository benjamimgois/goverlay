# Spec Delta

## REMOVED Requirements

### Requirement: Right Stick Virtual Mouse Fallback
**Reason**: The Right Stick virtual cursor/click mode is replaced by direct Right Stick scrolling, which works with all joysticks and handhelds and does not depend on Steam Input touchpad/wheel mappings.

## ADDED Requirements

### Requirement: Right Stick Scroll
The system SHALL scroll the focused scrollable surface when the Right Stick is deflected beyond its deadzone, or the active tab's primary visible scrollable surface when focus is not inside one, using progressive speed and fractional pixel accumulation, while preserving spatial focus navigation and never entering a virtual-mouse mode.

#### Scenario: Right Stick scrolls the focused scrollable surface
- **WHEN** the user deflects the Right Stick vertically on a tab whose focused control is inside a scrollable surface
- **THEN** that surface scrolls smoothly in the matching direction without moving focus or showing a virtual cursor

#### Scenario: Right Stick scrolls the active tab without a focused scroller
- **WHEN** the user deflects the Right Stick while focus is outside a scrollable control (for example, on the sidebar)
- **THEN** the active tab's primary visible scrollable surface scrolls smoothly

#### Scenario: Right Stick up/down reverses smoothly
- **WHEN** the user deflects the Right Stick back in the opposite direction
- **THEN** fractional residue from the previous direction is discarded and scrolling reverses in the new direction

### Requirement: Floating click-through gamepad hint pill
The contextual gamepad button-hint bar SHALL render as a compact floating pill overlay positioned near the bottom-center with margins, SHALL NOT reserve layout space or obscure controls as a full-width bar, SHALL avoid colliding with the floating action dock, SHALL be click-through, and SHALL render controller button glyphs alongside labels.

#### Scenario: Hint pill visible while gamepad active
- **WHEN** the first gamepad action arrives and the contextual hint bar is shown
- **THEN** it appears as a rounded pill floating above the bottom content edge, sized to its hint content, without changing the main content's layout bounds

#### Scenario: Controller button glyphs rendered
- **WHEN** the hint text contains tokens such as `[A]`, `[B]`, `[X]`, `[Y]`, `[D-Pad]`, `[LB/RB]`, `[LT/RT]`, `[RS]`, `[Start]`, or `[Left/Right]`
- **THEN** the pill paints the matching button glyph/icon next to each contextual label instead of literal bracket text

#### Scenario: Pointer or wheel crosses the hint pill
- **WHEN** the pointer or touchpad/wheel interaction occurs over the hint pill area
- **THEN** the click or scroll is delivered to the underlying control and the pill does not consume it

#### Scenario: Hint pill and floating action dock are both visible
- **WHEN** the active tab shows both the floating action dock at the bottom-right and the gamepad hint pill
- **THEN** the hint pill repositions so the two overlays do not overlap
