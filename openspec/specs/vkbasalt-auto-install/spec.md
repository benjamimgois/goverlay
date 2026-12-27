# vkbasalt-auto-install Specification

## Purpose

Automates the download, multi-arch (64-bit and 32-bit) provisioning, opt-in layer manifest generation, sanitization, and dependency tracking of the vkBasalt Vulkan post-processing layer.

## Requirements

### Requirement: Automated Multi-Arch vkBasalt Runtime Provisioning
Goverlay SHALL verify the presence of vkBasalt runtime libraries during startup when the vkBasalt module is active in a native Linux environment. If missing, it SHALL download a multi-arch runtime package containing both 64-bit and 32-bit `libvkbasalt.so` binaries, extract them into designated user-space library paths, and validate each binary's ELF integrity before manifest activation.

#### Scenario: Native startup when vkBasalt is missing
- **WHEN** Goverlay starts in a native environment with the vkBasalt module enabled and user-space binaries are missing
- **THEN** the system downloads the multi-arch package, extracts 64-bit `libvkbasalt.so` to the user 64-bit library directory and 32-bit `libvkbasalt.so` to the user 32-bit library directory, verifies both ELF files, and reports progress.

#### Scenario: Startup in Flatpak environment
- **WHEN** Goverlay runs inside a Flatpak container
- **THEN** the system skips downloading host user-space binaries and leaves layer management to the Flatpak runtime extension.

#### Scenario: Download failure or corrupted payload
- **WHEN** the download fails, encounters an HTTP error, or yields an invalid ELF binary
- **THEN** Goverlay logs an error, removes partial or corrupt artifacts, and aborts manifest creation without modifying system layer state.

### Requirement: Opt-In Vulkan Layer Manifest Registration
Goverlay SHALL generate implicit Vulkan layer manifests for both 64-bit and 32-bit runtimes only when the corresponding validated shared objects exist on disk. Both manifests SHALL explicitly declare `ENABLE_VKBASALT=1` under `enable_environment` to ensure the layer remains strictly opt-in and does not hook into desktop compositors, web browsers, or non-game applications.

#### Scenario: Writing dual-architecture implicit layer manifests
- **WHEN** both 64-bit and 32-bit `libvkbasalt.so` binaries pass ELF validation
- **THEN** Goverlay writes `vkBasalt.json` pointing to the 64-bit binary and `vkBasalt.x86.json` pointing to the 32-bit binary in `$XDG_DATA_HOME/vulkan/implicit_layer.d/`, each configured with opt-in environment keys.

#### Scenario: Missing library prevents manifest creation
- **WHEN** either target shared object cannot be validated on disk
- **THEN** Goverlay does not create or update the corresponding layer manifest file.

### Requirement: Startup Implicit Layer Sanitization and Health Check
During the startup verification routine, Goverlay SHALL inspect existing user-space vkBasalt manifests and verify that the target shared library files exist and are valid ELF binaries. Any orphaned, corrupted, or invalid manifest SHALL be purged immediately.

#### Scenario: Orphaned manifest detected on startup
- **WHEN** `vkBasalt.json` or `vkBasalt.x86.json` exists in the implicit layers directory but the referenced shared library file is missing or invalid
- **THEN** Goverlay removes the invalid manifest file from disk during startup sanitization.

### Requirement: System Dependency and Status Indicator Recognition
The system dependency checker and Home tab status indicator SHALL recognize vkBasalt as satisfied when either a valid system-wide package or a valid user-space installation is detected.

#### Scenario: User-space vkBasalt satisfies dependency checks
- **WHEN** valid user-space vkBasalt manifests and libraries are installed
- **THEN** Goverlay does not report vkBasalt as a missing dependency and displays an active status dot on the Home tab.

### Requirement: Complete Multi-Arch User-Space Uninstallation
When the `vkBasalt` user module is uninstalled or deselected in the modular setup wizard, Goverlay SHALL remove all user-space 64-bit and 32-bit `vkBasalt` binaries, configurations, and layer manifests, and SHALL preserve `~/.local/share/goverlay/reshade/shaders/` while `ReShade` or `vkPost` remains enabled (removing it only when all three post-processing engines are disabled or on `ALL`).

#### Scenario: Deselection in first-run or component setup
- **WHEN** the user unchecks `vkBasalt` and confirms the component setup dialog
- **THEN** Goverlay deletes `vkBasalt.json`, `vkBasalt.x86.json`, the 64-bit and 32-bit `vkBasalt` library directories, and custom user layer data.

#### Scenario: Shared shaders preserved when ReShade or vkPost remains enabled
- **WHEN** the user uninstalls `vkBasalt` while `ReShade` or `vkPost` is still enabled
- **THEN** `~/.local/share/goverlay/reshade/shaders/` is preserved intact on disk.

### Requirement: Shared ReShade Shader Provisioning for vkBasalt
`vkBasalt` SHALL read ReShade `.fx` shaders from the shared `~/.local/share/goverlay/reshade/shaders/` directory populated with all five curated packs (falling back to `~/.config/vkBasalt/reshade-shaders` only if the shared directory does not exist and legacy shaders do). `SaveVkBasaltConfig` SHALL expand real subdirectories under `Shaders/` and `Textures/` into `:`-separated `reshadeIncludePath` and `reshadeTexturePath` entries.

#### Scenario: Saving vkBasalt.conf with nested shared shader packs
- **WHEN** `SaveVkBasaltConfig` writes `vkBasalt.conf` while shaders exist in nested subdirectories such as `Shaders/SweetFX/`
- **THEN** `reshadeIncludePath` and `reshadeTexturePath` list each real subdirectory separated by `:` without relying on `**` globs.

#### Scenario: Updating vkBasalt shaders delegates to shared installer
- **WHEN** the user triggers shader installation or update from `vkBasalt`
- **THEN** Goverlay provisions all five shared shader packs into `~/.local/share/goverlay/reshade/shaders/` instead of cloning `benjamimgois/reshade-shaders` into `~/.config/vkBasalt/reshade-shaders`.
