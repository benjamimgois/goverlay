# Spec Delta

## ADDED Requirements

### Requirement: Themes mural cards join spatial focus traversal

While `Themes` is active, its visible cards and the pinned `Stock` hero
SHALL be spatial-focus targets like native controls: D-Pad/stick moves
focus geometrically (across sections), auto-scroll keeps the focused card
visible, and confirm activates it like a click. On other tabs, mural
cards SHALL NOT receive focus.

#### Scenario: D-Pad traverses mural cards and scrolls to focus

- **WHEN** the user presses D-Pad directions while the `Themes` tab is
  active and focus is on a mural card
- **THEN** focus moves to the nearest card in that direction across
  sections, and the mural scrolls so the focused card is fully visible

#### Scenario: Confirm on a focused card applies its theme

- **WHEN** a mural card holds gamepad focus and the user presses the
  confirm (south) button
- **THEN** the card's theme is applied with click semantics and the
  `Active` badge moves to it

#### Scenario: Mural excluded outside the Themes tab

- **WHEN** the user switches to `Designer` or `Settings` while navigating
  by gamepad
- **THEN** mural cards no longer receive traversal focus and no focus ring
  is shown on them
