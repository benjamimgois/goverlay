# Spec Delta

## MODIFIED Requirements

### Requirement: ReShade Post Processing Tab Layout
The system SHALL display the ReShade tab as the primary post-processing interface under the Post Processing sidebar navigation item, with the standalone vkBasalt tab hidden from the tab bar (`[ ReShade ] [ vkSumi ]`). The ReShade tab interface SHALL feature a full-width "Method" card at the top allowing selection between "None", "ReShade", "vkBasalt", and "vkPost", an area below displaying the active tool's controls, and a persistent "Software status" card at the base of the tab. All cards in the tab SHALL use standard 4px outer margins (`MARGIN = 4`) and expand across nearly the full horizontal width (`Width = ClientWidth - 8`), matching the layout geometry of OptiScaler, and SHALL automatically reflow on scrollbox resize:
1. **Method Card** (top card): contains radio buttons and clickable logos for None, ReShade (official circular RGB logo and "ReShade" text), vkBasalt (rendered typography logo), and vkPost (official `vkPostLogo` icon from `KowabungaOfficial/vkPost`), with visual dimming for inactive options. Occupies the full horizontal width of the tab (`Left = 4`, `Width = ClientWidth - 8`), distributing the four options symmetrically across four equal columns/slots.
2. **Options Card** (compact horizontal row below Method):
   - When **ReShade** is selected: displays a full-width compact card (`Height` ~56px) containing hotkey Toggle capture button and default proxy DLL combobox arranged side-by-side in a single row.
   - When **vkBasalt**, **vkPost**, or **None** is selected: the ReShade Options/Toggle card is completely hidden and omitted from the layout.
3. **Dynamic Content Area** (middle area):
   - When **ReShade** is selected: displays "Options" (compact full-width bar) and "Shaders" (shader collection packages and Open Shaders Directory button); sets `GOVERLAY_RESHADE=1`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0`. The Shaders card spans `Left = 4` to `Right = ClientWidth - 4`.
   - When **vkBasalt** is selected: displays vkBasalt configuration cards (Reshade Effects positioned directly below the Method card with expanded vertical height, Built-in Effects, and Effect Pipeline), each spanning `Left = 4` to `Right = ClientWidth - 4`; sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=1`, and `GOVERLAY_VKPOST=0`.
   - When **vkPost** is selected: displays the dedicated `vkPost` cards from `vkpost_tab.pas` (Hotkeys & Behavior, OSD & Bypass, Built-in Effects, ReShade FX Shaders, Effect Pipeline & Presets), each spanning `Left = 4` to `Right = ClientWidth - 4`; sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=1`.
   - When **None** is selected: hides effect configuration cards and displays a message indicating post-processing is disabled; sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0`.
4. **Software status** (bottom card, visible in ReShade and None modes): contains status dot and dynamically detected version information for ReShade (green/gray dot, "ReShade", `<version> (Add-on Edition)`), vkBasalt (green/gray dot, "vkBasalt", detected version string), and vkPost (green/gray dot, "vkPost", detected version string), alongside update action buttons, spanning `Left = 4` to `Right = ClientWidth - 4`.

#### Scenario: User navigates to Post processing
- **WHEN** the user clicks the "Post processing" item in the sidebar navigation rail
- **THEN** the system displays the ReShade tab with the 4-column Method card spanning full width (`ClientWidth - 8`), the compact Options card directly beneath it spanning full width, the Shaders card, and the Software status card at the base showing ReShade, vkBasalt, and vkPost status, with a uniform 4px outer margin on both sides.

#### Scenario: Selecting vkBasalt method
- **WHEN** the user selects the "vkBasalt" option in the Method card
- **THEN** the system displays the Method card spanning full width, completely hides the Options card, positions the Reshade Effects card directly below the Method card with expanded vertical height, followed by Built-in Effects and Effect Pipeline spanning full width (`ClientWidth - 8`), dims the None, ReShade, and vkPost logos, and sets `GOVERLAY_VKBASALT=1`, `GOVERLAY_RESHADE=0`, and `GOVERLAY_VKPOST=0` in `bgmod.conf`.

#### Scenario: Selecting vkPost method
- **WHEN** the user selects the "vkPost" option in the Method card
- **THEN** the system displays the Method card spanning full width, hides the ReShade Options card, displays all `vkpost_tab.pas` configuration cards spanning full width (`ClientWidth - 8`), dims the None, ReShade, and vkBasalt logos, and sets `GOVERLAY_VKPOST=1`, `GOVERLAY_RESHADE=0`, and `GOVERLAY_VKBASALT=0` in `bgmod.conf`.

#### Scenario: Selecting None method
- **WHEN** the user selects the "None" option in the Method card
- **THEN** the system displays the Method card spanning full width, hides the Options card and all effect cards, dims the ReShade, vkBasalt, and vkPost logos, sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0` in `bgmod.conf`, and keeps the Software status card visible at the base.

#### Scenario: Resizing window with ReShade tab active
- **WHEN** the application window is resized or maximized while the ReShade tab is displayed
- **THEN** the scrollbox resize event triggers tab reflow, recalculating card bounds to maintain 4px outer margins and full horizontal span for the 4-column Method card and visible content cards without clipping or dead space.

### Requirement: Method Platform Compatibility Indicators and Contextual Notice
The system SHALL display centered platform compatibility subtitles (`Disabled` under None, `Windows / Proton` under ReShade, `Native & Proton` under vkBasalt, `Vulkan / OpenGL / Proton` under vkPost) and descriptive hover tooltips on the Post Processing Method card options, and SHALL display a non-blocking contextual notice strip below the Method card whenever ReShade is selected, adapting the message when a native Linux game profile is active.

#### Scenario: Viewing ReShade under Global profile or Windows/Proton game
- **WHEN** ReShade is the selected Post Processing method and the active profile is Global or a Windows/Proton game
- **THEN** the system displays a subtle informational notice below the Method card stating that ReShade only works with Windows/Proton games and will not appear in PasCube preview (suggesting vkBasalt or vkPost for native Linux).

#### Scenario: Viewing ReShade under a Native Linux game profile
- **WHEN** ReShade is the selected Post Processing method and the active game's directory contains native Linux executables/scripts without a Windows `.exe` executable
- **THEN** the system displays a non-blocking warning notice below the Method card indicating that a native Linux game was detected and recommending switching to vkBasalt or vkPost, while still allowing the user to keep ReShade selected if forcing Proton.

#### Scenario: Dual-platform game folder containing a Windows executable
- **WHEN** the active game's directory contains both Linux binaries/scripts and a Windows `.exe` executable
- **THEN** the system does NOT trigger the native-Linux warning notice and displays the standard Windows/Proton informational notice instead.

#### Scenario: Switching to vkBasalt or None
- **WHEN** the user selects `vkBasalt` or `None` in the Method card
- **THEN** the system hides the ReShade contextual platform notice strip and reflows the tab layout.

#### Scenario: Switching to vkPost
- **WHEN** the user selects `vkPost` in the Method card
- **THEN** the system hides the ReShade contextual platform notice strip and reflows the tab layout.

### Requirement: PasCube Preview vkBasalt Activation Gating
The system SHALL export `ENABLE_VKBASALT=1` for PasCube/vkcube preview launches only when the Post Processing sidebar toggle is enabled AND `vkBasalt` is the active Post Processing method; otherwise, the system SHALL explicitly disable vkBasalt in the preview launch environment (`ENABLE_VKBASALT=0 DISABLE_VKBASALT=1`).

#### Scenario: Launching PasCube preview with ReShade or None selected
- **WHEN** the user launches or reloads PasCube/vkcube preview while Post Processing is set to `None` or `ReShade` (or while Post Processing is toggled off)
- **THEN** the preview launch environment includes `ENABLE_VKBASALT=0` and `DISABLE_VKBASALT=1` and omits `ENABLE_VKBASALT=1`.

#### Scenario: Launching PasCube preview with vkPost selected
- **WHEN** the user launches or reloads PasCube/vkcube preview while Post Processing is set to `vkPost`
- **THEN** the preview launch environment includes `ENABLE_VKBASALT=0` and `DISABLE_VKBASALT=1` and omits `ENABLE_VKBASALT=1`.

#### Scenario: Launching PasCube preview with vkBasalt selected and enabled
- **WHEN** the user launches or reloads PasCube/vkcube preview while Post Processing is toggled on AND `vkBasalt` is the selected method
- **THEN** the preview launch environment includes `VKBASALT_CONFIG_FILE` (when applicable) and `ENABLE_VKBASALT=1`.

### Requirement: First-Run Post-Processing Module Platform Descriptions
The Component Setup (first-run / Manage Modules) dialog SHALL clearly state platform compatibility in the vkBasalt, vkPost, and ReShade module descriptions.

#### Scenario: Viewing Post-Processing modules in Component Setup
- **WHEN** the user opens the Component Setup or Manage Integrations & Modules dialog
- **THEN** the vkBasalt card description states support for Native Linux and Proton (Vulkan) games, the vkPost card description states support for Vulkan, OpenGL & Proton games, and the ReShade card description states support for Windows / Proton games only.
