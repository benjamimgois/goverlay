# Proposal

## Why

In GitHub issue #529, `vkPost` maintainer `@KowabungaOfficial` reviewed Goverlay's `vkPost` integration (commit `2669d4d`) and validated its generated configs against `vkPost 0.9.1`. While the core option keys, formats, and ranges match `vkPost`, four concrete bugs break ReShade shaders, user config safety, ARM64/32-bit OpenGL installation, and Debian/Ubuntu `.deb` detection:

1. **Shader / uniform key collision**: ReShade effects are written under their bare filename (e.g., `Vibrance = ".../Vibrance.fx"`), so adjusting an identically named shader uniform (e.g., `Vibrance = 0.40`) overwrites the shader path and prevents `vkPost` from loading it.
2. **Built-in name filtering and missing 0.9.0 built-ins**: `IsVkPostBuiltInEffect` skips ReShade shaders named like built-ins (`CAS.fx`, `FXAA.fx`, `SMAA.fx`, `Deband.fx`, `LUT.fx`) and is missing `rcas`, `grain`, and `vignette`.
3. **Destructive config overwrites and dropped custom `.fx` entries**: Saving `~/.config/vkPost/vkPost.conf` overwrites user comments and custom edits with no backup, and `TVkPostTabHelper.LoadConfig` drops custom `.fx` path definitions outside Goverlay's shader directory while leaving their tokens in `effects`.
4. **Installer and `bgmod` gaps (ARM64, launcher, OpenGL `$LIB`, `.deb` path)**: `CheckAndInstallVkPost` ignores `vkPost-*-Linux-ARM64.tar.gz` and `vkPost.aarch64.json`, fails to locate `vkPost-<version>/vkpost`, copies the 64-bit `libvkpost-gl.so` into `vkpost-gl/lib/` (breaking 32-bit native OpenGL games on Fedora/openSUSE where `$LIB` is `lib`), and `bgmod.lpr` omits `/usr/lib/x86_64-linux-gnu/libvkpost-gl.so` (the `.deb` install path) and ARM64 library paths.

Fixing these four items now restores full ReShade compatibility, protects existing user `vkPost.conf` files, and aligns installation with `vkPost 0.9.1`'s multi-arch `install.sh`.

## What Changes

- **Collision-safe ReShade shader keys (`fx_`)**: Prefix Goverlay-managed ReShade shader keys with `fx_` in both `effects = ...` and shader path definitions, transparently migrate legacy unprefixed Goverlay shader entries on load, and stop filtering `.fx` definitions through `IsVkPostBuiltInEffect`.
- **Updated built-in effect list**: Add `rcas`, `grain`, and `vignette` to `IsVkPostBuiltInEffect` to match `vkPost 0.9.0+`.
- **One-time config backup & custom `.fx` preservation**: Create `<CfgPath>.bak` once before overwriting an existing `vkPost.conf` that does not carry Goverlay's generated header, and preserve custom `.fx` path definitions outside Goverlay's shader directory across load/save cycles.
- **Multi-arch `vkPost` provisioning via bundled `install.sh`**: Update `ParseVkPostReleaseJson` to select `-linux-arm64.tar.gz` on `aarch64` and `-linux.tar.gz` on `x86_64`; delegate installation in `CheckAndInstallVkPost` to the extracted tarball's bundled `install.sh` (which handles `$LIB` probing, 32-bit `x86_64`, `~/.local/bin/vkpost`, and arch-specific layer manifests); record `version.txt`; and include `aarch64` in system layer checks and uninstallation.
- **`bgmod` OpenGL `LD_PRELOAD` paths**: Detect `~/.local/lib/vkpost-gl/lib/aarch64-linux-gnu/libvkpost-gl.so`, `/usr/lib/x86_64-linux-gnu/libvkpost-gl.so`, and `/usr/lib/aarch64-linux-gnu/libvkpost-gl.so` when injecting `libvkpost-gl.so` for native Linux games.

### Non-goals

- Adding UI controls for new `vkPost 0.9.0` options (`rcas`, `grain`, `vignette` toggles/sliders, `showTimings`/`timingsKey`, `reshadeDefines`, ReShade `.ini` presets as effects, `Technique@File.fx`). Those are tracked as a separate follow-up.

## Capabilities

### New Capabilities

<!-- None -->

### Modified Capabilities

- `vkpost-post-processing`: Update runtime provisioning (ARM64 + bundled `install.sh`), system detection/uninstallation (`aarch64`), built-in effect list and one-time config backup, collision-safe `fx_` ReShade shader keys with custom `.fx` preservation, and `bgmod` OpenGL `.deb`/ARM64 `LD_PRELOAD` discovery.

## Impact

- Config serialization & helpers: `overlay_config.pas`
- `vkPost` tab UI & load/save sync: `vkpost_tab.pas`
- `vkPost` downloader, installer & uninstaller: `optiscaler_update.pas`
- Game launcher OpenGL preload detection: `bgmod.lpr`
- Unit tests: `tests/logic/logic_test_cases.pas`
