# Spec Delta

## ADDED Requirements

### Requirement: On-screen Close button for fullscreen Game Mode
PasCube SHALL render a persistent, clickable `CLOSE` button over its overlay in all phases (idle menu, benchmark execution, results carousel, and methodology dialog) so users without a compositor window titlebar can exit the application.

#### Scenario: Close button visible across screens
- **WHEN** PasCube renders the idle menu, benchmark overlay, results overlay, or methodology dialog
- **THEN** the top-left `CLOSE` button remains visible with hover/press feedback and without covering slide text or controls

#### Scenario: Click closes PasCube
- **WHEN** the user presses and releases the pointer over the `CLOSE` button
- **THEN** PasCube terminates cleanly without starting cube drag or any underlying overlay action

#### Scenario: Press canceled outside button
- **WHEN** the pointer is pressed on `CLOSE` and released outside its bounds
- **THEN** PasCube stays open and no underlying action is triggered
