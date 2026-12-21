# Tasks

## 1. Constants and Detection Infrastructure

- [x] 1.1 Add vkBasalt multi-arch runtime URL constants (`URL_VKBASALT_BUILDS_TARBALL` / release endpoints) to `constants.pas` and verify compilation.
- [x] 1.2 Implement user-space detection helper `IsVkBasaltInstalled` in `optiscaler_update.pas` checking for valid `vkBasalt.json` and `libvkbasalt.so` in user paths.
- [x] 1.3 Update system dependency checks in `goverlay_system.pas`, `apputils.pas`, and `home_tab.pas` to recognize user-space vkBasalt installations without flagging false missing dependencies.

## 2. Multi-Arch Runtime Provisioning

- [x] 2.1 Implement `CheckAndInstallVkBasalt` in `optiscaler_update.pas` to download the multi-arch package, extract 64-bit and 32-bit `libvkbasalt.so`, and validate both with `IsValidSharedLibrary`.
- [x] 2.2 Implement opt-in manifest generation in `optiscaler_update.pas` writing `vkBasalt.json` (64-bit) and `vkBasalt.x86.json` (32-bit) with `ENABLE_VKBASALT=1` under `enable_environment`.
- [x] 2.3 Connect `CheckAndInstallVkBasalt` to `TStartupDownloadThread.Execute` in `overlayunit.pas` when `MODULE_VKBASALT` is active in native mode.

## 3. Sanitization, Cleanup, and Uninstallation

- [x] 3.1 Update `SanitizeImplicitVulkanLayers` in `optiscaler_update.pas` to inspect vkBasalt user manifests and clean up any orphaned or corrupted files during startup.
- [x] 3.2 Update `UninstallUserModule(MODULE_VKBASALT)` in `optiscaler_update.pas` to purge `vkBasalt.x86.json` and 32-bit user library paths alongside 64-bit files.

## 4. Testing and Validation

- [x] 4.1 Add automated test cases in `tests/logic/logic_test_cases.pas` verifying vkBasalt manifest generation, opt-in environment structure, and sanitization logic.
- [x] 4.2 Compile and run test suite (`./tests/logic/logic_tests`) verifying all test assertions pass cleanly.
