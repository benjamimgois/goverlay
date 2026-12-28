# Spec Delta

## MODIFIED Requirements

### Requirement: Granular Tool Summary Rows with Quick Toggles and Direct Navigation
The system SHALL display section-grouped Hub rows: **Monitoring** (MangoHud), **Upscaling, Frame Gen & Limiter** (Upscaler, monochrome-icon Frame Generation, vkNemu Frame Limiter), **Post-Processing** (mutually exclusive ReShade/vkBasalt/vkPost plus independent vkSumi), and **System & Environment** (Environment Variables & Proton). Disabled modules SHALL be hidden, and sidebar indicators SHALL include `GOVERLAY_VKNEMU` (Upscalers) and `GOVERLAY_VKSUMI` (Post processing).

#### Scenario: User toggles a tool from the Hub
- **WHEN** the user clicks the quick toggle switch on a tool row (e.g., Frame Generation, Post-Processing, or vkSumi)
- **THEN** the system updates the corresponding flag in `bgmod.conf`, refreshes the row summary, synchronizes the sidebar aggregate indicator (including `GOVERLAY_VKNEMU` for Upscalers and `GOVERLAY_VKSUMI` for Post processing) and in-place card badge, and does NOT navigate away from the Hub.

#### Scenario: User clicks a tool row to customize it
- **WHEN** the user clicks the body of a tool row outside its quick toggle switch
- **THEN** the system navigates directly to that tool's configuration tab or sub-tab in the active context (selected game or Global).

#### Scenario: Disabled module is hidden
- **WHEN** a module is disabled in Goverlay's module configuration
- **THEN** the corresponding row(s) are omitted from the Profile Hub.

#### Scenario: User toggles vkSumi independently from Post-Processing
- **WHEN** the user toggles the **vkSumi** row in the Profile Hub
- **THEN** the system updates only `GOVERLAY_VKSUMI` without altering the active ReShade, vkBasalt, or vkPost selection, and clicking the **vkSumi** row body navigates to `vksumiTabSheet`.

#### Scenario: User opens vkNemu from the Hub
- **WHEN** the user clicks the **vkNemu (Frame Limiter)** row body under **Upscaling, Frame Gen & Limiter**
- **THEN** the system opens the **Upscalers** section with the **Frame Limiter** sub-tab active.
