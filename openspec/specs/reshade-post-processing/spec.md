## Purpose

Provides native ReShade management, shader collection downloads, UI controls, and Proton/Wine game injection via bgmod on Linux and SteamOS.

## Requirements

### Requirement: ReShade Post Processing Tab Layout
The system SHALL display the ReShade tab as the primary post-processing interface under the Post Processing sidebar navigation item, with the standalone vkBasalt tab hidden from the tab bar (`[ ReShade ] [ vkSumi ]`). The ReShade tab interface SHALL feature a full-width "Method" card at the top with an explicit ON/OFF toggle switch in the card header and three equal-width Frame Limiter-style selectable cards for "ReShade", "vkBasalt", and "vkPost" (with no "None" card and no subtitles), an area below displaying the active tool's controls, and a persistent "Software status" card at the base of the tab. All cards in the tab SHALL use standard 4px outer margins (`MARGIN = 4`) and expand across nearly the full horizontal width (`Width = ClientWidth - 8`), matching the layout geometry of OptiScaler, and SHALL automatically reflow on scrollbox resize:
1. **Method Card** (top card): contains an ON/OFF toggle switch in the header and three clickable rounded cards for ReShade, vkBasalt, and vkPost without radio buttons or subtitles. Each PNG logo SHALL be sized proportionally using optical area balancing (`sqrt(content_w * content_h) ≈ 72px`, preserving aspect ratio with zero distortion). Active selection (when enabled) renders with accent border, tinted fill, and 100% logo brightness; unselected options (and all cards when toggled OFF) render with inactive border/fill and logos dimmed to approximately 50% RGB brightness with preserved alpha transparency. Occupies the full horizontal width of the tab (`Left = 4`, `Width = ClientWidth - 8`), distributing the three options symmetrically across three equal slots with `10px` gaps.
2. **Options Card** (compact horizontal row below Method):
   - When enabled and **ReShade** is selected: displays a full-width compact card (`Height` ~56px) containing hotkey Toggle capture button and default proxy DLL combobox arranged side-by-side in a single row.
   - When **vkBasalt** or **vkPost** is selected, or when the header toggle is **OFF**: the ReShade Options/Toggle card is completely hidden and omitted from the layout.
3. **Dynamic Content Area** (middle area):
   - When enabled and **ReShade** is selected: displays "Options" (compact full-width bar) and "Shaders" (shader collection packages and Open Shaders Directory button); sets `GOVERLAY_RESHADE=1`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0`. The Shaders card spans `Left = 4` to `Right = ClientWidth - 4`.
   - When enabled and **vkBasalt** is selected: displays vkBasalt configuration cards (Reshade Effects positioned directly below the Method card with expanded vertical height, Built-in Effects, and Effect Pipeline), each spanning `Left = 4` to `Right = ClientWidth - 4`; sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=1`, and `GOVERLAY_VKPOST=0`.
   - When enabled and **vkPost** is selected: displays the redesigned `vkPost` 3-sub-tab interface (`Built-in Effects`, `ReShade FX`, `Hotkeys, OSD & Bypass`) with its persistent horizontal `Effect Pipeline` bar from `vkpost_tab.pas`, each spanning `Left = 4` to `Right = ClientWidth - 4`; sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=1`.
   - When the header toggle is **OFF**: keeps all three method cards visible in inactive/dimmed state, hides effect configuration cards and the ReShade notice strip, displays a message indicating post-processing is disabled, remembers the last selected method, and sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0`.
4. **Software status** (bottom card, visible in ReShade and disabled states): contains status dot and dynamically detected version information for ReShade (green/gray dot, "ReShade", `<version> (Add-on Edition)`), vkBasalt (green/gray dot, "vkBasalt", detected version string), and vkPost (green/gray dot, "vkPost", detected version string), alongside update action buttons, spanning `Left = 4` to `Right = ClientWidth - 4`.

#### Scenario: User navigates to Post processing
- **WHEN** the user clicks the "Post processing" item in the sidebar navigation rail
- **THEN** the system displays the ReShade tab with the 3-card Method card and header ON/OFF toggle spanning full width (`ClientWidth - 8`), the compact Options card directly beneath it spanning full width (when enabled with ReShade active), the Shaders card, and the Software status card at the base showing ReShade, vkBasalt, and vkPost status, with a uniform 4px outer margin on both sides.

#### Scenario: Selecting vkBasalt method
- **WHEN** the user clicks the "vkBasalt" card
- **THEN** the system ensures the header toggle is ON, highlights the vkBasalt card, completely hides the Options card, positions the Reshade Effects card directly below the Method card with expanded vertical height, followed by Built-in Effects and Effect Pipeline spanning full width (`ClientWidth - 8`), dims the ReShade and vkPost logos to approximately 50% brightness, and sets `GOVERLAY_VKBASALT=1`, `GOVERLAY_RESHADE=0`, and `GOVERLAY_VKPOST=0` in `bgmod.conf`.

#### Scenario: Selecting vkPost method
- **WHEN** the user clicks the "vkPost" card
- **THEN** the system ensures the header toggle is ON, highlights the vkPost card with optically balanced logo proportions, hides the ReShade Options card, displays the 3-sub-tab `vkpost_tab.pas` UI with its persistent `Effect Pipeline` bar spanning full width (`ClientWidth - 8`), dims the ReShade and vkBasalt logos to approximately 50% brightness, and sets `GOVERLAY_VKPOST=1`, `GOVERLAY_RESHADE=0`, and `GOVERLAY_VKBASALT=0` in `bgmod.conf`.

#### Scenario: Selecting None method
- **WHEN** the user disables post-processing via the Method header toggle (replacing the removed "None" card)
- **THEN** the system keeps all three cards visible with inactive borders/fills and 50% dimmed logos, hides the Options card, notice strip, and all effect cards, sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0` in `bgmod.conf`, and keeps the Software status card visible at the base.

#### Scenario: Toggling Post-Processing OFF and back ON
- **WHEN** the user switches the Method header toggle OFF
- **THEN** the system keeps all three cards visible with inactive borders/fills and 50% dimmed logos, hides the Options card, notice strip, and all effect cards, sets `GOVERLAY_RESHADE=0`, `GOVERLAY_VKBASALT=0`, and `GOVERLAY_VKPOST=0` in `bgmod.conf`, and keeps the Software status card visible at the base.
- **WHEN** the user switches the header toggle back ON
- **THEN** the system restores the last selected method (defaulting to "ReShade" if none was previously selected).

#### Scenario: One-click activation while toggled OFF
- **WHEN** the Method header toggle is OFF and the user clicks any method card (e.g., "vkBasalt")
- **THEN** the system turns the header toggle ON and activates that method in a single click.

#### Scenario: Resizing window with ReShade tab active
- **WHEN** the application window is resized or maximized while the ReShade tab is displayed
- **THEN** the scrollbox resize event triggers tab reflow, recalculating card bounds to maintain 4px outer margins and full horizontal span for the 3-card Method card and visible content cards without clipping or dead space.

### Requirement: Official ReShade Runtime Installation with Add-on Support
The system SHALL discover the latest ReShade Add-on release dynamically at runtime, download the corresponding official ReShade setup executable with Add-on support, extract `ReShade64.dll` and `ReShade32.dll` using 7z, persist the installed version in `version.txt` under the ReShade root, and store binaries in the centralized ReShade binary directory.

#### Scenario: Automated runtime extraction during startup
- **WHEN** the startup download thread detects missing ReShade binaries
- **THEN** it resolves the latest available ReShade Add-on version, downloads the official installer executable, extracts `ReShade64.dll` and `ReShade32.dll` via 7z into `~/.local/share/goverlay/reshade/bin/`, records the version in `~/.local/share/goverlay/reshade/version.txt`, and reports progress to the splash screen.

#### Scenario: On-demand update via Check updates button
- **WHEN** the user clicks the "Check updates" button in the ReShade tab
- **THEN** the system queries the latest remote ReShade release tag or download URL, downloads and extracts the newest Add-on setup executable if an update is available or forced, updates `version.txt`, flushes console output with explicit success messages, and refreshes the Software status card with the new version.

### Requirement: Shader Package Management
The system SHALL provide an interface inside the "Shaders" card displaying status and reinstall/update controls for all five shader collections (Standard Effects, SweetFX, qUINT, AstrayFX, Prod80), SHALL provide a button to open `~/.local/share/goverlay/reshade/shaders/`, and SHALL automatically provision all five packs into that shared directory whenever `ReShade`, `vkBasalt`, or `vkPost` is enabled (installing Standard Effects first so `ReShade.fxh` and `ReShadeUI.fxh` are guaranteed).

#### Scenario: Installing optional shader pack
- **WHEN** the user clicks "Install" for an optional shader collection (such as SweetFX or qUINT)
- **THEN** the system downloads the archive, extracts its shaders and textures into the centralized ReShade shaders directory, and updates the collection status to installed.

#### Scenario: Provisioning Standard Effects headers when Shaders directory already exists
- **WHEN** ReShade runtime installation or an optional shader pack installation runs and `Shaders/ReShade.fxh` or `Shaders/ReShadeUI.fxh` is missing even though `Shaders/` exists
- **THEN** the system downloads and extracts Standard Effects (`crosire/reshade-shaders`) so all dependent shaders can resolve `#include "ReShade.fxh"` and `#include "ReShadeUI.fxh"`.

#### Scenario: Opening shaders directory
- **WHEN** the user clicks the "Open Shaders Directory" button in the "Shaders" card
- **THEN** the system opens the file manager at `~/.local/share/goverlay/reshade/shaders/`.

#### Scenario: Automatic 5-pack provisioning when any post-processing engine is enabled
- **WHEN** Goverlay starts or installs with any of `ReShade`, `vkBasalt`, or `vkPost` enabled and any of the five shader packs is missing
- **THEN** Goverlay downloads and extracts the missing packs into `~/.local/share/goverlay/reshade/shaders/` so all three engines share the exact same shader base, and the `Shaders` card displays all five packs as installed.

### Requirement: Wine and Proton Path Translation in ReShade Configuration
The system SHALL generate and maintain `ReShade.ini` referencing centralized shader and texture directories using Wine drive notation (`Z:\...`). When running via a Flatpak game profile, the system SHALL resolve the centralized directories from the sandboxed Flatpak data path (`~/.var/app/io.github.benjamimgois.goverlay/data/goverlay/reshade/...`) rather than host `$XDG_DATA_HOME`, SHALL include both `/var/home` and `/home` search path variants to accommodate symlinked immutable filesystems, and SHALL unconditionally synchronize `EffectSearchPaths` and `TextureSearchPaths` in the target game's `ReShade.ini` regardless of whether `PreserveIni` is enabled, ensuring shaders are discovered without manual user configuration.

#### Scenario: Generating ReShade configuration for a game
- **WHEN** ReShade is deployed for a game
- **THEN** the system writes a `ReShade.ini` file in the game directory where `EffectSearchPaths` and `TextureSearchPaths` point to the centralized shaders path converted with `Z:\` and backslashes.

#### Scenario: Generating ReShade configuration under Flatpak on OSTree systems
- **WHEN** ReShade is deployed for a game via a `bgmod` wrapper configured by GOverlay running in Flatpak
- **THEN** the system writes `EffectSearchPaths` and `TextureSearchPaths` referencing the sandboxed Flatpak shader directory (`Z:\var\home\<user>\.var\app\io.github.benjamimgois.goverlay/data/goverlay/reshade/shaders/Shaders` and `Textures`)
- **AND** appends the corresponding `/home` symlink variant (`Z:\home\<user>\.var\app\...`) so shaders and textures are fully discovered regardless of container path resolution.

#### Scenario: Preserving user INI while updating search paths
- **WHEN** a game launches with an existing `ReShade.ini` and `PreserveIni=true`
- **THEN** `bgmod` preserves user presets, keybindings, and tweaks in `ReShade.ini`
- **AND** updates `EffectSearchPaths` and `TextureSearchPaths` to guarantee all centralized and Flatpak shader directories remain active and valid.

### Requirement: Game-Level Injection and Proxy DLL Deployment via bgmod
The system SHALL allow enabling ReShade per game, deploying the runtime DLL under a user-selected proxy filename (`dxgi.dll`, `d3d11.dll`, `d3d12.dll`, `d3d9.dll`, `opengl32.dll`), configuring `WINEDLLOVERRIDES`, and recording the deployed proxy in `goverlay.vars`. When `bgmod` runs from a Flatpak game profile, it SHALL resolve the source runtime DLL and default settings from the sandboxed Flatpak data path.

#### Scenario: Launching game with ReShade enabled
- **WHEN** a game configured with ReShade launches via bgmod
- **THEN** bgmod copies the ReShade runtime DLL to the target proxy name, copies or generates `ReShade.ini`, sets the corresponding `WINEDLLOVERRIDES`, and records `reshadeproxy=<name>` in `goverlay.vars`.

#### Scenario: Launching game with ReShade enabled under Flatpak
- **WHEN** a game configured with ReShade launches via `bgmod` originating from a Flatpak profile
- **THEN** `bgmod` copies `ReShade64.dll` from the sandboxed Flatpak binary directory (`~/.var/app/io.github.benjamimgois.goverlay/data/goverlay/reshade/bin/ReShade64.dll`) into the game directory
- **AND** reads default key overlay preferences from the sandboxed `ReShade.ini`.

#### Scenario: Safe cleanup of ReShade proxy
- **WHEN** ReShade is disabled for a game or uninstalled
- **THEN** the system removes only the proxy DLL recorded in `goverlay.vars` under `reshadeproxy`, leaving all non-GOverlay files intact.

### Requirement: Method Platform Compatibility Indicators and Contextual Notice
The system SHALL NOT display subtitles inside the Post Processing Method cards. Instead, the system SHALL include platform compatibility labels (`Proton` for ReShade, `Native / Proton` for vkBasalt and vkPost) inside each card's descriptive hover tooltip (`Hint`), and SHALL display a non-blocking contextual notice strip below the Method card whenever the Method toggle is ON and ReShade is selected, adapting the message when a native Linux game profile is active.

#### Scenario: Viewing ReShade under Global profile or Windows/Proton game
- **WHEN** the Method toggle is ON, ReShade is the selected Post Processing method, and the active profile is Global or a Windows/Proton game
- **THEN** the system displays a subtle informational notice below the Method card stating that ReShade only works with Windows/Proton games and will not appear in PasCube preview (use vkBasalt for native Linux).

#### Scenario: Viewing ReShade under a Native Linux game profile
- **WHEN** the Method toggle is ON, ReShade is the selected Post Processing method, and the active game's directory contains native Linux executables/scripts without a Windows `.exe` executable
- **THEN** the system displays a non-blocking warning notice below the Method card indicating that a native Linux game was detected and recommending switching to vkBasalt or vkPost, while still allowing the user to keep ReShade selected if forcing Proton.

#### Scenario: Dual-platform game folder containing a Windows executable
- **WHEN** the active game's directory contains both Linux binaries/scripts and a Windows `.exe` executable
- **THEN** the system does NOT trigger the native-Linux warning notice and displays the standard Windows/Proton informational notice instead.

#### Scenario: Switching to vkBasalt or None
- **WHEN** the user selects `vkBasalt` or toggles the Method header switch OFF (replacing the removed "None" card)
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

### Requirement: User-Space vkBasalt Software Status Detection
The system SHALL detect vkBasalt installation in the Post Processing Software Status card using both package-manager version queries and user-space/system layer detection, displaying a green status indicator and `"Installed"` fallback when vkBasalt is installed without a distro package version.

#### Scenario: vkBasalt installed in user space without distro package version
- **WHEN** vkBasalt is installed in user space (such as AppImage auto-install) and package-manager version lookup returns empty
- **THEN** the Software Status card displays a green status dot for vkBasalt and `"Installed"` as the status label instead of a gray dot and `"—"`.

#### Scenario: vkBasalt not installed
- **WHEN** neither system/distro vkBasalt nor user-space vkBasalt is installed
- **THEN** the Software Status card displays a gray status dot and `"—"` for vkBasalt.

### Requirement: First-Run Post-Processing Module Platform Descriptions
The Component Setup (first-run / Manage Modules) dialog SHALL clearly state platform compatibility in the vkBasalt, vkPost, and ReShade module descriptions.

#### Scenario: Viewing Post-Processing modules in Component Setup
- **WHEN** the user opens the Component Setup or Manage Integrations & Modules dialog
- **THEN** the vkBasalt card description states support for Native Linux and Proton (Vulkan) games, the vkPost card description states support for Vulkan, OpenGL & Proton games, and the ReShade card description states support for Windows / Proton games only.
