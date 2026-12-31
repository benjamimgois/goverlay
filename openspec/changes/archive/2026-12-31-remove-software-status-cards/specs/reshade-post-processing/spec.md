# Spec Delta

## MODIFIED Requirements

### Requirement: ReShade Post Processing Tab Layout
The system SHALL display the ReShade tab as the primary post-processing interface under the Post Processing sidebar navigation item, with the standalone vkBasalt tab hidden from the tab bar (`[ ReShade ] [ vkSumi ]`). The ReShade tab interface SHALL feature a full-width "Method" card at the top with an explicit ON/OFF toggle switch in the card header and three equal-width Frame Limiter-style selectable cards for "ReShade", "vkBasalt", and "vkPost" (with no "None" card and no subtitles), and an area below displaying the active tool's controls expanded to fill the viewport height with the bottom `Software status` card (`FStatusCard`) hidden (`Visible := False`; passive version/status reporting remains centralized on the **Home** tab). All cards in the tab SHALL use standard 4px outer margins (`MARGIN = 4`) and expand across nearly the full horizontal width (`Width = ClientWidth - 8`), matching the layout geometry of OptiScaler, and SHALL automatically reflow on scrollbox resize:
1. **Method Card** (top card): contains an ON/OFF toggle switch in the header and three clickable rounded cards for ReShade, vkBasalt, and vkPost without radio buttons or subtitles.
2. **Options Card** (compact horizontal row below Method):
   - When enabled and **ReShade** is selected: displays a full-width compact card containing hotkey Toggle capture button and default proxy DLL combobox arranged side-by-side in a single row.
   - When **vkBasalt** or **vkPost** is selected, or when the header toggle is **OFF**: the ReShade Options/Toggle card is completely hidden and omitted from the layout.
3. **Dynamic Content Area** (middle area, expanding into reclaimed bottom height):
   - When enabled and **ReShade** is selected: displays "Options" and "Shaders" (shader collection packages and Open Shaders Directory button); sets `GOVERLAY_RESHADE=1`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0`.
   - When enabled and **vkBasalt** is selected: displays vkBasalt configuration cards (Reshade Effects, Built-in Effects, and Effect Pipeline); sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=1`, and `GOVERLAY_VKPOST=0`.
   - When enabled and **vkPost** is selected: displays the `vkPost` 3-sub-tab interface with its persistent horizontal `Effect Pipeline` bar; sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=1`.
   - When the header toggle is **OFF**: keeps all three method cards visible in inactive/dimmed state, hides effect configuration cards and the ReShade notice strip, displays a message indicating post-processing is disabled, remembers the last selected method, and sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0`.
4. **Software status** (`FStatusCard`): SHALL remain hidden (`Visible := False`) across all modes; ReShade, vkBasalt, and vkPost status/updates remain on the **Home** tab.

#### Scenario: User navigates to Post processing
- **WHEN** the user clicks the "Post processing" item in the sidebar navigation rail
- **THEN** the system displays the ReShade tab with the 3-card Method card and header ON/OFF toggle spanning full width (`ClientWidth - 8`), the compact Options card directly beneath it (when enabled with ReShade active), the expanded Shaders card, and `FStatusCard` hidden.

#### Scenario: Selecting vkBasalt method
- **WHEN** the user clicks the "vkBasalt" card
- **THEN** the system ensures the header toggle is ON, highlights the vkBasalt card, hides the Options card and `FStatusCard`, displays the expanded Reshade Effects, Built-in Effects, and Effect Pipeline cards spanning full width (`ClientWidth - 8`), dims the ReShade and vkPost logos to approximately 50% brightness, and sets `GOVERLAY_VKBASALT=1`, `GOVERLAY_RESHADE=0`, and `GOVERLAY_VKPOST=0` in `bgmod.conf`.

#### Scenario: Selecting vkPost method
- **WHEN** the user clicks the "vkPost" card
- **THEN** the system ensures the header toggle is ON, highlights the vkPost card, hides the ReShade Options card and `FStatusCard`, displays the expanded 3-sub-tab `vkpost_tab.pas` UI with its persistent `Effect Pipeline` bar spanning full width (`ClientWidth - 8`), dims the ReShade and vkBasalt logos to approximately 50% brightness, and sets `GOVERLAY_VKPOST=1`, `GOVERLAY_RESHADE=0`, and `GOVERLAY_VKBASALT=0` in `bgmod.conf`.

#### Scenario: Selecting None method
- **WHEN** the user disables post-processing via the Method header toggle (replacing the removed "None" card)
- **THEN** the system keeps all three cards visible with inactive borders/fills and 50% dimmed logos, hides the Options card, notice strip, all effect cards, and `FStatusCard`, and sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0` in `bgmod.conf`.

#### Scenario: Toggling Post-Processing OFF and back ON
- **WHEN** the user switches the Method header toggle OFF
- **THEN** the system keeps all three cards visible with inactive borders/fills and 50% dimmed logos, hides the Options card, notice strip, all effect cards, and `FStatusCard`, and sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0` in `bgmod.conf`.
- **WHEN** the user switches the header toggle back ON
- **THEN** the system restores the last selected method (defaulting to "ReShade" if none was previously selected).

#### Scenario: One-click activation while toggled OFF
- **WHEN** the Method header toggle is OFF and the user clicks any method card (e.g., "vkBasalt")
- **THEN** the system turns the header toggle ON and activates that method in a single click.

#### Scenario: Resizing window with ReShade tab active
- **WHEN** the application window is resized or maximized while the ReShade tab is displayed
- **THEN** the scrollbox resize event triggers tab reflow, recalculating card bounds to maintain 4px outer margins and full horizontal span while `FStatusCard` remains hidden and active content cards expand into the reclaimed height.
