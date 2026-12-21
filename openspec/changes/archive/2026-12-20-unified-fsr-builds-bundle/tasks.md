# Tasks

## 1. Constants, Directory Setup & Consolidated Tarball Download

- [x] 1.1 Add `URL_FSR_BUILDS_TARBALL = 'https://github.com/benjamimgois/OptiScaler-builds/releases/download/fsr-builds-311026/fsr-builds.tar.gz'` in `constants.pas` and verify syntax
- [x] 1.2 Update `EnsureFSR4Directories` in `bgmod_resources.pas` to ensure `Latest`, `4.1.2`, `4.1.1b`, and `4.0.2c` subdirectories
- [x] 1.3 Refactor `CheckAndInstallFsr4` in `optiscaler_update.pas` to download `fsr-builds.tar.gz` via `RunCurlWithProgress` and extract with `ExtractTarArchive(TempTar, GetFSR4BasePath, 1)`, and verify extraction creates `4.1.2/`, `4.1.1b/`, and `4.0.2c/`
- [x] 1.4 Update `HasMissingMandatoryLibraries` in `optiscaler_update.pas` to audit the consolidated FSR4 version directories rather than obsolete individual download URLs

## 2. Dynamic Combobox & Version Persistence

- [x] 2.1 Implement dynamic directory scanning for `fsrversionComboBox` in `optiscaler_tab.pas` (keeping `Latest` at index 0 and sorting discovered versions descending)
- [x] 2.2 Update FSR version load and save in `optiscaler_tab.pas` and `overlay_config.pas` to persist by directory name (`fsrversion=...`) instead of hardcoded item indices
- [x] 2.3 Ensure FSR version selector is visible and functional across all spatial upscaler methods (OptiScaler, DLSS Enabler, HelixSR)

## 3. Multi-DLL Deployment & Synchronization

- [x] 3.1 Update FSR file deployment in `overlay_config.pas` to purge existing FSR DLL variants (`amd_fidelityfx_upscaler_dx12.dll`, `amdvkffx64.dll`, `amdxcffx64.dll`) and copy all `.dll` files from the selected `FSR4/<version>/` folder
- [x] 3.2 Update `sidebar_nav.pas:CopyOptiScalerGameFiles` to copy all DLLs from the selected FSR directory into the game config directory
- [x] 3.3 Update `bgmod.lpr` to resolve and deploy multi-DLL architectures (`amdvkffx64.dll` + `amdxcffx64.dll`) when `fsrversion=4.1.2` is selected

## 4. Testing & Verification

- [x] 4.1 Update and add unit tests in `tests/gui/gui_test_cases.pas` and `tests/logic/logic_test_cases.pas` to validate dynamic combobox population, name-based persistence, and multi-DLL deployment
- [x] 4.2 Rebuild GOverlay with `lazbuild -B goverlay.lpi` and run both GUI (`--ws=qt6 tests/gui/gui_tests.lpi`) and logic test suites verifying 100% pass rate
