# Tasks

## 1. Assets and Constants

- [x] 1.1 Download and rasterize `misc/vkPostLogo.svg` from `KowabungaOfficial/vkPost` to PNG and embed it using the existing ReShade logo pattern; verify the embedded asset renders cleanly in the build resources.
- [x] 1.2 Add `vkPost` constants (`DEP_VKPOST`, `DEP_VKPOST_RUNTIME`, `URL_VKPOST_REPO`, `URL_VKPOST_RELEASES_API`) in `constants.pas` and `GetVkPostConfigDir` in `overlay_utils.pas`; verify compilation succeeds.

## 2. Config Model and Persistence

- [x] 2.1 Add `TVkPostSettings`, `SaveVkPostConfig`, and `LoadVkPostConfig` in `overlay_config.pas` covering all built-in effects (`cas` extended, `dls`, `fxaa`, `smaa` + depth capture/linearization, `deband`, `color`, `lut`), ReShade FX paths (`:` and `**`) and uniforms, hotkeys/combos/`toggleMode`/`splitKey`/`screenshotKey`, OSD, `bypassApps`/`bypass`, `reloadOnConfigChange = True`, and `[section]` presets with `presetKey`; verify round-trip serialization with new unit tests in `tests/logic/logic_test_cases.pas`.
- [x] 2.2 Add `vkPost` status/version fields and `MODULE_VKPOST` constant in `configmanager.pas` where needed; verify compilation succeeds.

## 3. Runtime Auto-Install and System Detection

- [x] 3.1 Implement `VkPostSystemLayersPresent`, `IsVkPostInstalled`, `GetVkPostVersion`, `GetVkPostLatestRemoteTag`, `CheckAndInstallVkPost`, and startup manifest sanitization in `optiscaler_update.pas` and `goverlay_system.pas` (extracting 64/32-bit `libvkpost.so`, `libvkpost-gl.so` under `~/.local/lib/vkpost-gl/$LIB/`, and `vkpost` launcher under `~/.local/bin/vkpost`; writing opt-in `vkPost.x86_64.json` and `vkPost.x86.json` with `ENABLE_VKPOST=1`/`DISABLE_VKPOST=1`; skipping download inside Flatpak and checking extension paths); verify ELF validation, manifest creation, and orphan cleanup logic.
- [x] 3.2 Add complete user-space uninstallation for `vkPost` in `UninstallUserModule` / `UninstallAllUserModules`, add `vkPost` row to `home_tab.pas`, and add `vkPost` module entry (`Vulkan, OpenGL & Proton`) in Component Setup; verify uninstall removes all binaries, manifests, and launcher files.

## 4. Post Processing UI (`vkpost_tab.pas` and `reshade_tab.pas`)

- [x] 4.1 Create `vkpost_tab.pas` implementing `TVkPostTabHelper` with full-width cards (`Left = 4`, `Width = ClientWidth - 8`) for Hotkeys & Behavior, OSD & Bypass, Built-in Effects (extended CAS, DLS, FXAA, SMAA + Depth, Deband, Color, LUT), ReShade FX Shaders (reusing centralized shader collections), and Effect Pipeline & Presets; verify clean compilation and reflow on resize.
- [x] 4.2 Update `reshade_tab.pas` to expand `TReshadeMethod` to `(rmNone, rmReshade, rmVkBasalt, rmVkPost)`, lay out 4 symmetric columns in `FMethodCard` with the official `vkPost` logo and `Vulkan / OpenGL / Proton` subtitle, wire `TVkPostTabHelper` visibility and mutual exclusivity of `GOVERLAY_RESHADE`/`GOVERLAY_VKBASALT`/`GOVERLAY_VKPOST`, hide the contextual notice when `vkPost` is selected, and add `vkPost` status/update display to the Software Status card; verify GUI tests in `tests/gui/gui_test_cases.pas` cover all 4 method states and `bgmod.conf` writes.

## 5. `bgmod` and `sidebar_nav` Integration

- [x] 5.1 Update `sidebar_nav.pas` and `overlayunit.pas` to recognize `GOVERLAY_VKPOST=1` as active Post Processing state and wire `rmVkPost` helpers; verify sidebar toggle/status stays synchronized with all 4 methods.
- [x] 5.2 Update `bgmod.lpr` to read `GOVERLAY_VKPOST=0/1`, export `ENABLE_VKPOST=1`, `VKPOST_CONFIG_FILE=<path>`, and `DISABLE_VKBASALT=1` when active, automatically prepend `libvkpost-gl.so` to `LD_PRELOAD` for native Linux games outside Flatpak, and omit `LD_PRELOAD` for Proton/Wine and Flatpak launches; verify all three launch modes via logic/script checks.

## 6. PasCube Preview and Credits

- [x] 6.1 Update `pascube_src/src/UnitPasCubeScreen.pas` and `floating_dock.pas` to gate `ENABLE_VKPOST=1` + `VKPOST_CONFIG_FILE` on Post Processing toggle ON and `rmVkPost` active (otherwise `ENABLE_VKPOST=0 DISABLE_VKPOST=1`), keeping `vkBasalt` disabled when `vkPost` is active; verify live reload updates PasCube preview when editing `vkPost.conf` sliders.
- [x] 6.2 Add `KowabungaOfficial – vkPost` with clickable URL (`https://github.com/KowabungaOfficial/vkPost`) to `aboutunit.pas` and `aboutunit.lfm`; verify compilation and About dialog display.

## 7. Integration Verification

- [x] 7.1 Build Goverlay and `bgmod`, and run the logic and GUI test suites covering `vkPost` config round-trip, 4-column Method selector, mutually exclusive `bgmod.conf` flags, and PasCube gating; verify all checks pass.
