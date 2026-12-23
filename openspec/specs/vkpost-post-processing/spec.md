# vkpost-post-processing Specification

## Purpose

Provides automated multi-arch and OpenGL runtime provisioning, opt-in Vulkan layer management, full configuration serialization, `bgmod` launching with automatic native OpenGL injection, and PasCube live-reload preview for `vkPost`.

## Requirements

### Requirement: Automated Multi-Arch and OpenGL vkPost Runtime Provisioning
Goverlay SHALL verify `vkPost` runtime availability during startup when enabled on native Linux (`x86_64`). When missing, it SHALL download the latest `vkPost-v<ver>-linux.tar.gz` release from `KowabungaOfficial/vkPost`, extract 64-bit/32-bit `libvkpost.so`, `libvkpost-gl.so`, and the `vkpost` launcher into user-space paths, and validate each ELF binary before activation.

#### Scenario: Native startup when vkPost is missing
- **WHEN** Goverlay starts on native `x86_64` Linux with `vkPost` enabled and user-space binaries are absent
- **THEN** Goverlay downloads the latest release tarball, extracts `libvkpost.so` (`~/.local/lib/vkpost/` and `~/.local/lib32/vkpost/`), `libvkpost-gl.so` (`~/.local/lib/vkpost-gl/$LIB/`), and `vkpost` (`~/.local/bin/vkpost`), validates ELF integrity, and reports progress.

#### Scenario: Startup in Flatpak environment
- **WHEN** Goverlay runs inside a Flatpak container
- **THEN** Goverlay skips downloading host user-space binaries and checks `/usr/lib/extensions/vulkan/vkPost` and `/app/lib/extensions/vulkan/vkPost` instead.

#### Scenario: Download failure or invalid ELF payload
- **WHEN** the download fails or any extracted shared library fails ELF validation
- **THEN** Goverlay logs an error, removes partial or invalid artifacts, and aborts manifest creation.

### Requirement: vkPost Update Checking and Complete User-Space Uninstallation
Goverlay SHALL query the latest `KowabungaOfficial/vkPost` release tag for update notifications, display `vkPost` status on the Home tab, and remove all user-space binaries, manifests, and launcher files when uninstalled.

#### Scenario: User uninstalls vkPost module
- **WHEN** the user deselects or uninstalls `vkPost` in Component Setup
- **THEN** Goverlay removes `vkPost.x86_64.json`, `vkPost.x86.json`, `~/.local/lib/vkpost/`, `~/.local/lib32/vkpost/`, `~/.local/lib/vkpost-gl/`, and `~/.local/bin/vkpost`.

### Requirement: Opt-In vkPost Layer Manifest Registration and Sanitization
Goverlay SHALL write `vkPost.x86_64.json` and `vkPost.x86.json` in `$XDG_DATA_HOME/vulkan/implicit_layer.d/` only for validated binaries, declaring `ENABLE_VKPOST=1` and `DISABLE_VKPOST=1`. Startup sanitization SHALL purge orphaned or invalid `vkPost` manifests.

#### Scenario: Valid dual-arch binaries installed
- **WHEN** both 64-bit and 32-bit `libvkpost.so` binaries pass ELF validation
- **THEN** Goverlay generates `vkPost.x86_64.json` and `vkPost.x86.json` pointing to their respective paths with opt-in `ENABLE_VKPOST=1` environment gating.

#### Scenario: Orphaned vkPost manifest detected on startup
- **WHEN** a user-space `vkPost` manifest references a missing or corrupt `.so` file
- **THEN** Goverlay deletes the orphaned manifest during startup verification.

### Requirement: vkPost Built-In Effects and Extended Parameter Serialization
`SaveVkPostConfig` and `LoadVkPostConfig` SHALL round-trip all `vkPost` built-in effects (`cas` up to 3.0 with `casAntiHalo`, `casLumaOnly`, `casDenoise`; `dls` with `dlsDenoise`; `fxaa`; `smaa` with `luma`/`color`/`depth` and depth capture/linearization keys; `deband`; `color`; and `lut`) plus pipeline ordering.

#### Scenario: Saving extended CAS, Color, Deband, and SMAA depth settings
- **WHEN** the user configures `cas`, `color`, `deband`, and `smaaEdgeDetection = depth` with depth capture enabled
- **THEN** `vkPost.conf` persists all corresponding keys and values accurately and `LoadVkPostConfig` restores them identically.

### Requirement: vkPost ReShade FX Paths and Uniform Overrides
When writing `vkPost.conf`, Goverlay SHALL emit `:`-separated `reshadeIncludePath` and `reshadeTexturePath` entries referencing centralized shader collections (supporting `**` recursive globs) along with configured ReShade FX uniform overrides.

#### Scenario: Saving ReShade FX shaders for vkPost
- **WHEN** the user enables ReShade `.fx` shaders and uniform overrides in the `vkPost` tab
- **THEN** `vkPost.conf` includes the shader entries in `effects`, `:`-separated search paths, and the uniform key/value pairs.

### Requirement: vkPost Hotkeys, OSD, Bypass, Screenshots, Split View, and Presets
Goverlay SHALL expose and serialize `vkPost` behavior controls: `toggleKey` (combos, X11/Wayland), `toggleMode` (`press`/`hold`), `enableOnLaunch`, `reloadOnConfigChange`, `reloadKey`, `splitKey`, `splitPosition`, `splitViewOnLaunch`, `screenshotKey`, `screenshotDir`, `screenshotOriginal`, `osd` options, `bypassApps`/`bypass`, and `[section]` presets with `preset` and `presetKey`.

#### Scenario: Saving hotkeys, OSD, and presets
- **WHEN** the user sets a combo `toggleKey`, `toggleMode = hold`, `splitKey`, `osdPosition`, `bypassApps`, and two `[section]` presets with `presetKey`
- **THEN** `vkPost.conf` writes every key and preset section in valid `vkPost` syntax and reloads them cleanly.

### Requirement: Native and Proton Game Launching via bgmod
When `GOVERLAY_VKPOST=1` is set in `bgmod.conf`, `bgmod` SHALL export `ENABLE_VKPOST=1`, `VKPOST_CONFIG_FILE`, and disable `vkBasalt`. For native Linux games outside Flatpak, `bgmod` SHALL automatically prepend `libvkpost-gl.so` to `LD_PRELOAD`; for Proton/Wine games and Flatpak environments, it SHALL omit `LD_PRELOAD`.

#### Scenario: Launching a native Linux game with vkPost enabled
- **WHEN** a native Linux game launches via `bgmod` outside Flatpak with `GOVERLAY_VKPOST=1`
- **THEN** `bgmod` exports `ENABLE_VKPOST=1`, `VKPOST_CONFIG_FILE=<path>`, `DISABLE_VKBASALT=1`, and prepends `libvkpost-gl.so` to `LD_PRELOAD`.

#### Scenario: Launching a Proton/Windows game with vkPost enabled
- **WHEN** a Windows/Proton game launches via `bgmod` with `GOVERLAY_VKPOST=1`
- **THEN** `bgmod` exports `ENABLE_VKPOST=1`, `VKPOST_CONFIG_FILE=<path>`, and `DISABLE_VKBASALT=1` without modifying `LD_PRELOAD` for `libvkpost-gl.so`.

#### Scenario: Launching inside Flatpak with vkPost enabled
- **WHEN** a game launches via `bgmod` inside a Flatpak environment with `GOVERLAY_VKPOST=1`
- **THEN** `bgmod` exports `ENABLE_VKPOST=1` and `VKPOST_CONFIG_FILE=<path>` without injecting host `libvkpost-gl.so` via `LD_PRELOAD`.

### Requirement: PasCube Preview vkPost Activation Gating and Live Reload
Goverlay SHALL export `ENABLE_VKPOST=1` and `VKPOST_CONFIG_FILE` for PasCube preview only when Post Processing is toggled ON and `vkPost` is the selected method; otherwise it SHALL export `ENABLE_VKPOST=0` and `DISABLE_VKPOST=1`. Config writes SHALL keep `reloadOnConfigChange = True` so PasCube updates live.

#### Scenario: Launching PasCube preview with vkPost selected and enabled
- **WHEN** PasCube preview launches while Post Processing is enabled and `rmVkPost` is selected
- **THEN** the launch environment sets `ENABLE_VKPOST=1`, `VKPOST_CONFIG_FILE=<path>`, `ENABLE_VKBASALT=0`, and `DISABLE_VKBASALT=1`.

#### Scenario: Launching PasCube preview with another method selected
- **WHEN** PasCube preview launches while `rmNone`, `rmReshade`, or `rmVkBasalt` is selected (or Post Processing is off)
- **THEN** the launch environment sets `ENABLE_VKPOST=0` and `DISABLE_VKPOST=1` and omits `ENABLE_VKPOST=1`.
