# Spec Delta

## ADDED Requirements

### Requirement: Shared ReShade Shader Provisioning for vkBasalt
`vkBasalt` SHALL read ReShade `.fx` shaders from the shared `~/.local/share/goverlay/reshade/shaders/` directory populated with all five curated packs (falling back to `~/.config/vkBasalt/reshade-shaders` only if the shared directory does not exist and legacy shaders do). `SaveVkBasaltConfig` SHALL expand real subdirectories under `Shaders/` and `Textures/` into `:`-separated `reshadeIncludePath` and `reshadeTexturePath` entries.

#### Scenario: Saving vkBasalt.conf with nested shared shader packs
- **WHEN** `SaveVkBasaltConfig` writes `vkBasalt.conf` while shaders exist in nested subdirectories such as `Shaders/SweetFX/`
- **THEN** `reshadeIncludePath` and `reshadeTexturePath` list each real subdirectory separated by `:` without relying on `**` globs.

#### Scenario: Updating vkBasalt shaders delegates to shared installer
- **WHEN** the user triggers shader installation or update from `vkBasalt`
- **THEN** Goverlay provisions all five shared shader packs into `~/.local/share/goverlay/reshade/shaders/` instead of cloning `benjamimgois/reshade-shaders` into `~/.config/vkBasalt/reshade-shaders`.

## MODIFIED Requirements

### Requirement: Complete Multi-Arch User-Space Uninstallation
When the `vkBasalt` user module is uninstalled or deselected in the modular setup wizard, Goverlay SHALL remove all user-space 64-bit and 32-bit `vkBasalt` binaries, configurations, and layer manifests, and SHALL preserve `~/.local/share/goverlay/reshade/shaders/` while `ReShade` or `vkPost` remains enabled (removing it only when all three post-processing engines are disabled or on `ALL`).

#### Scenario: Deselection in first-run or component setup
- **WHEN** the user unchecks `vkBasalt` and confirms the component setup dialog
- **THEN** Goverlay deletes `vkBasalt.json`, `vkBasalt.x86.json`, the 64-bit and 32-bit `vkBasalt` library directories, and custom user layer data.

#### Scenario: Shared shaders preserved when ReShade or vkPost remains enabled
- **WHEN** the user uninstalls `vkBasalt` while `ReShade` or `vkPost` is still enabled
- **THEN** `~/.local/share/goverlay/reshade/shaders/` is preserved intact on disk.
