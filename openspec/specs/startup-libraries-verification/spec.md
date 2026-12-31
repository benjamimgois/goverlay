# startup-libraries-verification Specification

## Purpose
Ensures all mandatory upscaler and companion libraries are verified at application startup, triggers self-healing background downloads with a splash screen when files are missing, guarantees uninterrupted application access if downloads fail, and alerts the user with a notification.

## Requirements

### Requirement: Mandatory Startup Libraries Verification
The system SHALL verify the presence of mandatory companion, upscaler, frame generation, and post-processing libraries during application startup before launching the main window, auditing only libraries belonging to currently enabled functional modules.

Mandatory libraries per module include:
- When **Upscaling Ecosystem** is enabled:
  - `OptiScaler.dll` and `amd_fidelityfx_upscaler_dx12.dll` in the OptiScaler stable cache directory
  - `nvngx_dlss.dll`, `nvngx_dlssd.dll`, `nvngx_dlssg.dll`, `dlssg_to_fsr3_amd_is_better.dll`, and `fakenvapi.dll` in the OptiScaler stable cache directory
  - `Latest/amd_fidelityfx_upscaler_dx12.dll`, `4.1.2/`, `4.1.1b/`, and `4.0.2c/` in the central `FSR4/` directory
  - `amd_fidelityfx_dx12.dll` in the `optiscaler-helixsr/` directory
  - DLSS Enabler `version.dll` in the DLSS Enabler stable directory
  - `OptiPatcher.asi` plugin in the plugins cache directory
- When **Post-Processing & Shaders** is enabled:
  - `ReShade64.dll` and `ReShade32.dll` in the central ReShade directory (`~/.local/share/goverlay/reshade/bin/`)
  - Standard Shaders directory (`~/.local/share/goverlay/reshade/shaders/Shaders/`) containing default shader files
  - vkBasalt ReShade shaders repository directory (`~/.config/vkBasalt/reshade-shaders/`) containing shader files
  - vkSumi Vulkan layer binary (`libVkLayer_vksumi.so`) and manifest (`vksumi.json`)
- When **Frame Generation & Interpolation** is enabled:
  - `libVkLayer_lsfg_vk.so` and manifest (`lsfg_vk.json`)
  - MAKO renderer installation files
  - `libVkLayer_afmf.so` and manifest (`afmf.json`)
- When only **MangoHud (Core)** is enabled:
  - No external library audit is performed during startup.

#### Scenario: All mandatory libraries exist
- **WHEN** GOverlay launches and all mandatory libraries for enabled modules exist on disk
- **THEN** the system bypasses the download splash screen and displays the main application window immediately.

#### Scenario: One or more mandatory libraries are missing
- **WHEN** GOverlay launches and any mandatory library belonging to an active module is missing
- **THEN** the system displays the boot splash screen and initiates background downloads for the missing files belonging to enabled modules.

#### Scenario: vkSumi library is missing on native Linux
- **WHEN** GOverlay launches natively with Post-Processing enabled and `libVkLayer_vksumi.so` or `vksumi.json` is missing
- **THEN** `HasMissingMandatoryLibraries` returns `True` and includes vkSumi in the missing libraries list, triggering the startup boot splash.

#### Scenario: Libraries missing for a disabled module
- **WHEN** GOverlay launches and files belonging to a disabled module (such as OptiScaler or MAKO) are absent
- **THEN** the system ignores the missing files, skips downloads for that module, and boots normally.

### Requirement: Targeted Self-Healing Downloads
The system SHALL download only missing libraries without forcing a complete re-download of already installed components, using consolidated archive downloads when fetching suite components such as FSR4 builds.

#### Scenario: Only FSR4 or companion libraries missing
- **WHEN** `OptiScaler.dll` exists but central FSR4 builds are missing
- **THEN** the system preserves the existing OptiScaler installation and downloads `fsr-builds.tar.gz` to populate `FSR4/`.

#### Scenario: FSR4VK binaries missing
- **WHEN** `optiscaler-fsr4vk/` binaries are missing
- **THEN** the system initiates a background download of the latest release from `dvj5411/fsr4vk` and extracts it into `optiscaler-fsr4vk/`.

### Requirement: Fault-Tolerant Startup and Missing File Notification
The system SHALL allow GOverlay to open normally if any startup download fails and display a user notification detailing which files could not be obtained.

#### Scenario: Network download failure during startup
- **WHEN** a required file fails to download due to network failure, connection timeout, or server error
- **THEN** the boot splash closes, the main application window opens normally, and a toast notification is displayed listing the files that could not be downloaded.

### Requirement: Sandboxed Flatpak Companion Layer Provisioning
The system SHALL allow background downloading and installation of user-space Vulkan layers (`vkSumi`, `MAKO`, `lsfg-vk`, `afmf-linux`, `vkNemu`) and `DLSS-NR` inside the Flatpak user data directory (`$XDG_DATA_HOME/goverlay/`), registering layer manifests with `"enable_environment"` variables to prevent uninvited layer loading by host compositors.

#### Scenario: Provisioning user layer inside Flatpak
- **WHEN** Goverlay runs in Flatpak with a companion layer module enabled and the layer is not installed
- **THEN** the system downloads the runtime into `$XDG_DATA_HOME/goverlay/layers/<module>/`, generates the manifest with an explicit `enable_environment` key in `$XDG_DATA_HOME/vulkan/implicit_layer.d/`, and reports the module as installed.

#### Scenario: Host compositor isolation on Steam Deck
- **WHEN** a companion Vulkan layer is installed via Flatpak on SteamOS
- **THEN** the generated manifest requires an explicit environment variable to load, ensuring Gamescope does not load the layer during boot.

### Requirement: Non-Blocking Startup Checks
Startup checks that talk to the network SHALL NOT block the main window.
While checks are in flight the window SHALL remain responsive, and if a
check fails or times out the startup SHALL proceed exactly as the
"nothing to download" path does today.

#### Scenario: Slow network during startup checks
- **WHEN** GOverlay launches on a slow network and a release check takes several seconds
- **THEN** the main window stays responsive during the check, and the splash appears only if a download follows

#### Scenario: Check fails silently
- **WHEN** a startup update check fails (offline, timeout, malformed response)
- **THEN** that check reports "no update", no download is triggered by it, and the main window opens normally

### Requirement: Monotonic Weighted Startup Progress
During startup installation or updates, the system SHALL map all pending component steps onto a single continuous `0%` to `100%` range weighted by approximate download size and enforce strictly non-decreasing progress values. Standalone per-tab installations SHALL continue reporting their own `0%` to `100%` progress.

#### Scenario: Multiple components installed on first launch
- **WHEN** multiple enabled components are missing or have updates during startup
- **THEN** the boot splash progress bar advances continuously from `0%` to `100%` without decreasing when transitioning between components.

#### Scenario: Subset of components downloaded
- **WHEN** only a subset of enabled components requires installation or update
- **THEN** only those pending steps are included in the progress plan and their weighted slices span the full `0%` to `98%` range before `100%` finalization.

#### Scenario: Standalone per-tab installation unchanged
- **WHEN** a user installs or updates a single component from its own tab outside startup
- **THEN** that operation continues emitting its own independent `0%` to `100%` progress range.

### Requirement: Selective Startup Auto-Update Policy
During application startup, the system SHALL automatically download and install missing mandatory libraries for enabled modules and SHALL automatically update ONLY **OptiPatcher** and **OptiScaler Nightly** (edge builds). All other installed enabled modules (`DLSS-NR`, `OptiScaler Stable`, `DLSS Enabler`, `HelixSR`, `ReShade`, `vkSumi`, `vkPost`, `vkNemu`, `MAKO`, `lsfg-vk`, and `AFMF`) SHALL only be checked in the background for newer versions and SHALL NOT trigger automatic startup downloads or boot splash delays.

#### Scenario: Only OptiPatcher or OptiScaler Nightly has an update
- **WHEN** GOverlay launches and `OptiPatcher` or `OptiScaler Nightly` has a newer version available
- **THEN** the system updates it automatically during startup as before.

#### Scenario: DLSS-NR or another non-automatic module has an update
- **WHEN** GOverlay launches and `DLSS-NR`, `OptiScaler Stable`, `MAKO`, `ReShade`, or another non-automatic module has a newer version available (while mandatory libraries already exist)
- **THEN** the system does NOT auto-download it at startup and does NOT show the boot splash
- **AND** queues the update for display in the global blue update notification banner.

### Requirement: Global Blue Update Notification Banner
The system SHALL display a single global update notification banner anchored at the top of the main content area (above the tab strip) whenever one or more non-automatic modules have an undismissed newer version available. The banner SHALL use blue/cyan accent styling (distinct from amber missing-dependency alerts) in both Dark and Light themes, group multiple updates into a single bar (`Update` for one item, `Update All` for multiple items), provide inline download progress when updating, and provide a `Dismiss` action that permanently suppresses the banner for those module+version pairs while keeping manual updates available in the **Home** tab.

#### Scenario: Single update available
- **WHEN** exactly one non-automatic module (e.g., `DLSS-NR`) has a newer undismissed version available
- **THEN** the global blue banner displays the module name and target version alongside `Update` and `Dismiss` buttons.

#### Scenario: Multiple updates available
- **WHEN** two or more non-automatic modules have newer undismissed versions available
- **THEN** the system groups them into a single global blue banner showing the count and module list alongside `Update All` and `Dismiss` buttons.

#### Scenario: User clicks Update or Update All
- **WHEN** the user clicks `Update` or `Update All` on the global banner
- **THEN** the system downloads and installs the pending updates in a background thread
- **AND** replaces the banner actions with an inline progress bar and current status label
- **AND** hides the banner, shows a success toast notification, and refreshes the **Home** tab status upon completion.

#### Scenario: User clicks Dismiss
- **WHEN** the user clicks `Dismiss` on the global banner
- **THEN** the system hides the banner immediately and persists each shown module's dismissed version string in configuration
- **AND** does not show the banner again for those same versions on subsequent launches, while keeping manual updates available anytime in the **Home** tab.

#### Scenario: Newer version released after dismissal
- **WHEN** a previously dismissed module releases a newer version than the persisted dismissed version
- **THEN** the global blue banner appears again offering the new version.
