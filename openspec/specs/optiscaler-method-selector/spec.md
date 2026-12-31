## Purpose

Defines the Method selection card behavior in the OptiScaler tab, allowing users to toggle between None, OptiScaler, and DLSS Enabler with visual brightness highlighting.

## Requirements

### Requirement: Upscaler Method Selection and Visual Highlighting
The system SHALL provide a Method selector card in the OptiScaler tab spanning the full horizontal width (`CW`) with an explicit ON/OFF toggle switch in the card header and four equal-width Frame Limiter-style selectable cards for "OptiScaler", "DLSS Enabler", "HelixSR", and "DLSS-NR" (with no "None" card and no subtitles). Each PNG logo SHALL be sized proportionally using optical area balancing (`sqrt(content_w * content_h) ≈ 72px`, preserving aspect ratio with zero distortion). The active selection (when enabled) SHALL display its card with an accent border and tinted fill and its logo at 100% brightness, while unselected selections (and all cards when toggled OFF) SHALL display an inactive border/fill and logos dimmed to approximately 50% RGB brightness with preserved alpha transparency.

#### Scenario: User selects OptiScaler method
- **WHEN** the user clicks the "OptiScaler" card
- **THEN** the system ensures the header toggle is ON, highlights the OptiScaler card with accent border and tinted fill, displays the OptiScaler logo at 100% brightness, dims the DLSS Enabler, HelixSR, and DLSS-NR logos to approximately 50% brightness, and enables OptiScaler-specific version and configuration controls.

#### Scenario: User selects DLSS Enabler method
- **WHEN** the user clicks the "DLSS Enabler" card
- **THEN** the system ensures the header toggle is ON, highlights the DLSS Enabler card, displays the DLSS Enabler logo at 100% brightness, dims the OptiScaler, HelixSR, and DLSS-NR logos to approximately 50% brightness, and configures `version.dll` settings.

#### Scenario: User selects HelixSR method
- **WHEN** the user clicks the "HelixSR" card
- **THEN** the system ensures the header toggle is ON, highlights the HelixSR card, displays the HelixSR logo at 100% brightness, dims the OptiScaler, DLSS Enabler, and DLSS-NR logos to approximately 50% brightness, and configures HelixSR-specific options.

#### Scenario: User selects DLSS-NR method
- **WHEN** the user clicks the "DLSS-NR" card
- **THEN** the system ensures the header toggle is ON, highlights the DLSS-NR card, displays the DLSS-NR logo at 100% brightness, dims the OptiScaler, DLSS Enabler, and HelixSR logos to approximately 50% brightness, and reveals DLSS-NR specific architecture, model, and route configuration controls.

#### Scenario: User selects None method
- **WHEN** the user disables upscaling via the Method header toggle (replacing the removed "None" card)
- **THEN** the system persists the `none` upscaler state, keeps all four cards visible with inactive borders/fills and 50% dimmed logos, and disables/hides upscaler controls.

#### Scenario: User toggles OptiScaler Method card OFF
- **WHEN** the user switches the Method header toggle OFF
- **THEN** the system persists the existing disabled upscaler state (`none`), keeps all four cards visible with inactive borders/fills and 50% dimmed logos, disables/hides upscaler configuration controls, and remembers the last selected method.

#### Scenario: User toggles OptiScaler Method card back ON
- **WHEN** the user switches the Method header toggle ON after it was OFF
- **THEN** the system restores the last selected method (or defaults to "OptiScaler" if none was previously selected) and re-enables its configuration controls.

#### Scenario: One-click activation while toggled OFF
- **WHEN** the Method header toggle is OFF and the user clicks any method card (e.g., "HelixSR")
- **THEN** the system turns the header toggle ON and activates that clicked method in a single click.

#### Scenario: Full-width Method card layout
- **GIVEN** GOverlay is opened and the user is on the OptiScaler tab
- **WHEN** the tab performs layout reflow
- **THEN** `FOsUpscalerCard` width SHALL span the full content width `CW`
- **AND** the four method cards ("OptiScaler", "DLSS Enabler", "HelixSR", "DLSS-NR") SHALL be distributed evenly across the card width with uniform `10px` gaps
- **AND** the obsolete standalone GPU Driver card `FOsGpuCard` SHALL remain hidden
