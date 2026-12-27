# Tasks

## 1. Shared Shader Directory & 5-Pack Auto-Installer

- [x] 1.1 Add `TConfigManager.GetSharedReShadeShadersDir` in `configmanager.pas` returning `~/.local/share/goverlay/reshade/shaders` (via `GetGOverlayDataDir`) and update `GetReshadeShadersFolder` to return the shared directory (with legacy fallback to `~/.config/vkBasalt/reshade-shaders` only when shared is absent and legacy exists). Verify compilation succeeds.
- [x] 1.2 Add `AreSharedReShadeShadersInstalled` and `CheckAndInstallSharedReShadeShaders` in `optiscaler_update.pas` covering all 5 packs (`standard`, `sweetfx`, `quint`, `astrayfx`, `prod80`, installing `standard` first) and delegate `CheckAndInstallVkBasaltShaders` to it. Verify each pack's `CheckFile` skips already-installed packs when `AForce = False`.
- [x] 1.3 Wire `CheckAndInstallSharedReShadeShaders` into `TStartupDownloadThread.Execute` (`overlayunit.pas`) and `HasMissingMandatoryLibraries` (`optiscaler_update.pas`) whenever any of `MODULE_RESHADE`, `MODULE_VKBASALT`, or `MODULE_VKPOST` is enabled. Verify startup triggers provisioning even when only `vkPost` is enabled.

## 2. `vkBasalt` Shared Shader Discovery & Subdirectory Expansion

- [x] 2.1 Add `BuildSubdirSearchPath` in `overlay_config.pas` and update `SaveVkBasaltConfig` to prefer `<Settings.BasaltFolder>/reshade-shaders` when it exists (for test isolation/legacy) or `GetSharedReShadeShadersDir` otherwise, expanding real subdirectories under `Shaders/` and `Textures/` separated by `:` (no `**` globs). Verify with a unit test covering nested `Shaders/SweetFX/`.
- [x] 2.2 Update `vkbasalt_tab.pas` and `overlayunit.pas` to read shaders from the shared directory (recursively) and update `vkbasalt_tab.pas`'s shader install/update button to delegate to `CheckAndInstallSharedReShadeShaders(True, ...)` instead of cloning `benjamimgois/reshade-shaders`. Verify compilation succeeds.

## 3. `ReShade` & `vkPost` Integration & Safe Uninstall

- [x] 3.1 Update `vkpost_tab.pas:GetShadersRootDir`, `overlay_config.pas:SaveVkPostConfig`, and `reshade_tab.pas` (keeping all 5 pack status cards intact) to reference `TConfigManager.GetSharedReShadeShadersDir` consistently. Verify no hardcoded divergent shader paths remain in those units.
- [x] 3.2 Update `UninstallUserModule` in `optiscaler_update.pas` so `GetSharedReShadeShadersDir` is removed only on `ALL` or when none of `MODULE_RESHADE`, `MODULE_VKBASALT`, or `MODULE_VKPOST` remain enabled. Verify uninstalling one module while another is enabled keeps the shared shaders directory.

## 4. Unit Tests & Build Verification

- [x] 4.1 Add unit tests in `tests/logic/logic_test_cases.pas` covering `SaveVkBasaltConfig` recursive `:`-separated subdirectory expansion (`reshadeIncludePath` / `reshadeTexturePath`) and `AreSharedReShadeShadersInstalled` with all 5 check files vs missing pack.
- [x] 4.2 Run `make goverlay` and `make test-logic` and verify compilation succeeds with zero errors and all `ReShade`/`vkBasalt`/`vkPost` logic tests pass.

## Workflow follow-up

- Review and archive the change once verified.
