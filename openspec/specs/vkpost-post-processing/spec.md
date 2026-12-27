# vkpost-post-processing Specification

## Purpose

Provides automated multi-arch and OpenGL runtime provisioning, opt-in Vulkan layer management, full configuration serialization, `bgmod` launching with automatic native OpenGL injection, and PasCube live-reload preview for `vkPost`.

## Requirements

### Requirement: Automated Multi-Arch and OpenGL vkPost Runtime Provisioning
Goverlay SHALL verify `vkPost` runtime availability during startup on Linux (`x86_64` and `aarch64`). When missing, it SHALL download the matching `KowabungaOfficial/vkPost` tarball, extract it, execute its bundled `install.sh` (which installs `libvkpost.so`, `libvkpost-gl.so` with distribution-accurate `$LIB`, `~/.local/bin/vkpost`, and the arch-specific layer manifest), validate the installed binary and manifest, and record the version tag in `~/.local/lib/vkpost/version.txt`.

#### Scenario: Native startup when vkPost is missing
- **WHEN** Goverlay starts on native `x86_64` Linux with `vkPost` enabled and user-space binaries are absent
- **THEN** Goverlay downloads the latest `x86_64` release tarball (`-linux.tar.gz` / `SteamDeck-Linux.tar.gz`), extracts it, runs `bash <extracted>/install.sh`, validates `~/.local/lib/vkpost/libvkpost.so` and `vkPost.x86_64.json`, writes `version.txt`, and reports progress.

#### Scenario: Native aarch64 startup when vkPost is missing
- **WHEN** Goverlay starts on native `aarch64` Linux with `vkPost` enabled and user-space binaries are absent
- **THEN** Goverlay downloads the latest `vkPost-*-Linux-ARM64.tar.gz` release tarball, extracts it, runs `bash <extracted>/install.sh`, validates `~/.local/lib/vkpost/libvkpost.so` and `vkPost.aarch64.json`, writes `version.txt`, and reports progress.

#### Scenario: Startup in Flatpak environment
- **WHEN** Goverlay runs inside a Flatpak container
- **THEN** Goverlay skips downloading host user-space binaries and checks `/usr/lib/extensions/vulkan/vkPost` and `/app/lib/extensions/vulkan/vkPost` instead.

#### Scenario: Download failure or invalid ELF payload
- **WHEN** the download fails, `install.sh` exits non-zero, or the resulting `libvkpost.so` fails ELF validation
- **THEN** Goverlay logs an error, cleans up temporary extraction files, does not write `version.txt`, and returns failure.

### Requirement: vkPost Update Checking and Complete User-Space Uninstallation
Goverlay SHALL query the latest `KowabungaOfficial/vkPost` release tag for update notifications, detect system-wide `vkPost` libraries across `x86_64` and `aarch64` paths (including `/usr/lib/aarch64-linux-gnu/libvkpost.so`), display `vkPost` status on the Home tab, and remove all user-space binaries, manifests, and launcher files when uninstalled while preserving shared shaders if `ReShade` or `vkBasalt` remains enabled.

#### Scenario: System-wide aarch64 vkPost installation detected
- **WHEN** `/usr/lib/aarch64-linux-gnu/libvkpost.so` exists on the system
- **THEN** Goverlay recognizes `vkPost` as system-installed and skips downloading a duplicate user-space copy.

#### Scenario: User uninstalls vkPost module
- **WHEN** the user deselects or uninstalls `vkPost` in Component Setup
- **THEN** Goverlay removes `vkPost.x86_64.json`, `vkPost.x86.json`, `vkPost.aarch64.json`, `~/.local/lib/vkpost/`, `~/.local/lib32/vkpost/`, `~/.local/lib/vkpost-gl/`, and `~/.local/bin/vkpost`.

#### Scenario: Shared shaders preserved when ReShade or vkBasalt remains enabled
- **WHEN** the user uninstalls `vkPost` while `ReShade` or `vkBasalt` is still enabled
- **THEN** `~/.local/share/goverlay/reshade/shaders/` is preserved intact on disk.

### Requirement: Opt-In vkPost Layer Manifest Registration and Sanitization
Goverlay SHALL write `vkPost.x86_64.json` and `vkPost.x86.json` in `$XDG_DATA_HOME/vulkan/implicit_layer.d/` only for validated binaries, declaring `ENABLE_VKPOST=1` and `DISABLE_VKPOST=1`. Startup sanitization SHALL purge orphaned or invalid `vkPost` manifests.

#### Scenario: Valid dual-arch binaries installed
- **WHEN** both 64-bit and 32-bit `libvkpost.so` binaries pass ELF validation
- **THEN** Goverlay generates `vkPost.x86_64.json` and `vkPost.x86.json` pointing to their respective paths with opt-in `ENABLE_VKPOST=1` environment gating.

#### Scenario: Orphaned vkPost manifest detected on startup
- **WHEN** a user-space `vkPost` manifest references a missing or corrupt `.so` file
- **THEN** Goverlay deletes the orphaned manifest during startup verification.

### Requirement: vkPost Built-In Effects and Extended Parameter Serialization
`SaveVkPostConfig` and `LoadVkPostConfig` SHALL round-trip all `vkPost 0.9.1` built-in effects (`cas`, `rcas`, `dls`, `fxaa`, `smaa`, `deband`, `color`, `grain`, `vignette`, and `lut`) plus pipeline ordering. Built-in classification SHALL recognize all of these plus `none`, and `SaveVkPostConfig` SHALL create a one-time `<CfgPath>.bak` backup before overwriting a non-Goverlay `vkPost.conf`.

#### Scenario: Saving extended CAS, Color, Deband, and SMAA depth settings
- **WHEN** the user configures `cas`, `color`, `deband`, and `smaaEdgeDetection = depth` with depth capture enabled
- **THEN** `vkPost.conf` persists all corresponding keys and values accurately and `LoadVkPostConfig` restores them identically.

#### Scenario: One-time backup of a user-authored vkPost.conf
- **WHEN** `SaveVkPostConfig` saves to an existing `vkPost.conf` that does not contain the `File Generated by Goverlay` header and `<CfgPath>.bak` does not yet exist
- **THEN** Goverlay copies the original file to `<CfgPath>.bak` before writing the new config, and subsequent saves do not overwrite `<CfgPath>.bak`.

#### Scenario: Saving RCAS, Film Grain, and Vignette built-in settings
- **WHEN** the user enables `rcas`, `grain`, and `vignette` with custom values (`rcasSharpness`, `rcasDenoise`, `grainIntensity`, `grainSize`, `grainColored`, `vignetteStrength`, `vignetteRadius`, `vignetteSoftness`)
- **THEN** `vkPost.conf` writes all three effects in `effects` and all eight parameter keys accurately, and `LoadVkPostConfig` restores them identically.

### Requirement: vkPost ReShade FX Paths and Uniform Overrides
Goverlay SHALL emit `:`-separated `reshadeIncludePath` and `reshadeTexturePath` entries, optional `reshadeDefines`, and uniform overrides. Goverlay-managed `.fx` shaders SHALL use `fx_<BaseName>` keys and support `Technique@File.fx` targeting; `.ini` ReShade presets SHALL be accepted and preserved as effect definitions alongside custom `.fx` entries.

#### Scenario: Saving ReShade FX shaders for vkPost
- **WHEN** the user enables ReShade `.fx` shaders and uniform overrides in the `vkPost` tab
- **THEN** `vkPost.conf` includes the shader entries in `effects`, `:`-separated search paths, and the uniform key/value pairs.

#### Scenario: Saving a ReShade shader with an identically named uniform
- **WHEN** the user enables `Vibrance.fx` and sets its uniform `Vibrance = 0.40`
- **THEN** `vkPost.conf` writes `fx_Vibrance` in `effects`, `fx_Vibrance = ".../Vibrance.fx"`, and `Vibrance = 0.40` without overwriting the shader definition.

#### Scenario: Saving ReShade shaders whose filenames match built-in effects
- **WHEN** the user enables `CAS.fx`, `FXAA.fx`, `SMAA.fx`, `Deband.fx`, or `LUT.fx`
- **THEN** `vkPost.conf` writes `fx_CAS`, `fx_FXAA`, `fx_SMAA`, `fx_Deband`, or `fx_LUT` in both `effects` and the shader definitions instead of dropping them.

#### Scenario: Preserving custom user .fx definitions across load and save
- **WHEN** `vkPost.conf` contains a custom shader entry such as `sharp = "/custom/LumaSharpen.fx"` that is not inside Goverlay's shader directory
- **THEN** loading and saving in the `vkPost` tab preserves `sharp = "/custom/LumaSharpen.fx"` alongside its pipeline entry.

#### Scenario: Saving reshadeDefines, ReShade .ini presets, and Technique@File.fx entries
- **WHEN** the user configures `reshadeDefines`, adds a `ReShadePreset.ini` effect, and selects a specific technique for a multi-technique `.fx` shader
- **THEN** `vkPost.conf` writes `reshadeDefines`, the `.ini` preset definition and pipeline key, and `Technique@<FullPath>` for that shader, and `LoadVkPostConfig` restores them cleanly.

### Requirement: vkPost Hotkeys, OSD, Bypass, Screenshots, Split View, and Presets
Goverlay SHALL expose and serialize `toggleKey`, `toggleMode`, `enableOnLaunch`, `reloadOnConfigChange`, `reloadKey`, `splitKey`, `splitPosition`, `splitViewOnLaunch`, `screenshotKey`, `screenshotDir`, `screenshotOriginal`, `remoteControl`, `shaderCache`, `osd` options (including `showTimings` and `timingsKey`), `bypassApps`/`bypass`, and `[section]` presets with `preset`/`presetKey`.

#### Scenario: Saving hotkeys, OSD, and presets
- **WHEN** the user sets a combo `toggleKey`, `toggleMode = hold`, `splitKey`, `osdPosition`, `bypassApps`, and two `[section]` presets with `presetKey`
- **THEN** `vkPost.conf` writes every key and preset section in valid `vkPost` syntax and reloads them cleanly.

#### Scenario: Saving GPU timings, remoteControl, and shaderCache options
- **WHEN** the user toggles `showTimings = on`, binds `timingsKey = Control_L+F11`, and sets `remoteControl = off` and `shaderCache = off`
- **THEN** `vkPost.conf` persists `showTimings = on`, `timingsKey = Control_L+F11`, `remoteControl = off`, and `shaderCache = off`, and `LoadVkPostConfig` restores all four values.

### Requirement: Native and Proton Game Launching via bgmod
When `GOVERLAY_VKPOST=1` is set in `bgmod.conf`, `bgmod` SHALL export `ENABLE_VKPOST=1`, `VKPOST_CONFIG_FILE`, and disable `vkBasalt`. For native Linux games outside Flatpak, `bgmod` SHALL prepend `libvkpost-gl.so` to `LD_PRELOAD`, checking user-space and system-wide paths including `.deb` multiarch (`/usr/lib/x86_64-linux-gnu/`) and `aarch64` directories. For Proton/Wine games and Flatpak environments, it SHALL omit `LD_PRELOAD`.

#### Scenario: Launching a native Linux game with vkPost enabled
- **WHEN** a native Linux game launches via `bgmod` outside Flatpak with `GOVERLAY_VKPOST=1`
- **THEN** `bgmod` exports `ENABLE_VKPOST=1`, `VKPOST_CONFIG_FILE=<path>`, `DISABLE_VKBASALT=1`, and prepends `libvkpost-gl.so` to `LD_PRELOAD`.

#### Scenario: Launching a native Linux game with Debian/Ubuntu or ARM64 system libvkpost-gl.so
- **WHEN** a native Linux game launches via `bgmod` with `GOVERLAY_VKPOST=1` and `libvkpost-gl.so` is installed at `/usr/lib/x86_64-linux-gnu/libvkpost-gl.so` or `/usr/lib/aarch64-linux-gnu/libvkpost-gl.so`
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

### Requirement: vkPost Three-Sub-Tab Layout and Persistent Effect Pipeline
The `vkPost` tab SHALL organize controls into exactly three sub-tabs (`Built-in Effects`, `ReShade FX`, and `Hotkeys, OSD & Bypass`), omitting any raw-text `Presets` editor tab while silently preserving existing `[section]` preset blocks in `vkPost.conf`. A persistent horizontal `Effect Pipeline` bar SHALL remain visible below the sub-tabs with two-way live sync to all built-in and `.fx` toggles.

#### Scenario: Switching between vkPost sub-tabs keeps Effect Pipeline visible
- **WHEN** the user navigates between `Built-in Effects`, `ReShade FX`, and `Hotkeys, OSD & Bypass`
- **THEN** the horizontal `Effect Pipeline` bar remains visible below the sub-tabs with reorderable chips (`←`, `→`, `✕`) and a `Sync` button.

#### Scenario: Two-way sync between toggles and Effect Pipeline chips
- **WHEN** the user toggles a built-in effect or `.fx` shader on or clicks `✕` on a pipeline chip
- **THEN** the pipeline bar updates immediately and removing a chip disables its corresponding toggle.

#### Scenario: Existing preset sections are preserved without a Presets tab
- **WHEN** `vkPost.conf` contains `[section]` preset blocks and the user edits controls in the redesigned UI
- **THEN** those `[section]` blocks are preserved intact on save without exposing a raw preset text editor tab.

### Requirement: vkPost Built-In Effects Sliders and Progressive Disclosure
The `Built-in Effects` sub-tab SHALL group all 11 built-in rows under 4 lightweight category headers (`Sharpening`, `Anti-Aliasing`, `Color & Tone`, `Film & Engine`) without filter pills. Disabled rows SHALL collapse to a compact row showing only the toggle, name, and a 1-line description; enabled rows SHALL auto-expand with a `3px` category-colored left accent stripe, revealing their primary controls, `Advanced ▾` drawer, or `Color Grading` slider grid.

#### Scenario: Expanding Advanced drawer for CAS or SMAA
- **WHEN** the user clicks `Advanced ▾` on `CAS` or `SMAA`
- **THEN** secondary parameters (`Anti-Halo`, `Denoise`, `Luma Only`, or `Depth Threshold`, `Max Search Steps`, `Diag Steps`, `Corner Rounding`) expand inline without clipping.

#### Scenario: Color Grading displays readable full-name sliders
- **WHEN** the user enables `Color Grading` and views its expanded grid
- **THEN** all six controls display full names (`Brightness`, `Contrast`, `Gamma`, `Saturation`, `Vibrance`, `Temperature`) as sliders with no label/slider overlap.

#### Scenario: Configuring RCAS, Film Grain, and Vignette controls
- **WHEN** the user toggles `RCAS`, `Film Grain`, or `Vignette` on in `Built-in Effects` and adjusts their sliders or switches
- **THEN** each effect appears in the `Effect Pipeline` bar with two-way sync and `vkPost.conf` updates immediately with the chosen parameters.

#### Scenario: Disabled effects collapse cleanly and active effects expand with category accent
- **WHEN** a built-in effect toggle (including `Color Grading`, `RCAS`, `Film Grain`, or `Vignette`) is OFF and then switched ON
- **THEN** the row collapses to toggle, name, and 1-line summary when OFF, and expands to reveal its controls with a `3px` category-colored left border when ON.

### Requirement: vkPost ReShade FX Toggles and Dynamic Uniform Controls
The `ReShade FX` sub-tab SHALL place `Include Path`, `Texture Path`, and `Defines` inside a collapsible `Paths & Defines ▾` bar (collapsed by default), use a 2-line left header (`Available .fx Shaders` with `+ Preset (.ini)` on line 1 and full-width filter below), and prevent long shader names from colliding with `↻ Reset`. Selecting a shader SHALL parse its uniforms and techniques with dynamic controls, `Reset`, and live auto-save.

#### Scenario: Selecting a shader with editable uniforms
- **WHEN** the user clicks a shader such as `Deband.fx` or `Vibrance.fx` in the `.fx` list
- **THEN** the right pane parses its `uniform` declarations and renders matching native slider, toggle, combo, or R/G/B controls using `ui_label` and `ui_tooltip` metadata.

#### Scenario: Resetting shader uniforms restores defaults
- **WHEN** the user clicks `Reset` in the `Shader Settings` pane
- **THEN** all displayed uniform controls revert to their declared default values and `vkPost.conf` updates automatically.

#### Scenario: Picking a technique for a multi-technique shader
- **WHEN** the user selects a `.fx` file that declares multiple non-hidden techniques
- **THEN** the right pane displays a `Technique` dropdown populated with those techniques and persists `Technique@<FullPath>` when a non-default technique is chosen.

#### Scenario: Toggling Paths & Defines drawer
- **WHEN** the user opens the `ReShade FX` tab and clicks `Paths & Defines ▾`
- **THEN** the drawer starts collapsed to maximize shader list height and expands inline to reveal `Include Path`, `Texture Path`, and `Defines`.

### Requirement: vkPost Theme Token Alignment and Mnemonic Escaping
All `vkpost_tab.pas` controls—including all 11 built-in rows (`0..10`) and the `Hotkeys & Behavior` 2×2 toggle grid—SHALL use `themeunit.pas` styling tokens, re-theme dynamically on Dark/Light switch, use `UI_FONT_FAMILY` in pipeline chips, and escape literal `&` characters as `&&` or set `ShowAccelChar := False`.

#### Scenario: Switching between Dark and Light themes
- **WHEN** the user toggles Goverlay's theme between Dark and Light while the `vkPost` tab is active
- **THEN** all 11 built-in rows (including `Vignette`, `Color LUT`, and `Depth Capture`), cards, inputs, sliders, buttons, sub-tabs, and pipeline chips update consistently without stale colors or clipped text.

#### Scenario: No accidental Qt6 mnemonic underlines
- **WHEN** card titles and subtitles containing `&` render under Qt6
- **THEN** labels display `&` literally (e.g. `Hotkeys & Behavior`, `OSD & Bypass`, `Native & Proton`) instead of underscores.

### Requirement: Automatic Shared ReShade Shader Provisioning for vkPost
When `vkPost` is enabled (even when `ReShade` and `vkBasalt` are disabled), Goverlay SHALL automatically provision all five shared ReShade shader packs into `~/.local/share/goverlay/reshade/shaders/` during startup and component setup so the `vkPost` `ReShade FX` tab is populated immediately.

#### Scenario: Startup with only vkPost enabled and shaders missing
- **WHEN** Goverlay starts with `vkPost` enabled, `ReShade` and `vkBasalt` disabled, and the shared shader packs are missing
- **THEN** Goverlay downloads and extracts all five shared ReShade shader packs into `~/.local/share/goverlay/reshade/shaders/`.
