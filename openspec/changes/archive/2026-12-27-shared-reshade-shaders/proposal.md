# Proposal

## Why

Today `ReShade`, `vkBasalt`, and `vkPost` use fragmented ReShade shader collections: `ReShade` downloads only `crosire/reshade-shaders` (`slim`) while the other four packs (`SweetFX`, `qUINT`, `AstrayFX`, `Prod80`) are manual opt-in; `vkPost` downloads no shaders at all (leaving its `ReShade FX` tab empty when enabled without `ReShade`); and `vkBasalt` downloads a separate repository (`benjamimgois/reshade-shaders`) into a separate directory (`~/.config/vkBasalt/reshade-shaders`). Users expect the exact same complete base of ReShade effects across all three post-processing engines, automatically provisioned whenever any of them is selected.

## What Changes

- **Single shared shader directory (`~/.local/share/goverlay/reshade/shaders/`)**:
  - Introduce a central helper (`GetSharedReShadeShadersDir`) used by `ReShade`, `vkBasalt`, and `vkPost`, keeping a legacy fallback read for `~/.config/vkBasalt/reshade-shaders` only when the shared directory does not yet exist.
- **Automatic provisioning of all 5 shader packs**:
  - Add `CheckAndInstallSharedReShadeShaders` in `optiscaler_update.pas` to automatically download and extract all 5 curated packs (`standard` / crosire, `sweetfx`, `quint`, `astrayfx`, `prod80`) into the shared directory whenever any of `MODULE_RESHADE`, `MODULE_VKBASALT`, or `MODULE_VKPOST` is enabled (including the startup gate `HasMissingMandatoryLibraries` / `FNeedsDownload`).
  - Retire the separate `benjamimgois/reshade-shaders` download in `vkBasalt` in favor of the shared 5-pack collection.
- **Keep individual pack status cards in ReShade tab**:
  - Retain the 5 pack status rows in `reshade_tab.pas` so users can inspect each pack's installation state and reinstall/update packs individually.
- **`vkBasalt` recursive shader discovery & subfolder path expansion**:
  - Update `SaveVkBasaltConfig` in `overlay_config.pas` to expand real subdirectories under `Shaders/` and `Textures/` into `:`-separated `reshadeIncludePath` and `reshadeTexturePath` entries (since `vkBasalt` does not support `**` recursive globs).
  - Update `vkbasalt_tab.pas`, `configmanager.pas`, and `overlayunit.pas` to discover shaders recursively from the shared directory and delegate updates to `CheckAndInstallSharedReShadeShaders`.
- **Safe shared uninstallation**:
  - Update `UninstallUserModule` in `optiscaler_update.pas` so `~/.local/share/goverlay/reshade/shaders/` is deleted only when none of `MODULE_RESHADE`, `MODULE_VKBASALT`, or `MODULE_VKPOST` remain enabled (or on `ALL`).

## Capabilities

### New Capabilities

<!-- None -->

### Modified Capabilities

- `reshade-post-processing`: Automatically provision all 5 curated shader packs into the shared directory whenever any of `ReShade`, `vkBasalt`, or `vkPost` is enabled, while preserving the 5 pack status cards in the `Shaders` card.
- `vkbasalt-auto-install`: Move `vkBasalt` shader provisioning to the shared 5-pack directory with recursive subdirectory expansion in `vkBasalt.conf`, and keep shared shaders during uninstall when `ReShade` or `vkPost` remains enabled.
- `vkpost-post-processing`: Automatically trigger shared 5-pack shader provisioning when `vkPost` is enabled, and keep shared shaders during uninstall when `ReShade` or `vkBasalt` remains enabled.

## Impact

- Shared installer, gate & uninstall: `optiscaler_update.pas`
- Config paths & `vkBasalt` subdir expansion: `configmanager.pas`, `overlay_config.pas`
- Startup & tab integration: `overlayunit.pas`, `vkbasalt_tab.pas`, `reshade_tab.pas`, `vkpost_tab.pas`
- Tests: `tests/logic/logic_test_cases.pas`, `tests/gui/gui_test_cases.pas`
