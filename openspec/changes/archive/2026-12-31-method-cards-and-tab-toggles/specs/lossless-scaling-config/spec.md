# Spec Delta

## MODIFIED Requirements

### Requirement: Multi-Engine Interpolation Method Selection
The system SHALL provide a Method selector card with an explicit ON/OFF toggle switch in the card header and three equal-width Frame Limiter-style selectable cards for "lsfg-vk", "MAKO", and "AFMF" (with no "None" card, no radio buttons, and no subtitles), persisting the selection in `bgmod.conf`. Each PNG logo SHALL be sized proportionally using optical area balancing (`sqrt(content_w * content_h) ≈ 72px`, preserving aspect ratio with zero distortion). The active method card (when enabled) SHALL display an accent border, tinted fill, and its logo at 100% full brightness; unselected cards (and all cards when toggled OFF) SHALL display an inactive border/fill and logos dimmed to approximately 50% RGB brightness with preserved alpha transparency. The containing tab and all UI references SHALL be titled "Frame Interpolation".

#### Scenario: User selects None method
- **WHEN** user disables frame interpolation via the Method header toggle (replacing the removed "None" card)
- **THEN** system sets `GOVERLAY_LOSSLESS=0`, sets `INTERPOLATION_METHOD=none` in `bgmod.conf`, keeps all three cards visible with inactive borders/fills and 50% dimmed logos, and disables frame generation injection flags.

#### Scenario: User toggles Frame Interpolation OFF
- **WHEN** user switches the Method header toggle OFF
- **THEN** system sets `GOVERLAY_LOSSLESS=0`, sets `INTERPOLATION_METHOD=none` in `bgmod.conf`, keeps all three cards visible with inactive borders/fills and 50% dimmed logos, disables frame generation injection flags, and remembers the last selected method.

#### Scenario: User toggles Frame Interpolation back ON
- **WHEN** user switches the Method header toggle ON after it was OFF
- **THEN** system restores the last selected method (or defaults to "lsfg-vk" if none was previously selected) and re-enables its configuration controls.

#### Scenario: One-click activation while toggled OFF
- **WHEN** the Method header toggle is OFF and the user clicks any method card (e.g., "MAKO")
- **THEN** system turns the header toggle ON and activates that method in a single click.

#### Scenario: User selects lsfg-vk method
- **WHEN** user clicks the "lsfg-vk" card
- **THEN** system ensures the header toggle is ON, sets `GOVERLAY_LOSSLESS=1`, sets `INTERPOLATION_METHOD=lsfg` in `bgmod.conf`, highlights the "lsfg-vk" card with 100% logo brightness while dimming MAKO and AFMF to approximately 50% brightness, and switches the middle UI to the streamlined lsfg-vk controls.

#### Scenario: User selects MAKO method
- **WHEN** user clicks the "MAKO" card
- **THEN** system ensures the header toggle is ON, sets `GOVERLAY_LOSSLESS=1`, sets `INTERPOLATION_METHOD=mako` in `bgmod.conf`, highlights the "MAKO" card with 100% logo brightness while dimming lsfg-vk and AFMF to approximately 50% brightness, and displays the full MAKO configuration suite.

#### Scenario: User selects AFMF method
- **WHEN** user clicks the "AFMF" card
- **THEN** system ensures the header toggle is ON, sets `GOVERLAY_LOSSLESS=1`, sets `INTERPOLATION_METHOD=afmf` in `bgmod.conf`, highlights the "AFMF" card with 100% logo brightness while dimming lsfg-vk and MAKO to approximately 50% brightness, and switches the configuration cards to the AFMF parameter suite.
