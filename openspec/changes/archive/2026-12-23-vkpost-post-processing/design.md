# Design

## Context

See `proposal.md` for motivation. Currently, Post Processing in Goverlay is hosted in `reshade_tab.pas` with a 3-column `Method` card (`rmNone`, `rmReshade`, `rmVkBasalt`), sharing `bgmod.conf` flags (`GOVERLAY_RESHADE`, `GOVERLAY_VKBASALT`), centralized ReShade shader collections (`~/.local/share/goverlay/reshade/shaders/`), user-space multi-arch Vulkan layer auto-installation in `optiscaler_update.pas`, and PasCube preview gating in `pascube_src/src/UnitPasCubeScreen.pas`.

## Goals / Non-Goals

- **Goals**:
  - Integrate `vkPost` side-by-side (`rmVkPost`) with zero regression to `vkBasalt`, `ReShade`, Flatpak, or `aarch64`.
  - Expose all `vkPost` v0.8.0 capabilities cleanly without bloating `reshade_tab.pas`.
  - Provide automatic user-space provisioning for both Vulkan (`x86_64`/`i386`) and OpenGL (`libvkpost-gl.so`) on native Linux.
  - Enable native OpenGL games automatically via `bgmod` without requiring users to manually set `LD_PRELOAD`.
- **Non-Goals**:
  - Removing `vkBasalt` code paths or specs.
  - Building `vkPost` from source at Goverlay runtime.

## Decisions

### 1. Side-by-side Method Selector (Option B) with Official Logo
- **Decision**: Expand `TReshadeMethod` in `reshade_tab.pas` to `(rmNone, rmReshade, rmVkBasalt, rmVkPost)` with 4 symmetric columns in `FMethodCard` (`Left = 4`, `Width = ClientWidth - 8`). Rasterize/embed `misc/vkPostLogo.svg` from `KowabungaOfficial/vkPost` as PNG following the existing ReShade logo pattern, with subtitle `Vulkan / OpenGL / Proton`.
- **Rationale**: Keeps `vkBasalt` intact for Flatpak/ARM64/legacy users while making `vkPost` immediately discoverable and distinct.
- **Alternative considered**: Nesting an engine toggle inside `vkBasalt` (Option C) — rejected because `vkPost` exposes many distinct features (OpenGL, OSD, split view, screenshots, presets, `color`, `deband`, extended CAS/SMAA depth).

### 2. Dedicated `vkpost_tab.pas` Helper Unit
- **Decision**: Create `TVkPostTabHelper` in `vkpost_tab.pas` to construct and manage all `vkPost` cards when `rmVkPost` is active:
  - **Hotkeys & Behavior**: `toggleKey` (combos like `Control_L+F12`, X11 & native Wayland), `toggleMode` (`press`/`hold`), `enableOnLaunch`, `reloadOnConfigChange`, `reloadKey`, `splitKey`, `splitPosition` (0.0–1.0), `splitViewOnLaunch`, `screenshotKey`, `screenshotDir`, `screenshotOriginal`.
  - **OSD & Bypass**: `osd` (on/off), `osdPosition` (`top-left`/`top-right`/`bottom-left`/`bottom-right`), `osdDuration`, `osdScale`, `osdOnLaunch`, `bypassApps` (global, `:`-separated), and `bypass` (per-game).
  - **Built-in Effects**:
    - `cas`: `casSharpness` (0.0–3.0), `casAntiHalo` (0.0–1.0), `casLumaOnly`, `casDenoise` (0.0–1.0)
    - `dls`: `dlsSharpness` (0.0–1.0), `dlsDenoise` (0.0–1.0)
    - `fxaa`: `fxaaQualitySubpix`, `fxaaQualityEdgeThreshold`, `fxaaQualityEdgeThresholdMin`
    - `smaa`: `smaaEdgeDetection` (`luma`/`color`/`depth`), `smaaThreshold`, `smaaDepthThreshold`, `smaaMaxSearchSteps`, `smaaMaxSearchStepsDiag`, `smaaCornerRounding`, plus `depthCapture` and depth linearization (`depthInputIsUpsideDown`, `depthInputIsReverse`, `depthInputIsLogarithmic`, `depthMultiplier`, `depthLinearizationFarPlane`)
    - `deband`: `debandAvgdiff`, `debandMaxdiff`, `debandMiddiff`, `debandRange`, `debandIterations`
    - `color`: `colorBrightness`, `colorContrast`, `colorGamma`, `colorSaturation`, `colorVibrance`, `colorTemperature`
    - `lut`: `lutFile` (`.cube` / `.png`)
  - **ReShade FX Shaders**: reuse Goverlay's centralized shader collections (`~/.local/share/goverlay/reshade/shaders/`), emitting `:`-separated `reshadeIncludePath` / `reshadeTexturePath` with `**` subfolder support and uniform overrides.
  - **Effect Pipeline & Presets**: ordered pipeline supporting all built-ins (`cas`, `dls`, `fxaa`, `smaa`, `deband`, `color`, `lut`) + ReShade `.fx` effects, plus `[section]` presets, initial `preset`, and `presetKey`.
- **Rationale**: Avoids growing `reshade_tab.pas` (already ~2,480 lines) into an unmaintainable file.

### 3. Config Model & Storage
- **Decision**: Add `TVkPostSettings`, `SaveVkPostConfig`, and `LoadVkPostConfig` in `overlay_config.pas`, and `GetVkPostConfigDir` in `overlay_utils.pas`. Global config lives at `~/.config/vkPost/vkPost.conf`; per-game configs are written inside the game's profile directory and passed via `VKPOST_CONFIG_FILE`.
- **Rationale**: Mirrors `TVkBasaltSettings` conventions and supports `vkPost`'s native live reload (`reloadOnConfigChange = True`).

### 4. Multi-Arch + OpenGL User-Space Auto-Install
- **Decision**: In `optiscaler_update.pas` and `constants.pas`, discover the latest release from `KowabungaOfficial/vkPost` GitHub Releases API (`vkPost-v<ver>-linux.tar.gz`).
  - On native Linux (`x86_64`), extract 64-bit and 32-bit `libvkpost.so` into `~/.local/lib/vkpost/` and `~/.local/lib32/vkpost/`, OpenGL `libvkpost-gl.so` into `~/.local/lib/vkpost-gl/$LIB/`, and the `vkpost` launcher into `~/.local/bin/vkpost`.
  - Validate ELF headers before writing opt-in implicit Vulkan layer manifests (`vkPost.x86_64.json`, `vkPost.x86.json` with `ENABLE_VKPOST=1` / `DISABLE_VKPOST=1`) in `$XDG_DATA_HOME/vulkan/implicit_layer.d/`.
  - On Flatpak, skip host user-space download and detect `/usr/lib/extensions/vulkan/vkPost` or `/app/lib/extensions/vulkan/vkPost`.
  - Add startup sanitization, version/update check, Home tab status row, Component Setup module entry, and full uninstall.

### 5. `bgmod` Launch Behavior (`GOVERLAY_VKPOST`)
- **Decision**: Add mutually exclusive `GOVERLAY_VKPOST=0/1` alongside `GOVERLAY_RESHADE` and `GOVERLAY_VKBASALT` in `bgmod.lpr` and `sidebar_nav.pas`. When `GOVERLAY_VKPOST=1`:
  - Always export `ENABLE_VKPOST=1` and `VKPOST_CONFIG_FILE=<path>`, and explicitly disable `vkBasalt` (`ENABLE_VKBASALT=0`, `DISABLE_VKBASALT=1`).
  - On native Linux games outside Flatpak: automatically prepend `libvkpost-gl.so` (using `$LIB` or detected 64/32-bit path) to `LD_PRELOAD` so OpenGL games work automatically (safe for native Vulkan and Zink because `vkpost-gl` detects Zink and avoids double-application).
  - On Windows/Proton games (DXVK/VKD3D-Proton) and Flatpak environments: export `ENABLE_VKPOST=1` and `VKPOST_CONFIG_FILE` only (no `LD_PRELOAD`).
- **Rationale**: Matches user requirement for zero-configuration OpenGL support on native Linux while avoiding `LD_PRELOAD` interference inside Wine/Proton or Flatpak sandboxes.

### 6. PasCube Preview Gating & Live Reload
- **Decision**: In `pascube_src/src/UnitPasCubeScreen.pas`, `floating_dock.pas`, and `overlayunit.pas`, export `ENABLE_VKPOST=1` + `VKPOST_CONFIG_FILE` only when Post Processing is toggled ON and `rmVkPost` is selected; otherwise export `ENABLE_VKPOST=0 DISABLE_VKPOST=1`. Because `reloadOnConfigChange = True`, editing controls updates the preview live without restarting PasCube.

### 7. Credits
- **Decision**: Add `KowabungaOfficial – vkPost` with clickable GitHub URL in `aboutunit.pas` and `aboutunit.lfm`.

## Risks / Trade-offs

- **[Upstream maturity / single maintainer]** → Keeping `vkBasalt` side-by-side protects users if `vkPost` introduces regressions or pauses maintenance.
- **[No Flathub extension or `aarch64` builds yet]** → Flatpak and `aarch64` gracefully fall back to detecting system/extension installs and leave `vkBasalt` fully functional.
- **[`LD_PRELOAD` of `libvkpost-gl.so` on native Linux]** → Scoped strictly to native non-Flatpak games when `GOVERLAY_VKPOST=1`; skipped for Proton/Wine and Flatpak.
- **[Release tarball naming drift]** → Auto-installer resolves the latest release dynamically via GitHub API and validates extracted ELF binaries before registering manifests.
