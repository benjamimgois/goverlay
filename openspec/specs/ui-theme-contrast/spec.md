# ui-theme-contrast Specification

## Purpose
Ensures all controls, buttons, and selection inputs maintain legible text contrast against their backgrounds regardless of the desktop environment theme (including hybrid and light KDE Plasma themes).

## Requirements

### Requirement: Filter radio buttons text contrast
The system SHALL display filter radio button labels with explicit high-contrast text color against the card background across all desktop environment styles.

#### Scenario: Filter radio buttons under dark theme
- **WHEN** GOverlay runs in dark theme or under a hybrid light/dark desktop theme
- **THEN** radio button labels in the Filters card (None, Bicubic, Trilinear, Retro) are rendered with white readable text against the dark card background

#### Scenario: Filter radio buttons under light theme
- **WHEN** GOverlay runs in light theme
- **THEN** radio button labels in the Filters card are rendered with dark readable text against the light card background
### Requirement: Shortcut capture button contrast
The system SHALL render key capture buttons with consistent foreground text and background colors matching the active GOverlay theme across all tabs by explicitly synchronizing both Qt stylesheets and the underlying widget palette.

#### Scenario: Key capture buttons under hybrid or light desktop theme
- **WHEN** the user inspects HUD Toggle Key, Limit toggle key, or Logging toggle key under a hybrid or light desktop theme
- **THEN** the buttons render readable white text over their styled background rather than inheriting the system desktop's dark text color
### Requirement: Columns stepper buttons contrast
The system SHALL render the plus and minus column stepper buttons with explicit foreground text colors matching the active GOverlay theme by synchronizing the Qt widget palette ButtonText and WindowText roles alongside the stylesheet.

#### Scenario: Columns stepper buttons display
- **WHEN** the user views the Columns panel in the Visual tab
- **THEN** the minus and plus button symbols are clearly legible with high contrast against the button background
### Requirement: Selection controls in generic cards
The system SHALL ensure both checkboxes and radio buttons in generic card containers maintain theme-appropriate foreground colors.

#### Scenario: Radio buttons inside generic cards
- **WHEN** a card container containing radio buttons is refreshed with the active theme
- **THEN** all radio buttons inside the container receive explicit text color styling matching the container theme
### Requirement: TBitBtn controls palette synchronization across cards and tabs
The system SHALL ensure all `TBitBtn` controls across all tabs (including Metrics toggles `gpuframesjouleBitBtn`, `coreloadtypeBitBtn`, `cpuframesjouleBitBtn`, Performance toggles `fpsavgBitBtn`, `frametimetypeBitBtn`, and generic card buttons) synchronize their underlying Qt palette `QPaletteButtonText` and `QPaletteWindowText` roles to match the active GOverlay theme text color.

#### Scenario: Metrics toggle buttons under hybrid KDE theme
- **WHEN** the user views the Metrics tab under Kubuntu or KDE Breeze Light/Hybrid desktop theme
- **THEN** toggle buttons such as "Frames / Joule", "% Percent", and "1% low" display high-contrast white text matching the dark card theme

#### Scenario: Generic cards refreshed with active theme
- **WHEN** generic cards containing `TBitBtn` controls are rendered or refreshed via `UpdateGenericCardTheme`
- **THEN** each contained `TBitBtn` receives both explicit stylesheet rules and Qt palette synchronization
### Requirement: Icon buttons keep legible text after runtime caption or icon changes
The system SHALL keep the label of every button that displays an icon (such as "Frames / Joule", "Joules / Frame", "Percent", "Graph") legible against its background in the active GOverlay theme, at first display and after the user toggles the button or a configuration is loaded, regardless of the desktop palette.

#### Scenario: Metrics efficiency button on Kubuntu theme
- **WHEN** the user opens the Metrics tab on the official Kubuntu (Breeze) theme
- **THEN** the "Frames / Joule" buttons and the "Percent" button show clearly readable text with high contrast against the card

#### Scenario: Button toggled by the user
- **WHEN** the user clicks the efficiency or core-load-type button so its caption and icon change
- **THEN** the new label remains equally legible
### Requirement: Lossless Scaling status buttons contrast
The system SHALL render the action buttons of the Frame Interpolation "Software Status" card (browse, check updates, install MAKO / install update, lsfg-vk Assistant, lsfg-vk install, AFMF install) with legible text in both enabled and disabled states, and enabled buttons SHALL NOT look disabled.

#### Scenario: Status card on Kubuntu theme
- **WHEN** the user views the Upscalers → Frame Interpolation tab on the official Kubuntu theme
- **THEN** "Install MAKO" / "Install update" and "lsfg-vk Assistant" display readable text with the same prominence as other enabled buttons

#### Scenario: Theme switch
- **WHEN** the user switches between dark and light GOverlay themes
- **THEN** these buttons update their text and background colors consistently
### Requirement: About dialog tab bar contrast
The system SHALL style the tab bar of the About dialog so tab captions are readable in both selected and unselected states under the active GOverlay theme, independent of the desktop palette.

#### Scenario: About dialog on Kubuntu theme
- **WHEN** the user opens the About dialog on the official Kubuntu theme
- **THEN** both the "About" and "License" tabs show readable captions, and the selected tab is visually distinguishable from the other

#### Scenario: About dialog in light GOverlay theme
- **WHEN** the user opens the About dialog with the light GOverlay theme
- **THEN** the tab captions and tab backgrounds have sufficient contrast
