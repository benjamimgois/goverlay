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
The `Built-in Effects` sub-tab SHALL use `TToggleSwitch` toggles and `TTrackBar` sliders with cyan accent readouts for primary parameters (`CAS`, `DLS`, `FXAA`, `SMAA`, `Deband`, `Color Grading`, `Color LUT`, `Depth Capture`), hiding secondary parameters inside collapsible `Advanced ▾` drawers.

#### Scenario: Expanding Advanced drawer for CAS or SMAA
- **WHEN** the user clicks `Advanced ▾` on `CAS` or `SMAA`
- **THEN** secondary parameters (`Anti-Halo`, `Denoise`, `Luma Only`, or `Depth Threshold`, `Max Search Steps`, `Diag Steps`, `Corner Rounding`) expand inline without clipping.

#### Scenario: Color Grading displays readable full-name sliders
- **WHEN** the user views the `Color Grading` section
- **THEN** all six controls display full names (`Brightness`, `Contrast`, `Gamma`, `Saturation`, `Vibrance`, `Temperature`) as sliders rather than abbreviated spinboxes.

### Requirement: vkPost ReShade FX Toggles and Dynamic Uniform Controls
The `ReShade FX` sub-tab SHALL list available `.fx` shaders with `TToggleSwitch` toggles, a live text filter, and an active count badge. Selecting a shader SHALL parse its `uniform` metadata and dynamically render `TTrackBar` sliders (`float`/`int`), `TToggleSwitch` (`bool`), `TComboBox` (`combo`), or 3-channel R/G/B sliders (`float3`) with a `Reset` button and live auto-save.

#### Scenario: Selecting a shader with editable uniforms
- **WHEN** the user clicks a shader such as `Deband.fx` or `Vibrance.fx` in the `.fx` list
- **THEN** the right pane parses its `uniform` declarations and renders matching native slider, toggle, combo, or R/G/B controls using `ui_label` and `ui_tooltip` metadata.

#### Scenario: Resetting shader uniforms restores defaults
- **WHEN** the user clicks `Reset` in the `Shader Settings` pane
- **THEN** all displayed uniform controls revert to their declared default values and `vkPost.conf` updates automatically.

### Requirement: vkPost Theme Token Alignment and Mnemonic Escaping
All `vkpost_tab.pas` cards, inputs, combos, buttons, scrollbars, and sub-tabs SHALL use `themeunit.pas` styling tokens (`DARK_CARD_BG`, `SubCardPaint`, `StyleInputControl`, `StyleActionButton`, `StyleBitBtnTheme`, `ApplyTabBarStyleSheet`, `ApplyModernScrollBarStylesheet`) and re-theme dynamically on Dark/Light switch. All literal `&` characters in captions SHALL be escaped as `&&` or have `ShowAccelChar := False`.

#### Scenario: Switching between Dark and Light themes
- **WHEN** the user toggles Goverlay's theme between Dark and Light while the `vkPost` tab is active
- **THEN** all cards, inputs, sliders, buttons, sub-tabs, and pipeline chips update consistently without hardcoded color seams or clipped text.

#### Scenario: No accidental Qt6 mnemonic underlines
- **WHEN** card titles and subtitles containing `&` render under Qt6
- **THEN** labels display `&` literally (e.g. `Hotkeys & Behavior`, `OSD & Bypass`, `Native & Proton`) instead of underscores.
