# Proposal

## Why

Currently, vkBasalt is the only major overlay/post-processing integration in Goverlay that cannot be provisioned automatically in user space, forcing users to rely exclusively on host distribution packages. Furthermore, users frequently install only the 64-bit package (`vkbasalt`) while omitting the 32-bit package (`lib32-vkbasalt`), causing 32-bit Proton/Wine games to fail or launch without effects; providing automated multi-arch user-space provisioning eliminates distro dependency hurdles and ensures complete out-of-the-box compatibility.

## What Changes

- Add automated multi-arch (x86_64 and i686) download and installation for the vkBasalt Vulkan runtime from a hosted binary repository release asset when running natively (non-Flatpak).
- Place 64-bit and 32-bit `libvkbasalt.so` shared libraries into user-space directories (`~/.local/lib/vkbasalt/` and `~/.local/lib32/vkbasalt/` or `~/.local/share/goverlay/layers/vkbasalt/`).
- Generate and register opt-in implicit Vulkan layer manifests (`vkBasalt.json` and `vkBasalt.x86.json`) in `$XDG_DATA_HOME/vulkan/implicit_layer.d/` enforcing `ENABLE_VKBASALT=1` to prevent unwanted injection into desktop compositors, browsers, or other Vulkan applications.
- Update startup sanitization (`SanitizeImplicitVulkanLayers`) to validate vkBasalt shared libraries and remove stale or corrupted manifests.
- Update system dependency detection and Home tab module indicators so vkBasalt is recognized as satisfied when either system packages or user-space runtime layers are present.
- Extend `UninstallUserModule(MODULE_VKBASALT)` to clean up both 64-bit and 32-bit user-space libraries and manifests.

## Capabilities

### New Capabilities

- `vkbasalt-auto-install`: Covers automated multi-arch download, verification, opt-in layer manifest registration, sanitization, and dependency resolution for vkBasalt.

### Modified Capabilities

*(None)*

## Impact

- **Affected code**: `optiscaler_update.pas` (download, extraction, manifest generation, sanitization), `overlayunit.pas` (startup download thread), `goverlay_system.pas` / `apputils.pas` / `home_tab.pas` (dependency and status detection), `first_run_dialog.pas` (wizard module toggle & cleanup).
- **Dependencies**: Uses existing `curl`, `tar`, and standard Lazarus/FPC process and file management utilities.
- **Breaking changes**: None. Fully backward-compatible with existing system package installations of vkBasalt.
