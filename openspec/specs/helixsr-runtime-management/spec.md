# helixsr-runtime-management Specification

## Purpose
Provides automated lifecycle management, verification, on-demand compilation, and deployment for the HelixSR DLSS Model E neural upscaler runtime on AMD Radeon hardware.

## Requirements

### Requirement: Startup Verification and Download of HelixSR
The system SHALL verify the presence of the HelixSR runtime package in the central data directory during application initialization. If missing or lacking `amd_fidelityfx_dx12.dll` (either directly at the cache root or in the `HelixSR-fsrfg/` subdirectory) and `helixsr-setup.sh`, the system SHALL discover the latest release using GitHub REST API and unthrottled Atom feed fallbacks, unpacking the archive without executing shader compilation at startup. When remote release discovery fails, the system SHALL fall back to the modern release asset (`v3.4.1` series) defined in constants. The system SHALL mirror `HelixSR-fsrfg/amd_fidelityfx_dx12.dll` and `HelixSR-fsrfg/helixsr.ini` to the cache root for backwards compatibility. Companion OptiScaler files SHALL be synchronized from `optiscaler-stable` or the bundled `helixsr-scaler/` payload. If compiled shaders are present, the system SHALL preserve the runtime and prevent re-download overwrites.

#### Scenario: Missing HelixSR assets at startup
- **WHEN** GOverlay launches and checks mandatory runtime libraries
- **AND** `~/.local/share/goverlay/optiscaler-helixsr/` is missing or lacks `amd_fidelityfx_dx12.dll` in both the cache root and `HelixSR-fsrfg/`
- **THEN** the system SHALL resolve the latest release via GitHub API or unthrottled Atom feed, download the archive, unpack it to `optiscaler-helixsr/`, mirror `HelixSR-fsrfg/amd_fidelityfx_dx12.dll` to root, synchronize companion OptiScaler binaries, and proceed to the main interface without initiating shader compilation.

#### Scenario: Startup fallback when discovery fails
- **WHEN** GitHub API and Atom feed discovery both fail during runtime resolution
- **THEN** the system SHALL use `FALLBACK_HELIXSR_VERSION` (`3.4.1`) and its corresponding release URL rather than legacy release URLs.

#### Scenario: HelixSR assets already present at startup
- **WHEN** GOverlay launches and verifies mandatory runtime libraries
- **AND** `optiscaler-helixsr/` already contains `amd_fidelityfx_dx12.dll` (either in the cache root or in `HelixSR-fsrfg/`) and `helixsr-setup.sh`
- **THEN** the startup check SHALL succeed immediately without downloading duplicate archives.

#### Scenario: Compiled HelixSR runtime preserved
- **WHEN** `amd_fidelityfx_dx12.dll` in `optiscaler-helixsr/` or `optiscaler-helixsr/HelixSR-fsrfg/` carries the compiled network marker (`HXSRNET1`)
- **THEN** the startup verification SHALL treat the runtime as fully satisfied and SHALL NOT trigger a re-download of the base release archive.

### Requirement: On-Demand Neural Shader Compilation
The system SHALL verify whether the HelixSR Direct3D 12 neural network compute shaders have been compiled whenever the user selects the HelixSR method. If the network is uncompiled, the system SHALL ensure pre-compilation cleanup of stale temporary prefixes, select and validate a working Wine or Proton compatibility tool with fallback support, and display a compilation modal with live step-by-step progress tracking weights extraction, HLSL generation, and DXC shader compilation before finalizing method activation. Upon successful compilation, the system SHALL mirror the compiled `amd_fidelityfx_dx12.dll` from `HelixSR-fsrfg/` to the cache root.

#### Scenario: First activation with uncompiled shaders
- **WHEN** the user selects the HelixSR method
- **AND** `amd_fidelityfx_dx12.dll` in both `optiscaler-helixsr/` and `optiscaler-helixsr/HelixSR-fsrfg/` lacks the compiled network marker (`HXSRNET1`)
- **THEN** the system SHALL remove any existing temporary prefix directory at `~/.local/share/HelixSR/wineprefix` prior to starting execution
- **AND** open a compilation dialog displaying stage progress
- **AND** execute the compilation script using a validated Wine or Proton runtime with fallback capability
- **AND** synchronize the compiled DLL to the cache root and mark the HelixSR method as active with a success notification once compilation finishes.

#### Scenario: Subsequent activation with already compiled shaders
- **WHEN** the user selects the HelixSR method
- **AND** the compiled network marker (`HXSRNET1`) is present in `optiscaler-helixsr/` or `optiscaler-helixsr/HelixSR-fsrfg/amd_fidelityfx_dx12.dll`
- **THEN** the system SHALL immediately activate the HelixSR method without presenting the compilation dialog.

#### Scenario: Compilation failure handling
- **WHEN** shader compilation fails due to Wine runtime or shader compiler errors
- **THEN** the system SHALL present an informative error notification explaining that Wine or Proton runtime execution failed and advising verification of system Wine or compatible Proton versions.

### Requirement: HelixSR Game Profile Synchronization and Deployment
The system SHALL synchronize HelixSR runtime files into active game profiles according to the selected mode. In standard mode, the system SHALL deploy the specialized HelixSR Scaler OptiScaler build (`helixsr-scaler/OptiScaler.dll`) along with its companion `OptiScaler/` directory, proxy DLL, and `HelixSR/` containing `helixsr.dll` and `helixsr_upscaler.dll` into the game directory. In experimental Native DLSS mode, the system SHALL deploy the DLSS loader, `nvngx.dll`, and `helixsr-fg` directly without OptiScaler while displaying a single-player safety notice.

#### Scenario: Standard HelixSR deployment
- **WHEN** the game profile has HelixSR active with Native DLSS disabled
- **THEN** the system SHALL write `UPSCALER_TYPE=3` to `bgmod.conf`
- **AND** deploy `helixsr-scaler/OptiScaler.dll` as the proxy DLL and `OptiScaler.dll`, copy `helixsr-scaler/OptiScaler/` directory into the game's `OptiScaler/` directory, and deploy `HelixSR/` containing `helixsr.dll`, `helixsr_upscaler.dll`, and `helixsr.ini` into the game directory.

#### Scenario: Experimental Native DLSS deployment
- **WHEN** the game profile has HelixSR active with Native DLSS enabled
- **THEN** the system SHALL write `UPSCALER_TYPE=3` and `HELIXSR_NATIVE_DLSS=1` to `bgmod.conf`
- **AND** deploy `dlss-loader/dxgi.dll`, `nvngx.dll` (from `HelixSR/helixsr.dll` or `HelixSR-fsrfg/amd_fidelityfx_dx12.dll`), and `helixsr-fg/` into the game directory
- **AND** display an advisory notice warning against online multiplayer use with anti-cheat.

### Requirement: HelixSR DLSS Spoofing Configuration
The system SHALL maintain the DLSS Spoofing toggle control visible and interactive when HelixSR is selected as the upscaler method in standard mode. When experimental Native DLSS mode is enabled, DLSS spoofing SHALL be hidden or disabled as Native DLSS bypasses the OptiScaler translation layer.

#### Scenario: DLSS Spoofing visible during standard HelixSR mode
- **WHEN** the user selects the HelixSR upscaler method
- **AND** experimental Native DLSS mode is disabled
- **THEN** the system SHALL display the "Spoof DLSS" toggle switch within the upscaler options card
- **AND** allow the user to toggle DLSS spoofing on or off, persisting the setting to the game profile configuration.

#### Scenario: Native DLSS mode interaction with DLSS Spoofing
- **WHEN** the user selects the HelixSR upscaler method
- **AND** enables the experimental Native DLSS toggle
- **THEN** the system SHALL hide or disable the "Spoof DLSS" toggle switch, reflecting that direct DLSS loader bypasses OptiScaler spoofing.

### Requirement: HelixSR v2 Advanced Configuration Options
The system SHALL support configuring and persisting HelixSR v2 options in `helixsr.ini`, including `Int8` acceleration and `NetworkResolution` under `[Upscaling]`, and `Preset` under `[DlssFrameGeneration]`.

#### Scenario: Saving and loading Int8 and NetworkResolution
- **WHEN** the user configures HelixSR neural upscaling parameters in the OptiScaler tab
- **THEN** the system SHALL persist `Int8` and `NetworkResolution` into the game profile's `helixsr.ini` under `[Upscaling]`
- **AND** restore these values when switching between game profiles.

#### Scenario: Saving and loading Frame Generation preset
- **WHEN** the user selects the Frame Generation preset (Light or Full) for HelixSR
- **THEN** the system SHALL persist `Preset` under `[DlssFrameGeneration]` in `helixsr.ini`
- **AND** restore the setting when loading the profile.

#### Scenario: HelixSR card UI reorganization
- **WHEN** the HelixSR upscaler method is active
- **THEN** the system SHALL hide the legacy Sharpener and Sharpness controls
- **AND** arrange the active controls vertically as Wave size, Network resolution, INT8 acceleration, Frame generation, and Native DLSS toggle
- **AND** maintain compact card dimensions fitting cleanly within the options container.

### Requirement: HelixSR v3.4.1 DeepReuse and Menu Frame Generation Controls
The system SHALL provide UI controls for `DeepReuse` (`auto`, `exact`, `1:2`, `1:4`) and `Pause FG in Menu` (`true`, `false`) when HelixSR is active, persisting `[HelixSR] DeepReuse` and `[HelixSR] PauseFGInMenu` into `OptiScaler.ini` and `[Upscaling] DeepReuse` into `helixsr.ini`.

#### Scenario: Saving and loading DeepReuse and PauseFGInMenu
- **WHEN** the user selects `1:2` for DeepReuse and enables Pause FG in Menu under HelixSR
- **THEN** `OptiScaler.ini` contains `DeepReuse=1:2` and `PauseFGInMenu=true` under `[HelixSR]`
- **AND** `helixsr.ini` contains `DeepReuse=1:2` under `[Upscaling]`
- **AND** both values are restored when reloading the profile.

### Requirement: Persistent upscalertype marker for HelixSR runtime
The system SHALL record `upscalertype=3` in the central HelixSR `goverlay.vars` and ensure the active game profile's `ConfigDir/goverlay.vars` carries `upscalertype=3` before checking whether the game directory needs an update.

#### Scenario: Central HelixSR cache created or updated
- **WHEN** the HelixSR runtime is downloaded or updated in central storage
- **THEN** the central `goverlay.vars` contains `upscalertype=3` alongside its version key.

#### Scenario: Existing HelixSR profile without upscalertype marker
- **WHEN** a game with HelixSR launches and its `ConfigDir/goverlay.vars` is missing `upscalertype`
- **THEN** the launcher writes `upscalertype=3` to `ConfigDir/goverlay.vars` before running freshness checks
- **AND** skips reinstalling HelixSR files when the game directory is otherwise up to date.

### Requirement: Timestamp-aware helixsr.ini synchronization
The launcher SHALL synchronize `helixsr.ini` between GOverlay config storage and the active mode's game directory path (`GameDir/helixsr.ini` for Native DLSS or `GameDir/HelixSR/helixsr.ini` for Standard mode) in both up-to-date and install/update launch branches, respecting `PRESERVE_INI` and `OPT_UNMANAGED_INI`.

#### Scenario: GOverlay updates helixsr.ini when game is already up to date
- **WHEN** HelixSR files in the game directory are already up to date, `OPT_UNMANAGED_INI=0`, and `ConfigDir`'s `helixsr.ini` is newer than the game directory's `helixsr.ini` (or `PRESERVE_INI=false`)
- **THEN** the launcher copies `ConfigDir`'s `helixsr.ini` to the active mode's game path preserving its timestamp.

#### Scenario: Game helixsr.ini is newer or unmanaged
- **WHEN** the game directory's `helixsr.ini` exists and either `OPT_UNMANAGED_INI=1` or (`PRESERVE_INI=true` and the game file is newer than or equal to `ConfigDir`'s file)
- **THEN** the launcher leaves the game directory's `helixsr.ini` untouched.

### Requirement: HelixSR License Button in Options Header
The system SHALL relocate the HelixSR `View License` button (`FOsHelixLicenseBtn`) into the header of the HelixSR options card so it is visible exclusively when the `HelixSR` method is selected, without requiring `FOsStatusCard` to be visible.

#### Scenario: Viewing HelixSR method with License button in header
- **WHEN** the user selects `HelixSR` on the OptiScaler tab
- **THEN** `FOsStatusCard` is hidden
- **AND** `FOsHelixLicenseBtn` is visible in the HelixSR options card header and opens the HelixSR license dialog when clicked.

#### Scenario: Switching away from HelixSR method
- **WHEN** the user selects any other method or toggles OptiScaler OFF
- **THEN** `FOsHelixLicenseBtn` is hidden.
