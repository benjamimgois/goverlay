# dlss-nr-runtime-management Specification

## Purpose
Provides automated lifecycle management, release downloads, one-time neural weights extraction from user-provided NVIDIA DLLs, configuration generation, and direct-file game deployment for DLSS 5 Neural Rendering (DLSS-NR) on AMD Radeon GPUs.

## Requirements

### Requirement: GPU Architecture Detection and Override
The system SHALL detect whether the active AMD graphics hardware is RDNA3 or RDNA4 and default the DLSS-NR architecture selector accordingly. The user SHALL be able to manually override the selected architecture between Auto-detect, RDNA4, and RDNA3. Detection SHALL inspect driver model strings and sysfs PCI device IDs, including RDNA 4 Navi 44 and Navi 48 device IDs.

#### Scenario: Auto-detecting RDNA3 GPU
- **WHEN** the system initializes on a host with an RDNA3 AMD graphics card (such as RX 7900 series or gfx11)
- **THEN** the architecture selector defaults to Auto-detect, resolving to the RDNA3 runtime profile
- **AND** the Model Resolution control defaults to 50% for optimal frame times.

#### Scenario: Auto-detecting RDNA4 GPU
- **WHEN** the system initializes on a host with an RDNA4 AMD graphics card (such as RX 9000 series, gfx12, or PCI device IDs 7590-7593, 7500-7506)
- **THEN** the architecture selector defaults to Auto-detect, resolving to the RDNA4 runtime profile
- **AND** the Model Resolution control defaults to 100%.

#### Scenario: User manually overrides architecture
- **WHEN** the user manually changes the architecture selector to a specific generation (e.g. RDNA3 or RDNA4)
- **THEN** the system switches the active download target, runtime directory, and configuration defaults to match the selected architecture.

### Requirement: Central Runtime Download and Storage
The system SHALL download and cache the appropriate DLSS-NR release package into a central data directory for the selected architecture, recognizing `0.1.0-hotfix`, `0.0.9`, and legacy runtime layouts, with RDNA4 fallback defaulting to `0.1.0-hotfix` and RDNA3 fallback defaulting to `0.0.9-linux-rdna3`. The system SHALL prevent redundant re-downloads when the current release is already cached and SHALL download the runtime matching the target architecture.

#### Scenario: Downloading DLSS-NR release package
- **WHEN** DLSS-NR is selected and the required architecture runtime package is not present in central storage
- **THEN** the system downloads the latest release archive from the corresponding repository (RDNA4 from `mochizuki0323/DLSSNR-AMD` on GitLab into `dlss-nr-rdna4` or RDNA3 from `saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3` on GitHub into `dlss-nr-rdna3`)
- **AND** unpacks the binaries and support tools into the central DLSS-NR directory while updating the cached version string.

#### Scenario: Recognizing cached 0.0.9 runtime layout
- **WHEN** the central DLSS-NR directory already contains `optiscaler/release/OptiScaler.dll` or `optiscaler/asi/dlssnr-amd.asi`
- **THEN** the system treats the runtime cache as present and skips redundant re-downloads unless forced.

### Requirement: One-Time Neural Weights Extraction
The system SHALL allow the user to select their own copy of `nvngx_dlssnr.dll` or a containing archive to extract the neural network weights into central storage. Extraction SHALL occur once and be verified against known SHA-256 checksums, enabling persistent offline installations.

#### Scenario: Successful model weights extraction
- **WHEN** the user selects a valid `nvngx_dlssnr.dll` file (v310.9.16 or v310.8.0) via the file picker
- **THEN** the system runs the model extraction tool against the provided DLL
- **AND** verifies the SHA-256 checksums of the generated binary models (`dlssnr.bin` and optionally `dlssnr-small.bin`)
- **AND** marks the model status indicator as ready in the UI.

#### Scenario: User provides invalid or corrupted DLL
- **WHEN** the user provides an incompatible DLL version or corrupted file
- **THEN** the system notifies the user of the invalid checksum or unsupported version without corrupting central cache.

### Requirement: Direct File Deployment to Game Profiles
The system SHALL synchronize DLSS-NR runtime files into the target game directory using direct file copies without invoking external installer shell scripts. When architecture is set to Auto-detect, the deployment launcher SHALL resolve the effective architecture from the active GPU. Under Flatpak, it SHALL resolve model weights from the sandboxed data directory. Deployment SHALL support `0.1.0-hotfix` (including `CC_SMALL_FP8_OPTIMIZED*` and named INT4 level folders), `0.0.9`, and legacy `0.0.6` layouts, activating `VK_LAYER_DLSSNR_int4` on ReShade routes for both `CC_SILVER_AARDWOLD_OPTIMIZED` and `CC_SMALL_FP8_OPTIMIZED` when their INT4 weights are present, while preserving unrelated plugins in `OptiScaler/plugins/`.

#### Scenario: Deploying DLSS-NR with OptiScaler route
- **WHEN** DLSS-NR is deployed to a game directory using the OptiScaler route
- **THEN** the system copies the OptiScaler-NR proxy DLL, the DLSS-NR backend library (or `dlssnr-amd.asi` in `0.0.9` and `0.1.0-hotfix`), the extracted neural model binaries, and generated `dlssnr-amd.ini` directly into the game folder from the resolved architecture runtime channel (`dlss-nr-rdna4` for RDNA4 or `dlss-nr-rdna3` for RDNA3)
- **AND** writes an install manifest (`dlssnr-amd-install.txt`) listing all copied files.

#### Scenario: Deploying DLSS-NR with OptiScaler route using 0.0.9 layout
- **WHEN** DLSS-NR is deployed from a `0.0.9` central cache
- **THEN** the system resolves `OptiScaler.dll`, `OptiScaler.ini`, and `OptiScaler/` from `optiscaler/release/` and deploys `optiscaler/asi/dlssnr-amd.asi` alongside `dlssnr-amd/`
- **AND** records all deployed files in `dlssnr-amd-install.txt`.

#### Scenario: Deploying DLSS-NR with OptiScaler route using 0.1.0-hotfix layout
- **WHEN** DLSS-NR is deployed from a `0.1.0-hotfix` central cache
- **THEN** the system deploys `OptiScaler.dll`, `OptiScaler.ini`, `OptiScaler/plugins/dlssnr-amd.asi`, `dlssnr-amd/` model binaries (including `CC_SMALL_FP8_OPTIMIZED.bin`, `CC_SMALL_FP8_OPTIMIZED_INT4.bin`, `CC_SMALL_FP8_OPTIMIZED_INT4_SINK.bin`), and `0.1.0-hotfix` INT4 level folders (`int4`, `CC_SILVER_AARDWOLD_OPTIMIZED-balanced`, `CC_SILVER_AARDWOLD_OPTIMIZED-performance`, `CC_SILVER_AARDWOLD_OPTIMIZED-ultra`, `CC_SMALL_FP8_OPTIMIZED-ultra`)
- **AND** records all deployed files in `dlssnr-amd-install.txt`.

#### Scenario: Deploying DLSS-NR neural weights under Flatpak
- **WHEN** DLSS-NR launches via `bgmod` originating from a Flatpak profile
- **THEN** `bgmod` copies model weights directly from the sandboxed Flatpak models path (`~/.var/app/io.github.benjamimgois.goverlay/data/goverlay/dlss-nr-models/`) into `<Game>/dlssnr-amd/`.

#### Scenario: Preserving third-party plugins on DLSS-NR deployment
- **WHEN** `OptiScaler/plugins/` in the target game contains a third-party ASI plugin (such as `openrr-amd.asi`)
- **THEN** DLSS-NR deployment preserves the unrelated plugin and only updates DLSS-NR managed files.

#### Scenario: Uninstalling DLSS-NR from game directory
- **WHEN** the user requests to uninstall or remove DLSS-NR from a game profile
- **THEN** the system removes only the files tracked in the install manifest and deletes the manifest file.

### Requirement: Software Status Version Reporting
The system SHALL display the installed DLSS-NR version, target architecture, and model readiness status in the Home tab's Software Status section.

#### Scenario: Displaying DLSS-NR status when installed and ready
- **WHEN** DLSS-NR runtime is installed and valid model weights are cached
- **THEN** the Software Status displays "DLSS-NR" with the installed version tag, target architecture (RDNA3/RDNA4), and a green status indicator.

#### Scenario: Displaying DLSS-NR status when weights are missing
- **WHEN** DLSS-NR runtime is present but model weights have not yet been extracted
- **THEN** the Software Status displays "DLSS-NR" with an amber status indicator indicating that the model DLL needs to be provided.

### Requirement: Configuration Options and INI Generation
The system SHALL provide UI controls for Route, Model Version (offering `CC_SMALL_FP8_OPTIMIZED` with `CC_SMALL_FP8_EXPERIMENTAL` fallback), Model Resolution Scale, Int4 Mixed, RenoDX Style, Preprocess Auto-exposure, and `Frame Reuse`, writing the selections into `dlssnr-amd.ini` (`NRFrameReuse` under `[RenoDX]` and `FrameReuse` under `[wilsjo2]`) in the game directory.

#### Scenario: Generating dlssnr-amd.ini with custom options
- **WHEN** DLSS-NR configuration is saved for a game
- **THEN** the system generates `dlssnr-amd.ini` containing the configured network model, resolution scale, RenoDX style state, and preprocess settings.

#### Scenario: Generating dlssnr-amd.ini with CC_SMALL_FP8_OPTIMIZED and Frame Reuse
- **WHEN** DLSS-NR configuration is saved with Model Version `CC_SMALL_FP8_OPTIMIZED` and `Frame Reuse` enabled
- **THEN** `dlssnr-amd.ini` contains `Model = CC_SMALL_FP8_OPTIMIZED` under `[Network]`, `NRFrameReuse = 1` under `[RenoDX]`, and `FrameReuse = 1` under `[wilsjo2]`.

#### Scenario: Loading legacy CC_SMALL_FP8_EXPERIMENTAL configuration
- **WHEN** an existing game configuration specifies `Model = CC_SMALL_FP8_EXPERIMENTAL`
- **THEN** the Model Version selector resolves cleanly to index 1 without losing the selection.

### Requirement: DLSS-NR 0.1.0-hotfix Derived Network and INT4 Generation
The system SHALL generate DLSS-NR derived networks using the `0.1.0-hotfix` layout (`<NETWORK>/delta_weights.py` and `int4/dlssnr-int4-weights --network <NETWORK>`, including `CC_SMALL_FP8_OPTIMIZED_INT4.bin` and `--sink` `CC_SMALL_FP8_OPTIMIZED_INT4_SINK.bin`) when present, and SHALL fall back to the `0.0.9` layout (`experimental/experimental_weights.py`, `optimized/experimental_weights.py`, and positional `dlssnr-int4-weights`) for RDNA3 `0.0.9` packages.

#### Scenario: Building derived networks from 0.1.0-hotfix runtime
- **WHEN** `MakeDlssNrDerivedNetworks` runs with a `0.1.0-hotfix` runtime containing `CC_SMALL_FP8_OPTIMIZED/delta_weights.py`, `CC_SILVER_AARDWOLD_OPTIMIZED/delta_weights.py`, and `int4/dlssnr-int4-weights`
- **THEN** it generates and SHA-256 verifies `CC_SMALL_FP8_OPTIMIZED.bin`, `CC_SILVER_AARDWOLD_OPTIMIZED.bin`, `CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin`, `CC_SMALL_FP8_OPTIMIZED_INT4.bin`, and `CC_SMALL_FP8_OPTIMIZED_INT4_SINK.bin`.

#### Scenario: Falling back to 0.0.9 runtime layout for RDNA3
- **WHEN** `MakeDlssNrDerivedNetworks` runs with a `0.0.9` runtime containing `experimental/experimental_weights.py` and `optimized/experimental_weights.py`
- **THEN** it generates `CC_SMALL_FP8_EXPERIMENTAL.bin`, `CC_SILVER_AARDWOLD_OPTIMIZED.bin`, and `CC_SILVER_AARDWOLD_OPTIMIZED_INT4.bin` using the `0.0.9` invocation.
