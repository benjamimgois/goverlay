# Proposal

## Why

`vkBasalt` is largely unmaintained: its ReShade FX compiler is frozen on 4.x, hotkeys are X11-only, it lacks live config reload and OpenGL support, and missing shaders crash the game. `vkPost` (`KowabungaOfficial/vkPost`, currently v0.8.0) is an actively maintained successor offering ReShade FX 6.9.1, native Wayland and combo hotkeys, live reload, OpenGL support (`libvkpost-gl.so`), new built-in effects (`color`, `deband`, extended HDR/anti-halo CAS, SMAA depth edge detection), presets, before/after split view, PNG screenshots, on-screen messages (OSD), and per-game bypass.

Replacing `vkBasalt` outright today would break Flatpak/Flathub users (no Flathub extension yet), `aarch64` builds, MangoHud's `vkbasalt` indicator, and existing `ENABLE_VKBASALT=1` launch options. Adding `vkPost` side-by-side gives users all new capabilities immediately with zero regression.

## What Changes

- Add `vkPost` as a 4th Post Processing method (`None | ReShade | vkBasalt | vkPost`) in the unified Method selector using the official `vkPostLogo.svg` icon and subtitle `Vulkan / OpenGL / Proton`.
- Add a dedicated `vkpost_tab.pas` UI exposing all `vkPost` features: hotkeys/combos/hold/split/screenshots, OSD and bypass rules, extended built-in effects (`cas` up to 3.0 + anti-halo/luma-only/denoise, `dls`, `fxaa`, `smaa` with depth capture, `deband`, `color`, `lut`), ReShade FX shader integration, effect pipeline ordering, and `[section]` presets.
- Add `TVkPostSettings` configuration serialization/round-trip (`~/.config/vkPost/vkPost.conf` globally, per-game via `VKPOST_CONFIG_FILE`).
- Add automated multi-arch (`x86_64`/`i386`) + OpenGL (`libvkpost-gl.so`) user-space runtime provisioning, update checks, opt-in implicit Vulkan layer manifests (`vkPost.x86_64.json`, `vkPost.x86.json`), startup sanitization, Home tab status row, Component Setup entry, and full uninstall.
- Add `GOVERLAY_VKPOST=0/1` to `bgmod` (mutually exclusive with `GOVERLAY_RESHADE` and `GOVERLAY_VKBASALT`), exporting `ENABLE_VKPOST=1` and `VKPOST_CONFIG_FILE` universally and automatically injecting `libvkpost-gl.so` via `LD_PRELOAD` for native Linux games outside Flatpak.
- Gate PasCube preview activation on `rmVkPost` and leverage `reloadOnConfigChange = True` for live preview updates.
- Add `KowabungaOfficial – vkPost` credit with clickable repository link in the About dialog.

## Non-goals

- Removing, deprecating, or replacing `vkBasalt`.
- Packaging or submitting a Flathub extension for `vkPost` inside Goverlay.
- Modifying MangoHud upstream to recognize `ENABLE_VKPOST=1`.

## Capabilities

### New Capabilities
- `vkpost-post-processing`: Multi-arch + OpenGL `vkPost` runtime provisioning, manifest management, full configuration serialization, `bgmod` launching with automatic native OpenGL injection, and PasCube preview gating with live reload.

### Modified Capabilities
- `reshade-post-processing`: Expands the Post Processing Method selector to 4 columns (`None`, `ReShade`, `vkBasalt`, `vkPost`), updates contextual notice and Software Status card, isolates PasCube `vkBasalt` gating from `vkPost`, and adds `vkPost` platform description in Component Setup.

## Impact

- UI & Navigation: `reshade_tab.pas`, new `vkpost_tab.pas`, `overlayunit.pas`, `sidebar_nav.pas`, `home_tab.pas`, `aboutunit.pas`, `aboutunit.lfm`, embedded `vkPostLogo` asset.
- Config & Backend: `overlay_config.pas`, `overlay_utils.pas`, `constants.pas`, `optiscaler_update.pas`, `goverlay_system.pas`.
- Runtime & Preview: `bgmod.lpr`, `pascube_src/src/UnitPasCubeScreen.pas`, `floating_dock.pas`.
- Tests: `tests/logic/logic_test_cases.pas`, `tests/gui/gui_test_cases.pas`.
