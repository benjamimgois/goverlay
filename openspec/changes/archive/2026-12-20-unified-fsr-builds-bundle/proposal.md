# Proposal

## Why

Currently, GOverlay downloads individual FSR4 alternative builds (`4.1.1b` and `4.0.2c`) via separate HTTP requests to GitHub during first launch and startup self-healing, while `fsrversionComboBox` is restricted to hardcoded items. A consolidated multi-build archive `fsr-builds.tar.gz` has been published upstream that bundles existing builds along with the new `4.1.2` release (containing native backend libraries `amdvkffx64.dll` and `amdxcffx64.dll`).

Transitioning to a single compressed archive download eliminates scattered network requests, ensures atomic installation of all FSR builds, dynamically surfaces all available FSR directory versions in the user interface across all upscaler methods, and properly deploys multi-DLL version architectures.

## What Changes

- **Consolidated FSR Builds Archive Download**: Update `CheckAndInstallFsr4` to download `fsr-builds.tar.gz` from `https://github.com/benjamimgois/OptiScaler-builds/releases/download/fsr-builds-311026/fsr-builds.tar.gz` and extract all subdirectories (`4.1.2/`, `4.1.1b/`, `4.0.2c/`) into `~/.local/share/goverlay/FSR4/`, replacing individual per-DLL network calls.
- **Dynamic FSR Version Combobox**: Populate `fsrversionComboBox` dynamically by scanning directory entries inside `~/.local/share/goverlay/FSR4/`, always placing `Latest` at the top followed by descending semantic versions (`4.1.2`, `4.1.1b`, `4.0.2c`).
- **Name-Based Version Persistence**: Persist and restore FSR version configuration by folder name (`fsrversion=<FolderName>`) in `goverlay.vars` and per-game config profiles, eliminating fragile hardcoded combobox indices.
- **Multi-DLL Deployment Support**: Update FSR deployment logic (`overlay_config.pas`, `sidebar_nav.pas`, `bgmod.lpr`) to deploy all `.dll` files found in the selected FSR directory (supporting both single-DLL builds like `amd_fidelityfx_upscaler_dx12.dll` and multi-DLL architectures like `amdvkffx64.dll` + `amdxcffx64.dll` in 4.1.2), while purging previous FSR DLL variants to prevent collisions.
- **Universal Method Support**: Ensure FSR version selection and file synchronization apply across all upscaler methods (OptiScaler, DLSS Enabler, HelixSR).
- **Startup Integrity Audit**: Update `HasMissingMandatoryLibraries` to verify the presence of the consolidated FSR4 version directories and trigger the unified archive download when missing.

## Capabilities

### New Capabilities

*(None)*

### Modified Capabilities

- `optiscaler-fsr4-versions`: Update download mechanism to use unified `fsr-builds.tar.gz` bundle, dynamically populate `fsrversionComboBox` from `FSR4/` subdirectories, support multi-DLL deployment for 4.1.2, and enforce name-based version persistence across all upscaler methods.
- `startup-libraries-verification`: Update mandatory library audit and self-healing for FSR4 to verify consolidated version directories and fetch `fsr-builds.tar.gz` in a single download operation.

## Impact

- **Code Units**: `constants.pas`, `bgmod_resources.pas`, `optiscaler_update.pas`, `optiscaler_tab.pas`, `overlay_config.pas`, `sidebar_nav.pas`, `bgmod.lpr`, `tests/gui/gui_test_cases.pas`, `tests/logic/logic_test_cases.pas`.
- **Network / Dependencies**: Download endpoint updated to `fsr-builds.tar.gz` using standard `ExtractTarArchive`.
- **Disk Footprint**: `~/.local/share/goverlay/FSR4/` populated with `Latest/`, `4.1.2/`, `4.1.1b/`, and `4.0.2c/`.
