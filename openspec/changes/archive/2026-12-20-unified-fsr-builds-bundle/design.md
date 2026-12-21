# Design

## Context

See `proposal.md` for background and motivation. GOverlay currently manages alternative FSR4 versions through individual DLL downloads from GitHub releases for `4.1.1b` and `4.0.2c`, while copying `Latest` from the OptiScaler stable cache. In `optiscaler_tab.pas`, `fsrversionComboBox` is populated with static strings (`Latest`, `4.1.1b`, `4.0.2c`). The new `4.1.2` release introduces a multi-DLL architecture (`amdvkffx64.dll` and `amdxcffx64.dll`) rather than the monolithic `amd_fidelityfx_upscaler_dx12.dll`, packaged alongside previous releases into `fsr-builds.tar.gz`.

## Goals / Non-Goals

**Goals:**
- Replace individual FSR DLL downloads with an atomic download and extraction of `fsr-builds.tar.gz`.
- Dynamically populate `fsrversionComboBox` from directories found in `~/.local/share/goverlay/FSR4/`, keeping `Latest` at the top and sorting versions descending.
- Persist and restore FSR selections by folder name (`fsrversion=<FolderName>`) across all upscaler methods.
- Support deploying single-DLL and multi-DLL FSR architectures to game and global configuration directories without leaving orphaned DLLs from previous selections.
- Update startup verification (`HasMissingMandatoryLibraries`) and `CheckAndInstallFsr4` to verify consolidated FSR4 directories.

**Non-Goals:**
- Rebuilding or recompiling upstream FSR DLLs inside GOverlay.
- Altering OptiScaler's internal Vulkan layer (`optiscaler-fsr4vk`).
- Deprecating the independent "Force FSR4-i8" toggle switch.

## Decisions

### 1. Consolidated Tarball Extraction
- **Choice**: Add constant `URL_FSR_BUILDS_TARBALL = 'https://github.com/benjamimgois/OptiScaler-builds/releases/download/fsr-builds-311026/fsr-builds.tar.gz'`. In `CheckAndInstallFsr4`, download `fsr-builds.tar.gz` to a temp file using `RunCurlWithProgress` and extract into `GetFSR4BasePath` using `ExtractTarArchive(TempTar, GetFSR4BasePath, 1)` (stripping the root `fsr-builds/` directory).
- **Rationale**: Eliminates multiple HTTP connections and ensures complete, consistent versions are installed in one pass.
- **Alternatives Considered**: Keeping individual DLL downloads. Rejected because multi-DLL releases like 4.1.2 multiply download requests and complicate startup checks.

### 2. Dynamic Directory Discovery for Combobox
- **Choice**: Implement `PopulateFsrVersionComboBox(ACombo: TComboBox)` in `optiscaler_tab.pas` that scans directories under `GetFSR4BasePath`. Always insert `'Latest'` at index 0, followed by subdirectories (`4.1.2`, `4.1.1b`, `4.0.2c`) sorted semantically descending.
- **Rationale**: Adding future FSR builds (or custom user builds) will automatically show up in GOverlay's UI without requiring Pascal code changes.
- **Alternatives Considered**: Hardcoding `4.1.2` into the list. Rejected because dynamic scanning is more flexible and matches the physical folder layout.

### 3. Name-Based Version Persistence
- **Choice**: In `goverlay.vars` and per-game configuration profiles, save the exact directory name (e.g., `fsrversion=4.1.2`). When restoring, select `ACombo.Items.IndexOf(SavedName)`. If not found, fallback to `0` (`Latest`).
- **Rationale**: Prevents index mismatch when new versions are added or directories reordered.

### 4. Multi-DLL Copy and Orphan Cleanup
- **Choice**: When copying FSR files to `gameconfig/global/` or game folders (`overlay_config.pas`, `sidebar_nav.pas`, and `bgmod.lpr`):
  1. Purge previous FSR candidate DLLs from target: `amd_fidelityfx_upscaler_dx12.dll`, `amdvkffx64.dll`, `amdxcffx64.dll`.
  2. Scan selected `FSR4/<version>/` directory and copy all `*.dll` files found into the target directory.
- **Rationale**: Ensures `4.1.2` deploys both `amdvkffx64.dll` and `amdxcffx64.dll`, while switching back to `4.1.1b` or `Latest` cleanly removes them and deploys `amd_fidelityfx_upscaler_dx12.dll`.

## Risks / Trade-offs

- **[Risk] User has existing legacy FSR4 folder structure** → *Mitigation*: `CheckAndInstallFsr4` extracts over the directory, updating existing subfolders without destroying custom files.
- **[Risk] Offline startup when FSR4 folder is empty** → *Mitigation*: `HasMissingMandatoryLibraries` reports missing FSR4; if curl download fails offline, GOverlay falls back to `Latest` from the local OptiScaler cache and boots with a notification.

## Migration Plan

1. Download and extract `fsr-builds.tar.gz` to populate `~/.local/share/goverlay/FSR4/`.
2. Existing configurations with `fsrversion=4.1.1b`, `4.0.2c`, or `Latest` will continue matching directory names seamlessly.
