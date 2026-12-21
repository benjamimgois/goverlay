# optiscaler-fsr4-versions Specification

## Purpose
Enables selection and automated deployment of alternative FSR4 versions in OptiScaler, maintaining a centralized cache of builds, removing legacy channel-level FSR folders, and ensuring reliable restoration of the official bundled release.

## Requirements

### Requirement: FSR Version Selection UI
The system SHALL display an "FSR Version" combobox with label permanently visible below "Prefered upscaler" inside the "Upscaler" section of the OptiScaler configuration tab across all supported upscaler methods, dynamically populated with all subdirectories discovered within `~/.local/share/goverlay/FSR4/`.

#### Scenario: Default option is Latest
- **WHEN** user opens the OptiScaler tab for global or per-game configuration
- **THEN** the "FSR Version" combobox displays "Latest" at the top followed by discovered version folders (such as "4.1.2", "4.1.1b", and "4.0.2c"), defaulting to "Latest" if not previously configured.

#### Scenario: User selects alternative version
- **WHEN** user selects an alternative version (such as "4.1.2", "4.1.1b", or "4.0.2c") from the FSR Version combobox
- **THEN** the selection is automatically persisted via auto-save by folder name in `goverlay.vars` (`fsrversion=<FolderName>`) and restored across application restarts.
### Requirement: Centralized FSR4 Directory and Download of Alternative Builds
The system SHALL maintain a centralized `FSR4/` directory under GOverlay's data directory containing subdirectories for each build version, downloading and extracting the consolidated `fsr-builds.tar.gz` archive during OptiScaler setup, update, or startup integrity self-healing.

#### Scenario: Alternative builds downloaded during setup
- **WHEN** OptiScaler is downloaded, installed, or updated
- **THEN** the system ensures `~/.local/share/goverlay/FSR4/` exists and downloads the consolidated `fsr-builds.tar.gz` archive, extracting all version subdirectories (`4.1.2`, `4.1.1b`, `4.0.2c`) into `FSR4/` if not already cached.

#### Scenario: Alternative builds verified and restored at startup
- **WHEN** GOverlay starts up and any required FSR4 build subfolder is missing or empty
- **THEN** the system automatically triggers a download of `fsr-builds.tar.gz` and extracts missing components into `FSR4/`.
### Requirement: Pristine Latest Version Preservation and Restoration
The system SHALL ensure the native `amd_fidelityfx_upscaler_dx12.dll` bundled with the OptiScaler release is stored in `~/.local/share/goverlay/FSR4/Latest/` and restored cleanly whenever the user selects "Latest", while deploying all library files from the selected alternative directory when an alternative build is selected.

#### Scenario: Restoring Latest version
- **WHEN** user selects "Latest" in the FSR Version combobox and saves the configuration
- **THEN** the system purges any existing alternative FSR DLLs from the target configuration directory and copies `amd_fidelityfx_upscaler_dx12.dll` from `FSR4/Latest/` into the target configuration directory.

#### Scenario: Deploying alternative version
- **WHEN** user selects an alternative version (such as "4.1.2" containing `amdvkffx64.dll` and `amdxcffx64.dll`, or "4.1.1b" / "4.0.2c") and saves the configuration
- **THEN** the system purges previous FSR DLL variants from the target configuration directory and copies all DLL files from the corresponding `FSR4/<version>/` directory into the target configuration directory.
### Requirement: Legacy FSR4 Folder Deprecation
The system SHALL NOT create or sync legacy `FSR4_LATEST` or `FSR4_INT8` subdirectories within `optiscaler-stable`, `optiscaler-edge`, or game configuration folders.

#### Scenario: Setup does not create legacy directories
- **WHEN** OptiScaler is installed, updated, or synced
- **THEN** only the centralized `~/.local/share/goverlay/FSR4/` directory is used, and legacy `FSR4_LATEST` and `FSR4_INT8` folders are neither created nor copied.
### Requirement: Independent Force FSR4-i8 Toggle
The system SHALL preserve the independent "Force FSR4-i8" toggle switch controlling `Fsr4ForceEnableInt8` in `OptiScaler.ini` independently of the FSR Version combobox selection.

#### Scenario: Toggle switch operates independently
- **WHEN** user toggles "Force FSR4-i8"
- **THEN** `Fsr4ForceEnableInt8` in `OptiScaler.ini` is set to `true` or `false` without overriding the selected FSR version DLL.
### Requirement: Custom FSR Build Import UI and Validation
The system SHALL provide an import button adjacent to the "FSR Version" combobox allowing users to import custom FSR builds from single DLL files or multi-DLL folders into `~/.local/share/goverlay/FSR4/<VersionName>/`, validating version names and automatically updating UI options.

#### Scenario: Successful single DLL import
- **WHEN** user clicks the FSR import button, selects a DLL file, and inputs a valid custom version name (e.g., "4.1.0-deck-int8")
- **THEN** the system creates `~/.local/share/goverlay/FSR4/4.1.0-deck-int8/`, copies the DLL as `amd_fidelityfx_upscaler_dx12.dll`, refreshes the combobox, selects the new entry, and displays a success toast notification.

#### Scenario: Successful multi-DLL folder import
- **WHEN** user clicks the FSR import button, selects a directory containing multiple FSR companion DLLs (`amdvkffx64.dll`, `amdxcffx64.dll`), and enters a valid version name
- **THEN** the system copies all companion DLLs into `~/.local/share/goverlay/FSR4/<VersionName>/`, refreshes the combobox, and selects the imported version.

#### Scenario: Invalid or reserved version tag rejected
- **WHEN** user attempts to import a custom FSR build with an empty name or a reserved tag such as "Latest"
- **THEN** the system displays a warning notification, aborts the import, and leaves existing FSR versions intact.

#### Scenario: Immediate selection and persistence upon import
- **WHEN** a custom FSR build is imported successfully
- **THEN** the "FSR Version" combobox immediately selects the imported version and triggers auto-save so `fsrversion=<VersionName>` is persisted to `goverlay.vars`.
