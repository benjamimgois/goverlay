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
The system SHALL download and cache the appropriate DLSS-NR release package into a central data directory for the selected architecture, recognizing both legacy and `0.0.9` runtime layouts. The system SHALL prevent redundant re-downloads when the current release is already cached and SHALL download the runtime matching the target architecture. The 64-bit runtime download SHALL NOT select an `i686` package.

#### Scenario: Downloading DLSS-NR release package
- **WHEN** DLSS-NR is selected and the required architecture runtime package is not present in central storage
- **THEN** the system downloads the latest release archive from the corresponding repository (RDNA4 from `mochizuki0323/DLSSNR-AMD` on GitLab into `dlss-nr-rdna4` or RDNA3 from `saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3` on GitHub into `dlss-nr-rdna3`)
- **AND** unpacks the binaries and support tools into the central DLSS-NR directory while updating the cached version string.

#### Scenario: RDNA3 release with an i686 package
- **WHEN** the RDNA3 release lists both its 64-bit package and its `i686-rdna3` package
- **THEN** the system downloads the 64-bit package into `dlss-nr-rdna3`.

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
The system SHALL display the installed DLSS-NR version, target architecture, and model readiness status in the **Home** tab's Software Status section (with `FOsStatusCard` hidden on the OptiScaler tab), and SHALL display a contextual `Model DLL` row (status dot, path/state, and `Select nvngx_dlssnr.dll...` button) at the top of the **DLSS-NR** options card only when the `DLSS-NR` method is active.

#### Scenario: Displaying DLSS-NR status when installed and ready
- **WHEN** DLSS-NR runtime is installed and valid model weights are cached
- **THEN** the Home tab displays "DLSS-NR" with the installed version tag, target architecture (RDNA3/RDNA4), and a green status indicator
- **AND** when `DLSS-NR` is selected on the OptiScaler tab, its `Model DLL` row displays a green readiness indicator alongside the `Select nvngx_dlssnr.dll...` button.

#### Scenario: Displaying DLSS-NR status when weights are missing
- **WHEN** DLSS-NR runtime is present but model weights have not yet been extracted
- **THEN** the Home tab displays "DLSS-NR" with an amber status indicator indicating that the model DLL needs to be provided
- **AND** when `DLSS-NR` is selected on the OptiScaler tab, its `Model DLL` row displays an amber indicator and the `Select nvngx_dlssnr.dll...` button while `FOsStatusCard` remains hidden.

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

### Requirement: 32-bit Runtime Download
The system SHALL download the i686 package of the selected DLSS-NR architecture into `dlss-nr-<arch>-i686` next to the 64-bit runtime. It SHALL take the newest release that has one, and SHALL skip checksum files and 64-bit packages. The download SHALL be best effort: a failure SHALL NOT fail model extraction or block startup.

#### Scenario: Downloading the 32-bit runtime with the model
- **WHEN** the user extracts the DLSS-NR model and the i686 runtime of that architecture is not installed
- **THEN** the system downloads the i686 package (`*-i686-rdna3.tar.gz` for RDNA3, `*-i686.tar.gz` for RDNA4) into `dlss-nr-<arch>-i686`
- **AND** records its release tag in that folder's `goverlay.vars`.

#### Scenario: Existing DLSS-NR install without the 32-bit runtime
- **WHEN** GOverlay starts with the DLSS-NR model extracted and an architecture runtime installed, but without its i686 runtime
- **THEN** the system downloads the i686 runtime for that architecture without showing a failure notice when it cannot.

### Requirement: ReShade Route for 32-bit DirectX 8/9 Games
When DLSS-NR is selected for a 32-bit (i386) Windows game that draws with Direct3D 8 or 9, the launcher SHALL deploy DLSSNR-AMD's ReShade route from the i686 runtime instead of the OptiScaler route. Direct3D SHALL be detected from the executable's imports or, when it imports none, from a DLL next to the executable or one folder below that imports `d3d8.dll`/`d3d9.dll` or loads it at run time. A DLL that names several graphics runtimes, or that is named like a graphics runtime, SHALL NOT count. The deployment SHALL copy files directly, as the package installer's dx9 route does, and SHALL list them in `dlssnr-amd-install.txt`.

#### Scenario: Deploying to a Direct3D 8 game
- **WHEN** a 32-bit game whose renderer module imports `d3d8.dll` or loads it at run time is launched with DLSS-NR selected through a Proton build that ships DXVK's 32-bit `d3d8.dll`
- **THEN** the launcher copies the runtime folder, the extracted models, ReShade32 with its Vulkan loader and layer manifest, the D3D9 ReShade preset as `ReShadePreset.ini`, the int4 add-on, and DXVK's `d3d8.dll` into the game folder
- **AND** does not copy OptiScaler or the reshade-feeder `dxgi.dll`
- **AND** writes `dlssnr-amd.ini` from the package's add-on ini with GOverlay's DLSS-NR settings applied
- **AND** exports `winevulkan=n,b`, `vulkan-1=n,b` and `d3d8=n,b` in `WINEDLLOVERRIDES` and `renderer=gdi` in `WINE_D3D_CONFIG`.

#### Scenario: Renderer module loading Direct3D at run time
- **WHEN** a 32-bit game's executable imports no Direct3D and a DLL one folder below imports no graphics API but names `d3d8.dll` and `Direct3DCreate8` and no other graphics runtime
- **THEN** the launcher treats the game as a Direct3D 8 game and deploys the ReShade route.

#### Scenario: Hooking tools and Direct3D copies in the game folder
- **WHEN** the only DLLs next to a 32-bit executable that name Direct3D are a tool that names several graphics runtimes, or a DLL named like a graphics runtime (such as DXVK's `d3d8.dll`, which imports `d3d9.dll`)
- **THEN** the launcher does not treat the game as a Direct3D 8 or 9 game.

#### Scenario: Deploying to a Direct3D 9 game
- **WHEN** a 32-bit game whose executable imports `d3d9.dll` is launched with DLSS-NR selected
- **THEN** the launcher deploys the same route without `d3d8.dll` and exports only `winevulkan=n,b` and `vulkan-1=n,b`
- **AND** appends `renderer=gdi` to a `WINE_D3D_CONFIG` the user set without a renderer.

#### Scenario: Route already installed
- **WHEN** the route is installed from the current runtime and models
- **THEN** the launcher copies nothing again, keeps settings changed in game, and applies only GOverlay settings saved after the game's `dlssnr-amd.ini` was written.

#### Scenario: DXVK d3d8.dll outside the launch
- **WHEN** a 32-bit Direct3D 8 game is launched with DLSS-NR selected without a Proton build in the launch arguments
- **THEN** the launcher copies DXVK's 32-bit `d3d8.dll` from the Proton build in `PROTONPATH` or `STEAM_COMPAT_TOOL_PATHS`, or else from the newest installed Proton or DXVK build of Steam, Lutris or Heroic
- **AND** ignores 64-bit `d3d8.dll` files and folders in Steam libraries that are not Proton builds.

#### Scenario: Proton updated
- **WHEN** the route is installed and the DXVK `d3d8.dll` found at launch differs from the copy GOverlay made
- **THEN** the launcher replaces the copy with the one found.

#### Scenario: Route cannot work
- **WHEN** DLSS-NR is selected for a 32-bit Direct3D 8/9 game launched with `PROTON_USE_WINED3D=1`, or for a Direct3D 8 game with no DXVK `d3d8.dll` in the game folder or on the system
- **THEN** the launcher installs nothing, removes an installed route, exports no DLSS-NR environment, and logs why.

#### Scenario: 32-bit runtime missing
- **WHEN** DLSS-NR is selected for a 32-bit Direct3D 8/9 game and no i686 runtime is installed
- **THEN** the launcher installs neither route, exports no DLSS-NR environment, and logs that the 32-bit runtime is missing.

#### Scenario: Earlier installs in the game folder
- **WHEN** the game folder holds an install made by the package's installer, a GOverlay OptiScaler install, or a GOverlay ReShade proxy
- **THEN** the launcher removes the installer's files by their manifest, purges the OptiScaler install, and removes the ReShade proxy before deploying the route
- **AND** skips GOverlay's own ReShade deployment while the route is installed.

### Requirement: Derived DLSS-NR Networks
The system SHALL make `CC_SMALL_FP8_EXPERIMENTAL`, `CC_SILVER_AARDWOLD_OPTIMIZED` and `CC_SILVER_AARDWOLD_OPTIMIZED_INT4` (the weights of `CC_SILVER_AARDWOLD_OPTIMIZED`'s int4 layers) from the extracted models, with the difference files and tools of an installed DLSS-NR runtime, into `dlss-nr-models`. It SHALL keep each only when its SHA-256 matches the checksum the package names, and SHALL make each once per package checksum. The launcher SHALL copy the networks in `dlss-nr-models` into the game's `dlssnr-amd/` in both DLSS-NR routes.

#### Scenario: Making the derived networks
- **WHEN** the DLSS-NR model is extracted, or GOverlay starts with an extracted model, and an installed runtime has the package's difference files
- **THEN** the system makes each derived network whose model is extracted, keeps the ones whose SHA-256 matches the package's checksum, and records that checksum
- **AND** a later start does not make them again.

#### Scenario: A derived network that cannot be made
- **WHEN** a derived network cannot be made or its checksum does not match (no python3, a model of another DLL version, a newer package)
- **THEN** the system does not keep it, removes one made for an earlier package together with its record, removes the int4 weights when `CC_SILVER_AARDWOLD_OPTIMIZED` is removed, and still makes the others.

#### Scenario: Derived networks in a game
- **WHEN** a game is launched with DLSS-NR selected and `dlss-nr-models` holds derived networks
- **THEN** the launcher copies them into the game's `dlssnr-amd/`, also into a route installed before they were made, without reinstalling it
- **AND** with the int4 weights copies the runtime's `int4`, `int4-performance` and `int4-ultra` folders without their restore tables (`*.fix.bin`, `*.mu.bin`).

#### Scenario: int4 Vulkan layer on the ReShade route
- **WHEN** a game with the ReShade route and the int4 weights installed is launched
- **THEN** the launcher appends `dlssnr-amd/int4/layer` to `VK_ADD_LAYER_PATH` and `VK_LAYER_DLSSNR_int4` to `VK_INSTANCE_LAYERS`, keeping the user's values
- **AND** exports neither without the int4 weights.

### Requirement: ReShade Route Removal
The launcher and `bgmod-uninstaller` SHALL remove a ReShade route that GOverlay installed (`dlssnrroute=reshade-dx9` in `goverlay.vars`) by its manifest. They SHALL ignore manifest entries outside the game folder.

#### Scenario: DLSS-NR turned off
- **WHEN** a game with the route installed is launched with OptiScaler/DLSS-NR disabled
- **THEN** every file and folder in its manifest is removed, the game's own files are kept, and no DLSS-NR environment is exported.

#### Scenario: Uninstalling
- **WHEN** `bgmod-uninstaller` runs for a game with the route installed
- **THEN** it removes every file and folder in the manifest, including ReShade32, the Vulkan loader and `vk-override/`.

### Requirement: Persistent upscalertype marker for DLSS-NR runtime
The system SHALL record `upscalertype=4` in the central DLSS-NR `goverlay.vars` and ensure the active game profile's `ConfigDir/goverlay.vars` carries `upscalertype=4` before checking whether the game directory needs an update.

#### Scenario: Central cache created or updated
- **WHEN** the DLSS-NR runtime is downloaded or updated in central storage
- **THEN** the central `goverlay.vars` contains `upscalertype=4` alongside its version key.

#### Scenario: Existing profile without upscalertype marker
- **WHEN** a game with DLSS-NR (64-bit OptiScaler route) launches and its `ConfigDir/goverlay.vars` is missing `upscalertype`
- **THEN** the launcher writes `upscalertype=4` to `ConfigDir/goverlay.vars` before running freshness checks
- **AND** skips reinstalling DLSS-NR files when the game directory is otherwise up to date.

### Requirement: Non-destructive DLSS-NR INI synchronization on OptiScaler route
On the 64-bit OptiScaler route, the system SHALL synchronize `dlssnr-amd.ini` using timestamp-aware key-level merging in both up-to-date and install/update launch branches, preserving in-game `END` overlay settings while respecting `PRESERVE_INI` and `OPT_UNMANAGED_INI`.

#### Scenario: Game file modified in-game is newer or equal
- **WHEN** the game launches with `PRESERVE_INI=true`, `OPT_UNMANAGED_INI=0`, and `GameDir/dlssnr-amd.ini` exists with a modification time newer than or equal to `ConfigDir/dlssnr-amd.ini`
- **THEN** the launcher leaves `GameDir/dlssnr-amd.ini` untouched, preserving in-game adjustments such as Intensity, Local tone, and Local structure.

#### Scenario: GOverlay configuration is newer
- **WHEN** the game launches with `OPT_UNMANAGED_INI=0` and `ConfigDir/dlssnr-amd.ini` is newer than `GameDir/dlssnr-amd.ini` (or `PRESERVE_INI=false`)
- **THEN** the launcher merges only GOverlay-managed keys (`[Network]`, `[Preprocess]`, `[RenoDX]`, and `[wilsjo2]`) into `GameDir/dlssnr-amd.ini`
- **AND** preserves unrelated in-game fine-tuning keys in `GameDir/dlssnr-amd.ini`.

#### Scenario: Game INI missing on first install
- **WHEN** `GameDir/dlssnr-amd.ini` does not exist during launch
- **THEN** the launcher seeds it from the runtime template when present, merges GOverlay-managed keys, validates model availability, and writes both `GameDir/dlssnr-amd.ini` and `GameDir/dlssnr-amd/dlssnr-amd.default.ini`.

#### Scenario: Unmanaged INI mode enabled
- **WHEN** `OPT_UNMANAGED_INI=1` and `GameDir/dlssnr-amd.ini` already exists
- **THEN** the launcher leaves `GameDir/dlssnr-amd.ini` untouched regardless of timestamps.

### Requirement: Preserve in-game DLSS-NR settings in OptiScaler.ini
During DLSS-NR deployment on the 64-bit OptiScaler route, the launcher SHALL always apply structural wiring in `GameDir/OptiScaler.ini` but SHALL only write user-configurable `[DlssNr]` keys from `bgmod.conf` when creating the INI or when GOverlay settings take precedence.

#### Scenario: User changed upscaler ordering in-game
- **WHEN** `GameDir/OptiScaler.ini` already exists, `OPT_UNMANAGED_INI=1` or (`PRESERVE_INI=true` and `GameDir/OptiScaler.ini` is newer than or equal to `ConfigDir/OptiScaler.ini`)
- **THEN** the launcher preserves existing `Passes`, `RunBeforeSR`, `FinishedPicture`, and `SkinProtection` values in `GameDir/OptiScaler.ini`
- **AND** still enforces structural wiring (`Enabled=true`, `WhitePointSource=1`, `NvngxPath`, `LoadAsiPlugins=true`, `FGShortcutKey=-1`).

#### Scenario: Initial OptiScaler.ini creation or newer GOverlay config
- **WHEN** `GameDir/OptiScaler.ini` is newly initialized, or `OPT_UNMANAGED_INI=0` and (`PRESERVE_INI=false` or `ConfigDir/OptiScaler.ini` is newer than `GameDir/OptiScaler.ini`)
- **THEN** the launcher applies `Passes`, `RunBeforeSR`, `FinishedPicture`, and `SkinProtection` from `bgmod.conf` alongside structural wiring.
