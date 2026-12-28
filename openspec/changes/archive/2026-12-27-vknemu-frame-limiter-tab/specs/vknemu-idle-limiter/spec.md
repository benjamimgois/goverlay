# Spec Delta

## MODIFIED Requirements

### Requirement: Limiters Card UI Integration
Goverlay SHALL display dedicated controls for vkNemu inside a dedicated **Frame Limiter** sub-tab under the **Upscalers** section (`Upscalers` | `Frame Generation` | `Frame Limiter`), allowing users to enable or disable the layer and adjust its idle throttling parameters regardless of whether MangoHud Classic or Next is active.

#### Scenario: Control presentation
- **WHEN** the user views the **Frame Limiter** sub-tab under **Upscalers**
- **THEN** the panel displays a distinct vkNemu section containing a master toggle switch, an Idle FPS spin box, a Timeout spin box, an Input device selector, and a Cap on Unfocus toggle

#### Scenario: Disabled state dimming
- **WHEN** the vkNemu master toggle switch is turned off
- **THEN** the vkNemu parameter controls (Idle FPS, Timeout, Input, Unfocus) are disabled and visually dimmed

#### Scenario: Accessible under MangoHud Next
- **WHEN** the user has MangoHud Next selected as the active MangoHud engine and opens **Upscalers → Frame Limiter**
- **THEN** the vkNemu controls and flow diagram remain visible and editable even though MangoHud Classic's Performance tab is hidden
