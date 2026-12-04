## Purpose

Automates the acquisition, version verification, and Flatpak extension integration for the `lsfg-vk` 2.0 Vulkan layer during application startup and on-demand within GOverlay.

## Requirements

### Requirement: Automated startup download and installation for native environments
The system SHALL verify the presence of the `lsfg-vk` Vulkan layer during startup download thread execution, and in native environments, automatically download the official pre-built tarball from `builds.lsfg-vk.dev` using a compatible standard HTTP User-Agent and extract it into `~/.local` if not already installed. If the download archive fails to fetch, the system SHALL log a download error and abort extraction instead of falsely reporting layer detection failure.

#### Scenario: Startup check when lsfg-vk is missing in native environment
- **WHEN** GOverlay launches outside a container and `VkLayer_LSFGVK_frame_generation.json` is not detected in user or system layer directories
- **THEN** system downloads `lsfg-vk-2.0.0.tar.xz` with progress updates on the boot splash using a compatible standard User-Agent, extracts its contents to `~/.local/`, and sets executable permissions on `bin/lsfg-vk-cli`.

#### Scenario: Startup check when lsfg-vk is already installed
- **WHEN** GOverlay launches and `VkLayer_LSFGVK_frame_generation.json` is detected
- **THEN** system logs that `lsfg-vk` is available and proceeds immediately to the next startup check.

#### Scenario: Startup archive download failure
- **WHEN** network request to download the tarball fails (e.g. HTTP error or connection timeout)
- **THEN** system logs the specific download failure and skips archive extraction without falsely reporting a missing layer error.

### Requirement: Native Flatpak extension integration for Flatpak environments
The system SHALL integrate with the official Flathub Vulkan layer extension `org.freedesktop.Platform.VulkanLayer.lsfgvk` within Flatpak packages, skipping manual archive downloading inside the sandbox and persisting user configuration through `xdg-config/lsfg-vk:create`.

#### Scenario: Startup check in Flatpak environment
- **WHEN** GOverlay launches inside Flatpak (`IsRunningInFlatpak` is true)
- **THEN** system verifies the layer via Flatpak extension or existing layer registration without initiating `curl` or `tar` operations to the sandboxed user home.

### Requirement: On-demand manual installation and update check from UI
The system SHALL provide an interactive installation/update trigger and status indicator in the Software Status card and Home tab, evaluating remote updates strictly against official stable releases from `builds.lsfg-vk.dev` using a compatible standard HTTP User-Agent while ignoring development git autobuilds and pre-releases. Remote update discovery SHALL return an empty string rather than hardcoded legacy version fallbacks on failure, and update banners SHALL only display when the remote release is semantically newer than installed.

#### Scenario: User clicks install or update for lsfg-vk
- **WHEN** user clicks the install or update button adjacent to `lsfg-vk` in the Software Status card
- **THEN** system initiates a background thread to fetch the latest official stable archive using a compatible standard User-Agent, extracts the runtime into `~/.local`, and updates the status dot and version label upon completion.

#### Scenario: Background update check when newer git commit exists upstream
- **WHEN** an upstream git commit build exists on `builds.lsfg-vk.dev` (e.g. `Latest git version`) but the official `Latest release` matches the installed version
- **THEN** system SHALL NOT report an update available, SHALL NOT show an update indicator (`installed → remote`), and SHALL NOT display the install update button.

#### Scenario: Remote discovery fails on network or service error
- **WHEN** query to `builds.lsfg-vk.dev` fails or times out
- **THEN** system returns an empty remote version rather than a hardcoded legacy version, suppressing false downgrade notices.

### Requirement: User-space lsfg-vk library mirroring and executable permissions
When extracting the `lsfg-vk` archive in user space, the system SHALL set `0755` permissions on `liblsfg-vk-layer*.so`, mirror the shared libraries to `<GetGOverlayDataPath>/layers/lsfgvk/`, and mirror the Vulkan implicit layer manifests to `$XDG_DATA_HOME/vulkan/implicit_layer.d/` when `XDG_DATA_HOME` differs from `~/.local/share`.

#### Scenario: Extracting lsfg-vk archive with custom XDG_DATA_HOME
- **WHEN** `CheckAndInstallLsfgVk` extracts `lsfg-vk-2.0.0.tar.xz` with `XDG_DATA_HOME` pointing to a custom data directory
- **THEN** `liblsfg-vk-layer.so` and `liblsfg-vk-layer.x86.so` have `0755` permissions, exist in `<GetGOverlayDataPath>/layers/lsfgvk/`, and the `VkLayer_LSFGVK*.json` manifests are mirrored into `$XDG_DATA_HOME/vulkan/implicit_layer.d/`.

### Requirement: Absolute library_path resolution during manifest patching
When patching user-space `lsfg-vk` Vulkan layer manifests, the system SHALL inject `"enable_environment": { "ENABLE_LSFGVK": "1" }` and resolve relative `"library_path"` entries to an existing absolute library path while remaining idempotent on subsequent calls.

#### Scenario: Patching a manifest with a relative library_path
- **WHEN** a user manifest contains `"library_path": "../../../lib/liblsfg-vk-layer.so"` and an installed `liblsfg-vk-layer.so` exists
- **THEN** `PatchLsfgVkManifest` rewrites `"library_path"` to the resolved absolute path, adds `"enable_environment": { "ENABLE_LSFGVK": "1" }`, and returns `False` without modifying the file if called a second time.

#### Scenario: Patching a manifest without a library_path field
- **WHEN** `PatchLsfgVkManifest` is called on a manifest that omits `"library_path"` (such as minimal test fixtures)
- **THEN** it still injects `"enable_environment": { "ENABLE_LSFGVK": "1" }` and remains idempotent.

### Requirement: Layer-aware healthcheck invocation for version detection
When querying `lsfg-vk-cli healthcheck` to determine the installed `lsfg-vk` version, the system SHALL pass `ENABLE_LSFGVK=1` in the subprocess environment and prefer the reported layer version over `(unknown)` before falling back to the CLI version.

#### Scenario: Running healthcheck on an opt-in patched installation
- **WHEN** user manifests require `ENABLE_LSFGVK=1` and `GetLsfgVkInstalledVersion` invokes `lsfg-vk-cli healthcheck`
- **THEN** the subprocess receives `ENABLE_LSFGVK=1` alongside the inherited environment so the layer loads and its version is detected accurately.
