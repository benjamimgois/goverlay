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
