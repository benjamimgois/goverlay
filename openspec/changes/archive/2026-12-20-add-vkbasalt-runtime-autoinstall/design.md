# Design

## Context

Goverlay manages several Vulkan layers (such as `vkSumi`, `lsfg-vk`, `MAKO`, `afmf-linux`, and `vkNemu`) in user space via `$XDG_DATA_HOME/vulkan/implicit_layer.d/`. However, `vkBasalt` has historically relied exclusively on system package managers. Furthermore, upstream `DadSchoorse/vkBasalt` does not provide compiled binary releases on GitHub, and Linux distributions frequently separate 64-bit and 32-bit packages, leaving many users without 32-bit compatibility for legacy Wine/Proton games.

## Goals / Non-Goals

**Goals:**
- Provide automated, zero-configuration user-space installation of vkBasalt for both 64-bit (x86_64) and 32-bit (i686) architectures.
- Ensure the layer is strictly opt-in (`ENABLE_VKBASALT=1`) so that non-game applications (browsers, compositors) are unaffected.
- Integrate validation, health check sanitization, and clean uninstallation matching Goverlay's existing modular design.

**Non-Goals:**
- Compiling vkBasalt from source on the user's machine (requires heavy compiler dependencies like Meson/Ninja/glslang).
- Replacing system package management when system packages are already installed and preferred.

## Decisions

### 1. Hosted Multi-Arch Runtime Tarball
- **Decision:** Host pre-compiled 64-bit and 32-bit shared libraries in a tarball (e.g., `vkbasalt-runtime-v0.3.2.10.tar.gz` hosted under `benjamimgois/OptiScaler-builds` or dedicated release repo).
- **Rationale:** Keeps the client implementation lightweight (`curl` + `tar`), deterministic, and fast, avoiding build dependencies on the client machine.
- **Alternatives considered:**
  - *Extracting from distribution packages (e.g., Arch `.pkg.tar.zst`):* Subject to upstream mirror rotation, 404 errors, and distro-specific library linkages.

### 2. User-Space Filesystem Layout
- **Decision:** Extract binaries into standard user-space library paths:
  - 64-bit: `~/.local/lib/vkbasalt/libvkbasalt.so`
  - 32-bit: `~/.local/lib32/vkbasalt/libvkbasalt.so`
- **Rationale:** Mirrors the proven directory structure used by `MAKO` and `lsfg-vk` in Goverlay.

### 3. Dual Opt-In Implicit Layer Manifests
- **Decision:** Generate two separate layer manifests in `$XDG_DATA_HOME/vulkan/implicit_layer.d/`:
  - `vkBasalt.json`: points to the 64-bit `.so`
  - `vkBasalt.x86.json`: points to the 32-bit `.so`
  Both manifests include:
  ```json
  "enable_environment": {
    "ENABLE_VKBASALT": "1"
  },
  "disable_environment": {
    "DISABLE_VKBASALT": "1"
  }
  ```
- **Rationale:** The Vulkan Loader automatically queries both manifests. 64-bit processes cleanly reject the 32-bit ELF without failing, and 32-bit processes cleanly reject the 64-bit ELF. The opt-in environment guard guarantees that applications not explicitly launched with `ENABLE_VKBASALT=1` will not load the layer.

### 4. Integration into Startup Sanitization and Uninstallation
- **Decision:** Include `vkBasalt.json` and `vkBasalt.x86.json` in `SanitizeImplicitVulkanLayers` to purge corrupted/stale manifests, and extend `UninstallUserModule(MODULE_VKBASALT)` to delete both 32-bit and 64-bit user libraries and manifests.
- **Rationale:** Prevents orphaned layer manifests from lingering if a user unchecks vkBasalt or manual file deletion occurs.

## Risks / Trade-offs

- **[Risk]** Running inside a Flatpak sandbox where user-space host layers should not be created.
  - **Mitigation:** Goverlay checks `IsRunningInFlatpak` and skips downloading/registering host user-space layers, delegating to `org.freedesktop.Platform.VulkanLayer.vkBasalt`.
- **[Risk]** Corrupted download or partial tar extraction.
  - **Mitigation:** Download to temporary file first, extract, and execute `IsValidSharedLibrary` on both `libvkbasalt.so` binaries before creating any `.json` manifest.
- **[Risk]** System and user layers co-existing.
  - **Mitigation:** Vulkan Loader handles layer precedence by name (`VK_LAYER_VKBASALT_post_processing`). If both are present, user-space layers take precedence in user environments without conflicting.

## Migration Plan

1. Users with existing system packages (`/usr/lib/libvkbasalt.so`) continue using their system package without modification.
2. Users lacking vkBasalt or running with missing 32-bit libraries will receive the automated multi-arch install when the vkBasalt module is enabled.
3. No breaking configuration changes for existing `vkBasalt.conf` or shader paths.
