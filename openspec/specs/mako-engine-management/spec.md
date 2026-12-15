## Purpose

Manages the dynamic discovery, download, user-space installation, version tracking, boot-time provisioning, and DLL compatibility validation of the standalone MAKO Renderer for Vulkan frame generation and spatial scaling.

## Requirements

### Requirement: Dynamic Download and Headless Installation of MAKO Renderer
The system SHALL support querying GitHub releases for the MAKO repository, downloading the latest native Linux `MAKO-Renderer-*-linux.tar.xz` archive matching the `render-v*` release tags (strictly excluding `-flatpaks.tar.xz` packages), and performing a non-interactive user-space installation, using `render-v5.5.0` as the fallback baseline when remote discovery is unavailable during initial installation and deploying `lib/mako-fg/*`, `bin/mako-cli`, and `bin/mako-shader-tool` alongside `~/.local/share/mako-render/lib/libmako-render.so` in the direct extraction fallback.

#### Scenario: Installing MAKO Renderer when not present
- **WHEN** user clicks the "Install MAKO" button or triggers dynamic installation on the Lossless Scaling tab
- **THEN** system downloads the latest native Linux renderer archive (`*-linux.tar.xz`) with progress feedback, extracts it, executes the headless installer (`MAKO_INSTALLER_ASSUME_YES=1 MAKO_INSTALLER_NO_LAUNCH=1`), and updates the UI status upon completion.

#### Scenario: Upgrading MAKO Renderer when update is available
- **WHEN** user clicks the "Install update" button
- **THEN** system downloads the latest native Linux release archive, extracts it, runs the installer, and updates the installed version status to the new release without manual intervention.

#### Scenario: Direct extraction fallback deploys MAKO v5.x runtime assets
- **WHEN** the headless MAKO installer fails or does not register the layer during installation
- **THEN** the direct extraction fallback deploys `libmako-render.so`, `lib/mako-fg/*`, `bin/mako-cli`, and `bin/mako-shader-tool` under `~/.local/share/mako-render/` and registers the Vulkan implicit layer manifests.

#### Scenario: Fallback baseline version when remote discovery fails on fresh install
- **WHEN** MAKO is not yet installed and remote release discovery fails
- **THEN** the installer falls back to the `render-v5.5.0` release archive rather than a legacy v4.x release without built-in MAKO FG.

### Requirement: Startup Splash Screen Auto-Provisioning
The system SHALL verify the presence of the MAKO Vulkan layer during application startup boot in native environments and automatically download and install it in the background if missing, reporting progress on the splash screen alongside OptiScaler, DLSS-Enabler, and vkSumi. When running inside Flatpak, MAKO auto-provisioning SHALL be skipped to protect host layer stability.

#### Scenario: First application launch without MAKO installed
- **WHEN** Goverlay boots natively and `TStartupDownloadThread` executes its initial dependency checks
- **THEN** system checks for `VkLayer_MAKO_render.json` and, if absent, invokes `CheckAndInstallMako` to download and install the layer in user-space with progress reported on the splash screen before the main window opens.

#### Scenario: Startup inside Flatpak environment
- **WHEN** Goverlay boots inside a Flatpak container
- **THEN** `TStartupDownloadThread` skips MAKO layer installation, avoiding host implicit layer registration without corresponding host binaries.

### Requirement: Version Tracking and Update Notifications
The system SHALL detect whether MAKO is currently installed, read the local version from `~/.local/share/mako-render/active-renderer.json`, and perform asynchronous update checks using GitHub releases and unthrottled Atom feed fallbacks. The system SHALL strictly require the remote version to be semantically newer than the local version (`CompareVersions > 0`) before displaying the update indicator (`InstalledVer → RemoteVer`) or enabling "Install update", suppressing downgrades when remote <= local.

#### Scenario: Checking for MAKO updates
- **WHEN** GOverlay launches or user navigates to the Lossless Scaling tab
- **THEN** system asynchronously checks the installed MAKO version against the latest GitHub release or Atom feed, persists the detected remote version in session state, and only shows the update indicator and "Install update" action if the remote release is semantically newer than the installed version.

#### Scenario: Navigating to Lossless Scaling tab with pending update
- **WHEN** user navigates to the Lossless Scaling tab while an update is pending
- **THEN** system preserves the update state (`InstalledVer → RemoteVer`) on the engine status label, displays the update status in the Software Status card, and keeps the "Install update" button visible.

#### Scenario: Checking for MAKO updates when installed version is up-to-date or newer
- **WHEN** remote version check returns a version equal to or older than the installed version (e.g., local 4.0.0 and remote 3.0.0 or 4.0.0)
- **THEN** system SHALL NOT display any update indicator (`→`), SHALL NOT enable the "Install update" button, and SHALL report that MAKO is up to date.

#### Scenario: Remote check fails due to rate limits or offline network
- **WHEN** GitHub API rate limits are exceeded and Atom feed fallback fails to resolve a valid release
- **THEN** system returns an empty version string rather than a hardcoded legacy version, preserving current local status without triggering a false downgrade notification.

### Requirement: Lossless DLL Compatibility Inspection
The system SHALL inspect the selected `Lossless.dll` file using `mako-cli inspect-dll` to verify the presence and compatibility of required LSFG FP32/FP16 models and LS1 spatial scaling shader resources when a `Lossless.dll` path is configured, while treating `Lossless.dll` as optional when built-in `mako-fg` and `mako` or `native` scaling are used.

#### Scenario: User selects or auto-detects Lossless.dll
- **WHEN** a path to `Lossless.dll` is configured in the UI and MAKO is installed
- **THEN** system executes `mako-cli inspect-dll` and displays detailed status badges indicating compatibility for FP16, FP32, and LS1 upscaling.

#### Scenario: MAKO runs with built-in MAKO FG and no Lossless.dll
- **WHEN** MAKO is installed and no `Lossless.dll` path is configured
- **THEN** system reports `Lossless.dll` as optional for built-in MAKO FG and `mako`/`native` scaling without blocking frame generation or scaling inspection.

### Requirement: Dependency Detection and Home Tab Integration
The system dependency checker, implicit-layer sanitizer, library path resolver, and Home tab module indicators SHALL recognize MAKO as satisfied when either system or user-space `VkLayer_MAKO_render.json` implicit layer manifests and `libmako-render.so` (including `~/.local/share/mako-render/lib/libmako-render.so`) are detected, SHALL never delete valid MAKO v5.x implicit-layer manifests during sanitization, and SHALL dynamically reflect available MAKO update versions (`InstalledVer → RemoteVer`) in the Home tab Frame Generation module status label when an update is detected.

#### Scenario: Verifying MAKO dependency on Home tab
- **WHEN** MAKO layer manifest exists in `~/.local/share/vulkan/implicit_layer.d/VkLayer_MAKO_render.json` or system paths and `~/.local/share/mako-render/lib/libmako-render.so` (or legacy paths) is present
- **THEN** the Home tab module status for Frame Generation displays a green status indicator and shows the installed MAKO version.

#### Scenario: Implicit layer sanitization preserves MAKO v5.x installation
- **WHEN** Goverlay runs implicit-layer sanitization and `libmako-render.so` exists at `~/.local/share/mako-render/lib/libmako-render.so`
- **THEN** the sanitizer recognizes the v5.x library path and preserves `VkLayer_MAKO_render.json` and `VkLayer_MAKO_spatial_scaling.json`.

#### Scenario: Displaying available MAKO update on Home tab
- **WHEN** background update check discovers a newer MAKO version than currently installed
- **THEN** the Home tab Frame Generation module version label is updated to show `InstalledVer → RemoteVer` in update accent styling, consistent with OptiScaler.

### Requirement: GPU Headroom Configuration and Persistence
The system SHALL allow users to configure and persist the MAKO GPU Headroom percentage (`gpu_headroom_percent`) across discrete choices (0% [Off], 5%, 10%, 15%, 20%) within the Lossless Scaling tab, defaulting to `0%` (`Off (0%)`). The setting SHALL be serialized to `conf.toml` for the active game profile and exported as `MAKO_GPU_HEADROOM_PERCENT` in generated launch environment commands. When the system detects that Goverlay is running on a handheld device or integrated APU (such as Steam Deck / SteamOS / Gamescope or an active integrated APU GPU) and the user selects a non-zero GPU Headroom value (`> 0%`) under MAKO, the UI SHALL display a contextual warning (an inline warning indicator adjacent to GPU Headroom whenever `> 0%`, plus a warning toast upon interactive selection) explaining that reserving GPU headroom on saturated APUs can prevent MAKO from stabilizing frame generation, while preserving the user's selected value without silently overriding it to `0%`.

#### Scenario: Configuring GPU Headroom in Lossless Scaling tab
- **WHEN** user selects MAKO as the interpolation method on the Lossless Scaling tab
- **THEN** system displays the GPU Headroom selector with options: "Off (0%)", "5%", "10%", "15%", "20%", defaulting to "Off (0%)".

#### Scenario: Persisting GPU Headroom to conf.toml
- **WHEN** user changes the GPU Headroom setting and saves or launches the profile
- **THEN** system writes `gpu_headroom_percent = <val>` into `conf.toml` under the active game profile.

#### Scenario: Generating environment variables for headless or custom launch
- **WHEN** launch options are assembled for a game using MAKO
- **AND** GPU Headroom is set to a non-zero value (e.g., 10%)
- **THEN** system includes `MAKO_GPU_HEADROOM_PERCENT=10` in the environment launch string.

#### Scenario: Default 0% on handheld or APU shows no warning
- **WHEN** Goverlay runs on a detected handheld or APU and GPU Headroom is set to "Off (0%)"
- **THEN** no handheld/APU GPU Headroom warning indicator is shown.

#### Scenario: Selecting non-zero GPU Headroom on handheld or APU shows contextual warning
- **WHEN** Goverlay runs on a detected handheld or APU and the user interactively selects a non-zero GPU Headroom value (e.g., 5% or 10%)
- **THEN** the UI displays the inline GPU Headroom warning indicator and shows a warning toast, while keeping and persisting the user's chosen percentage without silently resetting it to 0%.

#### Scenario: Loading existing profile with non-zero GPU Headroom on handheld or APU
- **WHEN** Goverlay loads a saved profile with `gpu_headroom_percent > 0` on a detected handheld or APU
- **THEN** the UI displays the inline GPU Headroom warning indicator without emitting a startup/load toast.

#### Scenario: Selecting non-zero GPU Headroom on discrete desktop GPU
- **WHEN** Goverlay runs on a discrete desktop GPU (not a handheld or APU) and the user selects a non-zero GPU Headroom value
- **THEN** no handheld/APU GPU Headroom warning indicator or toast is shown.
