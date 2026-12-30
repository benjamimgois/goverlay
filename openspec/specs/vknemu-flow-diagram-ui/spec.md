# vknemu-flow-diagram-ui Specification

## Purpose
Provides an intuitive, interactive visual flow diagram representing the real-time state transitions of the vkNemu Idle Limiter on the Goverlay Performance tab.

## Requirements

### Requirement: Interactive Idle Limiter State Transition Diagram
The system SHALL display an interactive visual flow diagram representing the state progression of the Idle Limiter across active gameplay, idle standby, and game resumption inside the **Frame Limiter** sub-tab under **Upscalers**.

#### Scenario: Displaying state progression diagram
- **WHEN** the user inspects the Idle Limiter (vkNemu) section on the **Frame Limiter** sub-tab under **Upscalers**
- **THEN** the system SHALL render a behavior flow card showing the active game state, idle timeout transition, standby state, wake input condition, and resume delay

### Requirement: Real-Time Flow Parameter Reflection
The system SHALL update the displayed values within the state transition diagram in real time whenever the user modifies any Idle Limiter or Max FPS parameter.

#### Scenario: User adjusts idle timeout or target FPS
- **WHEN** the user changes the Idle FPS (Min FPS) control or Inactivity Timeout spin edit
- **THEN** the transition diagram SHALL immediately update its standby FPS and idle duration indicators to reflect the new values without requiring saving or reloading

#### Scenario: User adjusts Max FPS cap
- **WHEN** the user changes the Max FPS slider or numeric input (including setting `0` for `Unlimited`)
- **THEN** the transition diagram's Active Gameplay node SHALL immediately update to display `<= <Max> FPS` or `Unlimited` without requiring saving or reloading
