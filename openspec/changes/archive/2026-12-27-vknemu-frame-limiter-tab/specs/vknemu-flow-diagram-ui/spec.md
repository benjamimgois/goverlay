# Spec Delta

## MODIFIED Requirements

### Requirement: Interactive Idle Limiter State Transition Diagram
The system SHALL display an interactive visual flow diagram representing the state progression of the Idle Limiter across active gameplay, idle standby, and game resumption inside the **Frame Limiter** sub-tab under **Upscalers**.

#### Scenario: Displaying state progression diagram
- **WHEN** the user inspects the Idle Limiter (vkNemu) section on the **Frame Limiter** sub-tab under **Upscalers**
- **THEN** the system SHALL render a behavior flow card showing the active game state, idle timeout transition, standby state, wake input condition, and resume delay
