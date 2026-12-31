## Purpose

Manages the generation, persistence, and synchronization of canonical MAKO `conf.toml` configuration files (and backward-compatible `lsfg.toml` mirrors) for Lossless Scaling, ensuring `pascube` preview profiles, vkcube, and game executables are always properly configured with frame generation and spatial scaling parameters.

## Requirements

### Requirement: Lossless Scaling configuration file contains pascube and vkcube preview profiles
The system SHALL generate a canonical MAKO `conf.toml` (`version = 2`) with a `[global]` table header containing `allow_fp16` (and `dll` when configured), followed by `[[profile]]` entries for `pascube`, `vkcube`, and the resolved target game executable (including native Linux binaries). Built-in `mako-fg` frame generation SHALL be permitted without `Lossless.dll`, and `bgmod` SHALL preserve all MAKO v5.5.0 fields (including `gpu_headroom_percent`) when regenerating `conf.toml`.

#### Scenario: Saving Lossless Scaling configuration
- **WHEN** user configures Lossless Scaling settings with a valid DLL path (or `mako-fg` without DLL) and active multiplier or spatial scaling
- **THEN** system writes `conf.toml` containing `[global]` and dedicated `[[profile]]` blocks matching `active_in = ["pascube"]` and `active_in = ["vkcube"]` alongside target game executables (including cached or detected native Linux binary names) with matching MAKO frame generation and spatial scaling parameters.

#### Scenario: Saving Lossless Scaling configuration without Lossless.dll using MAKO FG
- **WHEN** user configures MAKO with `frame_generation_model = "mako-fg"`, multiplier 2x or Adaptive, and no `Lossless.dll` path
- **THEN** system writes `conf.toml` containing `[global]` with `allow_fp16` (omitting `dll`), and `[[profile]]` blocks for `pascube`, `vkcube`, and target game executables with `frame_generation_enabled = true`.

#### Scenario: Regenerating conf.toml in bgmod preserves all MAKO v5.5.0 fields
- **WHEN** `bgmod` launches a game with MAKO active and an existing `conf.toml`
- **THEN** `bgmod` emits `[global]` and preserves `gpu_headroom_percent`, `frame_generation_provisioned`, `frame_generation_model`, `mako_fg_mode`, `hdr_quality`, `anti_lag`, `overlay*`, `mailbox_presentation_compatibility`, and `swapchain_image_count_compatibility` alongside the target game's `active_in` list.

### Requirement: Open configuration file synchronizes active settings before launching editor
The system SHALL ensure `conf.toml` is synchronized with the current GUI state and contains `pascube` and `vkcube` definitions before opening the file in the default desktop editor.

#### Scenario: User clicks Open config file from Lossless Scaling tab
- **WHEN** user selects "Open config file" while viewing the Lossless Scaling tab
- **THEN** system writes or updates `conf.toml` with current settings including `pascube` and `vkcube` blocks before launching `xdg-open`.

### Requirement: Default template initialization includes pascube entry
The system SHALL ensure any default or bundled `conf.toml` template used for initialization includes `pascube` as an entry.

#### Scenario: Initializing game configuration directory
- **WHEN** global configuration is initialized
- **THEN** `conf.toml` contains `pascube` as a defined entry in `active_in` alongside standard demo entries.

### Requirement: Support for Spatial Scaling and Adaptive Frame Generation
The system SHALL default MAKO spatial scaling to `scaling_method = "mako"`, serialize spatial scaling (`scaling_enabled`, `scaling_method`, `scaling_factor`, `scaling_sharpness`, `scaling_supersampling`), adaptive frame generation (`adaptive`, `target_fps`, `adaptive_max_multiplier`, `adaptive_auto_base_fps_cap`, `base_fps_cap`, `frame_generation_refresh_threshold`), and v5.5.0 compatibility fields (`mailbox_presentation_compatibility`, `swapchain_image_count_compatibility`) in MAKO `conf.toml`, while keeping `override_present_mode` and `preserve_swapchain_image_count` strictly for `lsfg-vk` 2.0.

#### Scenario: Configuring Spatial Scaling with LS1 Quality
- **WHEN** user enables spatial scaling with method `ls1`, factor 1.5, and sharpness 0.8
- **THEN** the profile in `conf.toml` contains `scaling_enabled = true`, `scaling_method = "ls1"`, `scaling_factor = 1.5`, and `scaling_sharpness = 0.8`.

#### Scenario: Configuring Spatial Scaling with MAKO Scaler by default
- **WHEN** user enables spatial scaling under MAKO without changing the method or initializes default MAKO config
- **THEN** the profile in `conf.toml` defaults to `scaling_method = "mako"` with `scaling_factor = 1.5` and `scaling_sharpness = 0.8`.

#### Scenario: Configuring Adaptive Frame Generation
- **WHEN** user selects Adaptive Frame Generation with Target FPS 90 and Max Multiplier 3x
- **THEN** the profile in `conf.toml` contains `adaptive = true`, `target_fps = 90`, and `adaptive_max_multiplier = 3`.

#### Scenario: Serializing MAKO v5.5.0 swapchain compatibility flags
- **WHEN** user toggles Mailbox Presentation Compatibility or Swapchain Image Count Compatibility under MAKO
- **THEN** `conf.toml` serializes `mailbox_presentation_compatibility` and `swapchain_image_count_compatibility` (and does not emit legacy `override_present_mode` or `preserve_swapchain_image_count` for MAKO).

### Requirement: Multi-Engine Interpolation Method Selection
The system SHALL provide a Method selector card with an explicit ON/OFF toggle switch in the card header and three equal-width Frame Limiter-style selectable cards for "lsfg-vk", "MAKO", and "AFMF" (with no "None" card, no radio buttons, and no subtitles), persisting the selection in `bgmod.conf`. Each PNG logo SHALL be sized proportionally using optical area balancing (`sqrt(content_w * content_h) ≈ 72px`, preserving aspect ratio with zero distortion). The active method card (when enabled) SHALL display an accent border, tinted fill, and its logo at 100% full brightness; unselected cards (and all cards when toggled OFF) SHALL display an inactive border/fill and logos dimmed to approximately 50% RGB brightness with preserved alpha transparency. The containing tab and all UI references SHALL be titled "Frame Interpolation".

#### Scenario: User selects None method
- **WHEN** user disables frame interpolation via the Method header toggle (replacing the removed "None" card)
- **THEN** system sets `GOVERLAY_LOSSLESS=0`, sets `INTERPOLATION_METHOD=none` in `bgmod.conf`, keeps all three cards visible with inactive borders/fills and 50% dimmed logos, and disables frame generation injection flags.

#### Scenario: User toggles Frame Interpolation OFF
- **WHEN** user switches the Method header toggle OFF
- **THEN** system sets `GOVERLAY_LOSSLESS=0`, sets `INTERPOLATION_METHOD=none` in `bgmod.conf`, keeps all three cards visible with inactive borders/fills and 50% dimmed logos, disables frame generation injection flags, and remembers the last selected method.

#### Scenario: User toggles Frame Interpolation back ON
- **WHEN** user switches the Method header toggle ON after it was OFF
- **THEN** system restores the last selected method (or defaults to "lsfg-vk" if none was previously selected) and re-enables its configuration controls.

#### Scenario: One-click activation while toggled OFF
- **WHEN** the Method header toggle is OFF and the user clicks any method card (e.g., "MAKO")
- **THEN** system turns the header toggle ON and activates that method in a single click.

#### Scenario: User selects lsfg-vk method
- **WHEN** user clicks the "lsfg-vk" card
- **THEN** system ensures the header toggle is ON, sets `GOVERLAY_LOSSLESS=1`, sets `INTERPOLATION_METHOD=lsfg` in `bgmod.conf`, highlights the "lsfg-vk" card with 100% logo brightness while dimming MAKO and AFMF to approximately 50% brightness, and switches the middle UI to the streamlined lsfg-vk controls.

#### Scenario: User selects MAKO method
- **WHEN** user clicks the "MAKO" card
- **THEN** system ensures the header toggle is ON, sets `GOVERLAY_LOSSLESS=1`, sets `INTERPOLATION_METHOD=mako` in `bgmod.conf`, highlights the "MAKO" card with 100% logo brightness while dimming lsfg-vk and AFMF to approximately 50% brightness, and displays the full MAKO configuration suite.

#### Scenario: User selects AFMF method
- **WHEN** user clicks the "AFMF" card
- **THEN** system ensures the header toggle is ON, sets `GOVERLAY_LOSSLESS=1`, sets `INTERPOLATION_METHOD=afmf` in `bgmod.conf`, highlights the "AFMF" card with 100% logo brightness while dimming lsfg-vk and MAKO to approximately 50% brightness, and switches the configuration cards to the AFMF parameter suite.

### Requirement: Dynamic Configuration Card Adaptability
The system SHALL dynamically update visible controls and card states based on the selected method and ensure tuning controls remain enabled at all multiplier values, only disabling controls when "None" is selected or when the Upscalers tool is toggled off. When "MAKO" is active in standard mode, the frame generation toggles (Performance Mode, Ultra Performance, Allow FP16, and Live FG Switch) SHALL be aligned on a single horizontal row across 4 columns, the dedicated `Spatial Scaling` card SHALL remain hidden from the main tab layout, the options card SHALL be titled `Options` with a compact 2-row layout, the Software Status card SHALL be anchored to the bottom of the viewport, and middle configuration cards SHALL dynamically adjust their heights to consume available vertical space when the window is resized. When "AFMF" is active, Steam DLL and Mako engine cards SHALL be hidden, and AFMF-specific tuning cards (Performance/Search Mode, Cadence/Pacing, Optimizations/Gamescope, and Diagnostics) SHALL be displayed.

#### Scenario: Adapting UI for lsfg-vk
- **WHEN** "lsfg-vk" is active
- **THEN** system presents the Multiplier trackbar (1x bypass to 4x+), Flow Scale trackbar (25% to 100%), Performance Mode toggle, Allow FP16 toggle, Pacing Mode dropdown, and present quirks (Override Present Mode and Preserve Swapchain Image Count) as fully enabled and interactive regardless of the active multiplier value, while hiding HDR Mode, the Spatial Scaling card, and AFMF cards.

#### Scenario: Adapting UI for MAKO
- **WHEN** "MAKO" is active
- **THEN** system presents the Frame Generation card with Fixed/Adaptive modes, Target FPS slider, Max Multiplier, and live toggles as fully enabled and interactive regardless of the active multiplier value
- **AND** aligns `FLsPerfModeToggle`, `FLsUltraPerfToggle`, `FLsAllowFp16Toggle`, and `FLsFgLiveToggle` horizontally on a single row in 4-column layout when in standard mode
- **AND** keeps `FLsSpatialCard` hidden while stacking the `Options` card directly below the Frame Generation card
- **AND** anchors the Software Status card to the bottom of the viewport and dynamically scales card heights on window resize to avoid empty voids.

#### Scenario: Adapting UI for AFMF
- **WHEN** "AFMF" is active
- **THEN** system hides the Multiplier trackbars, Adaptive controls, Steam DLL path edit, and Spatial Scaling cards
- **AND** displays the AFMF Performance/Search mode card, Pacing/Cadence card, Optimizations card, and Vulkan layer status in the status card.

#### Scenario: Multiplier set to 1x remains interactive
- **WHEN** user moves the multiplier slider to 1x under "lsfg-vk" or "MAKO"
- **THEN** the multiplier slider and all tuning controls remain enabled and interactive, allowing immediate adjustment without becoming disabled.

#### Scenario: Adapting UI for None
- **WHEN** "None" is active
- **THEN** system disables interpolation tuning controls, keeps method selection radio buttons enabled, and displays an informative message stating that interpolation is currently disabled.

#### Scenario: Disabling Upscalers tool from sidebar
- **WHEN** user toggles off the "Upscalers" tool in the sidebar navigation
- **THEN** system disables all controls on the Frame Interpolation tab.

### Requirement: Unified Software Status Card
The system SHALL hide the bottom `Software Status` card (`FLsStatusCard`, `Visible := False`) on the Frame Interpolation tab (leaving passive version/status reporting for `MAKO`, `lsfg-vk`, and `AFMF` centralized on the **Home** tab), and SHALL present library path/helper controls contextually inside each active method's card: `Lossless.dll` path, Browse button, and `lsfg-vk Assistant` for `lsfg-vk`; `Lossless.dll` path, Browse button, and Wayland note for `MAKO` (preserving optional-DLL semantics when using `mako-fg` without `ls1` scaling); and no DLL/Assistant controls for `AFMF`. All runtime update indicators on Home SHALL enforce `CompareVersions > 0`.

#### Scenario: Viewing software status
- **WHEN** user views the Frame Interpolation tab
- **THEN** `FLsStatusCard` is hidden, reclaiming its vertical height for the active method's configuration cards, while passive component versions and update checks remain accessible on the **Home** tab.

#### Scenario: Viewing software status with lsfg-vk selected
- **WHEN** user views the Frame Interpolation tab with interpolation method set to `lsfg-vk`
- **THEN** the `Frame Generation` card displays the `Lossless.dll`/`lsfg-vk.dll` path edit, Browse button, and `lsfg-vk Assistant` button inline.

#### Scenario: Viewing software status with MAKO selected
- **WHEN** user views the Frame Interpolation tab with interpolation method set to `MAKO`
- **THEN** the `Frame Generation` card displays the `Lossless.dll` path edit, Browse button, and the inline Wayland note (`Wayland envvar is disabled with MAKO`), without the `lsfg-vk Assistant` button.

#### Scenario: Viewing software status with MAKO FG selected and no Lossless.dll
- **WHEN** user views the Frame Interpolation tab with MAKO selected, `frame_generation_model = "mako-fg"`, and `scaling_method` not requiring `ls1`
- **THEN** the inline DLL row indicates `Lossless.dll` is optional (needed only for LSFG models or LS1 scaling) rather than blocking frame generation.

#### Scenario: Viewing software status with LSFG model or LS1 scaling selected
- **WHEN** user selects `LSFG Quality`, `LSFG Performance`, or `ls1`/`ls1-performance` scaling under MAKO without a valid `Lossless.dll`
- **THEN** the inline DLL row highlights `Lossless.dll` as required/missing with the Browse button.

#### Scenario: Update check evaluates remote version older or equal to local
- **WHEN** an update check completes for any runtime component (`MAKO`, `lsfg-vk`, or `AFMF`) and remote version is less than or equal to local
- **THEN** system SHALL NOT display an update arrow (`→`) in the Home status row, SHALL NOT show "Install update", and SHALL keep the status label clean.

### Requirement: MAKO Launch Environment and Layer Isolation
The system SHALL configure the launch environment with `ENABLE_MAKO=1`, `MAKO_CONFIG`, `DISABLE_GAMESCOPE_WSI=1` (with `ENABLE_GAMESCOPE_WSI` unset), `WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK=1` (unless set by caller), conditional HDR exposure (`MAKO_DISABLE_HDR_EXPOSURE=0` + `DXVK_HDR=1` when enabled, `MAKO_DISABLE_HDR_EXPOSURE=1` when off), Anti-Lag variables when `anti_lag` is enabled, and `DISABLE_LSFG=1`, `DISABLE_LSFGVK=1`, and `DISABLE_AFMF=1` for MAKO, while configuring `LSFGVK_CONFIG` for `lsfg-vk` and omitting flags for "None". Unless the caller explicitly sets `MAKO_DISABLE_STEAM_OVERLAY=0`, `bgmod` SHALL isolate the Steam Overlay by exporting `DISABLE_VK_LAYER_VALVE_steam_overlay_1=1`, unsetting `ENABLE_VK_LAYER_VALVE_steam_overlay_1`, removing `VK_LAYER_VALVE_steam_overlay_64` and `VK_LAYER_VALVE_steam_overlay_32` from `VK_INSTANCE_LAYERS` (unsetting if empty), and removing any `gameoverlayrenderer.so` entry from `LD_PRELOAD` while preserving other preload entries. When MAKO's private implicit-layer manifest directory exists (`$XDG_DATA_HOME/mako-render/vulkan/implicit_layer.d` or `~/.local/share/mako-render/vulkan/implicit_layer.d`, with fallback to `/usr/share/mako-render/vulkan/implicit_layer.d` and `/usr/local/share/mako-render/vulkan/implicit_layer.d`) and no additional Goverlay-managed Vulkan implicit layers (`MangoHud`, `vkBasalt`, `vkSumi`, `vkNemu`, or `DLSS-NR`) are enabled for the launch, `bgmod` SHALL set `VK_IMPLICIT_LAYER_PATH` exclusively to MAKO's private directory (appending `mako-render/vulkan/spatial_scaling.d` when `ENABLE_MAKO_SPATIAL_SCALING=1` and present) and unset `VK_ADD_IMPLICIT_LAYER_PATH`. When additional Goverlay-managed Vulkan layers ARE enabled alongside MAKO (or the private directory is absent), `bgmod` SHALL preserve implicit-layer discovery and explicitly export `DISABLE_VK_LAYER_VALVE_steam_fossilize_1=1`. Under an active Gamescope session (`GAMESCOPE_WAYLAND_DISPLAY` set and matching `WAYLAND_DISPLAY` or `WAYLAND_DISPLAY` empty), `bgmod` SHALL invoke `~/.local/bin/mako-vrr-lease` on a best-effort, non-fatal basis when executable, and log all applied isolation actions to `bgmod.log`.

#### Scenario: Launching a game with Lossless Scaling enabled
- **WHEN** a game is launched with GOverlay Lossless Scaling enabled and method set to MAKO
- **THEN** the launch command exports `ENABLE_MAKO=1`, points `MAKO_CONFIG` to the game's `conf.toml`, sets `DISABLE_GAMESCOPE_WSI=1` (unsetting `ENABLE_GAMESCOPE_WSI`), sets `WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK=1`, and suppresses legacy LSFG and AFMF environment variables (`DISABLE_LSFG=1`, `DISABLE_LSFGVK=1`, `DISABLE_AFMF=1`).

#### Scenario: Launching a game with lsfg-vk enabled
- **WHEN** a game is launched with GOverlay Lossless Scaling enabled and method set to lsfg-vk
- **THEN** the launch command exports `LSFGVK_CONFIG` pointing to the generated `conf.toml` and does not export `ENABLE_MAKO` or disable LSFGVK layers.

#### Scenario: Launching a game with None selected
- **WHEN** a game is launched with Lossless Scaling method set to None (`GOVERLAY_LOSSLESS=0`)
- **THEN** the launch command does not export `ENABLE_MAKO` or `LSFGVK_CONFIG`.

#### Scenario: Launching a game with MAKO enabled (HDR off)
- **WHEN** a game is launched with GOverlay Lossless Scaling enabled, method set to MAKO, and MAKO HDR disabled
- **THEN** the launch command exports `ENABLE_MAKO=1`, `MAKO_CONFIG`, `DISABLE_GAMESCOPE_WSI=1`, `WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK=1`, `MAKO_DISABLE_HDR_EXPOSURE=1`, and suppresses legacy LSFG and AFMF layers.

#### Scenario: Launching a game with MAKO HDR enabled
- **WHEN** a game is launched with MAKO enabled and MAKO HDR enabled
- **THEN** the launch command exports `MAKO_DISABLE_HDR_EXPOSURE=0` and `DXVK_HDR=1` alongside `DISABLE_GAMESCOPE_WSI=1`.

#### Scenario: Caller explicitly overrides WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK
- **WHEN** caller environment already sets `WINE_DISABLE_VK_CHILD_WINDOW_RENDERING_HACK=0`
- **THEN** the launch environment preserves the caller value instead of overwriting it with `1`.

#### Scenario: Standalone MAKO launch under SteamOS / Gamescope
- **WHEN** `bgmod` launches a game with MAKO active, MAKO's private implicit-layer directory exists, and no other Goverlay-managed Vulkan layers (`MangoHud`, `vkBasalt`, `vkSumi`, `vkNemu`, `DLSS-NR`) are enabled
- **THEN** `bgmod` sets `VK_IMPLICIT_LAYER_PATH` exclusively to MAKO's private implicit-layer directory (plus `spatial_scaling.d` if spatial scaling is enabled), unsets `VK_ADD_IMPLICIT_LAYER_PATH`, exports `DISABLE_VK_LAYER_VALVE_steam_overlay_1=1`, strips `gameoverlayrenderer.so` from `LD_PRELOAD`, strips `VK_LAYER_VALVE_steam_overlay_*` from `VK_INSTANCE_LAYERS`, unsets `ENABLE_GAMESCOPE_WSI`, and exports `DISABLE_AFMF=1`.

#### Scenario: Coexistence when MangoHud or vkBasalt is enabled alongside MAKO
- **WHEN** `bgmod` launches a game with MAKO active and at least one additional Goverlay-managed Vulkan layer (such as `MangoHud` or `vkBasalt`) enabled
- **THEN** `bgmod` preserves standard implicit-layer discovery (`VK_IMPLICIT_LAYER_PATH` is not restricted exclusively to MAKO's private directory), exports `DISABLE_VK_LAYER_VALVE_steam_fossilize_1=1` and `DISABLE_VK_LAYER_VALVE_steam_overlay_1=1`, strips `gameoverlayrenderer.so` from `LD_PRELOAD`, and unsets `ENABLE_GAMESCOPE_WSI`.

#### Scenario: Caller explicitly opts out of Steam Overlay isolation
- **WHEN** caller environment sets `MAKO_DISABLE_STEAM_OVERLAY=0`
- **THEN** `bgmod` preserves `LD_PRELOAD` `gameoverlayrenderer.so` entries and `VK_LAYER_VALVE_steam_overlay_*` without setting `DISABLE_VK_LAYER_VALVE_steam_overlay_1=1`.

#### Scenario: Stripping gameoverlayrenderer.so from mixed LD_PRELOAD
- **WHEN** `LD_PRELOAD` contains both `/path/to/gameoverlayrenderer.so` and `/usr/lib/libgamemodeauto.so.0`
- **THEN** `bgmod` removes only the `gameoverlayrenderer.so` entry and retains `/usr/lib/libgamemodeauto.so.0` in `LD_PRELOAD`.

### Requirement: Canonical lsfg-vk 2.0 configuration serialization
The system SHALL generate a canonical `conf.toml` file adhering to schema version 2 for `lsfg-vk`, containing a `[global]` section with `dll` and `allow_fp16`, and `[[profile]]` sections containing `name`, `active_in`, `multiplier`, `flow_scale`, `performance_mode`, `pacing`, `override_present_mode`, and `preserve_swapchain_image_count`, while strictly omitting MAKO-exclusive properties, and ensuring `active_in` contains the detected target executable name for both Windows PE (`.exe`) and native Linux binaries.

#### Scenario: Serializing lsfg-vk 2.0 configuration
- **WHEN** user configures Lossless Scaling with method `lsfg-vk`
- **THEN** system writes `conf.toml` containing `version = 2`, `[global]` block with `dll` and `allow_fp16`, and `[[profile]]` blocks for preview cubes (`pascube`, `vkcube`) and the target game executable (including native Linux executable names without `.exe`) containing only properties recognized by upstream `lsfg-vk` 2.0.

#### Scenario: Launching native Linux game with lsfg-vk active
- **WHEN** a native Linux game (such as `eurotrucks2`) is launched via `bgmod` with `lsfg-vk` active
- **THEN** `bgmod` regenerates `conf.toml` preserving user tuning parameters and adding a `[[profile]]` whose `active_in` list includes the native Linux binary name.

### Requirement: Non-blocking software status detection and instantaneous tab switching
The system SHALL detect installed software status without executing blocking external shell commands on the GUI thread, parsing the Vulkan layer JSON directly for layer versions and caching results to ensure instantaneous tab display.

#### Scenario: Switching to Lossless Scaling tab
- **WHEN** user navigates to the Lossless Scaling tab
- **THEN** the tab contents render immediately without UI freeze, reading layer metadata directly from disk and avoiding blocking package manager queries.

#### Scenario: On-demand Steam DLL lookup
- **WHEN** the active configuration or profile already contains a configured Lossless.dll path
- **THEN** the system uses the configured path directly and skips full Steam library scans.

### Requirement: MAKO Incompatibility Conflict Guard with Wayland and HDR
The system SHALL prevent conflicting execution of the MAKO renderer with Wayland native Proton mode (`PROTON_ENABLE_WAYLAND`), while permitting HDR execution through MAKO's native HDR launch contract (`MAKO_DISABLE_HDR_EXPOSURE=0` and `DXVK_HDR=1`). When MAKO is active, the system SHALL show a toast notification, display `(Wayland envvar is disabled with MAKO)` in the status card, disable the EnvVars Wayland toggle, exclude `PROTON_ENABLE_WAYLAND` from launches/configs, and restore it when switching away from MAKO.

#### Scenario: Selecting MAKO method in Lossless Scaling tab
- **WHEN** user selects the MAKO method in the Lossless Scaling tab
- **THEN** system displays a floating toast notification about Wayland incompatibility, shows `(Wayland envvar is disabled with MAKO)` in the Software status card, and deactivates and disables the Wayland toggle on the EnvVars tab without disabling HDR.

#### Scenario: Switching from MAKO to lsfg-vk or None
- **WHEN** user changes the interpolation method from MAKO to lsfg-vk or None
- **THEN** the "Enable Wayland" toggle on the EnvVars tab is re-enabled and its previous checked state is restored.

#### Scenario: Launching games with MAKO active
- **WHEN** user launches a game with MAKO enabled
- **THEN** the launch command does not include `PROTON_ENABLE_WAYLAND` even if previously saved in custom config.

### Requirement: Frame Interpolation and OptiScaler Conflict Guard
The system SHALL prevent concurrent activation of AFMF frame interpolation and OptiScaler / DLSS Enabler upscalers for any game or global profile, presenting a confirmation dialog to resolve conflicts by disabling the conflicting tool.

#### Scenario: User selects AFMF while OptiScaler is active
- **WHEN** user selects AFMF as the interpolation method while OptiScaler or DLSS Enabler is enabled for the active profile
- **THEN** system displays a confirmation dialog stating that AFMF is incompatible with OptiScaler / DLSS Enabler
- **AND** upon user confirmation, disables OptiScaler (setting its upscaler type to None) and activates AFMF
- **AND** upon user cancellation, restores the previously selected interpolation method.

#### Scenario: User activates OptiScaler while AFMF is active
- **WHEN** user selects OptiScaler or DLSS Enabler while AFMF is the active interpolation method
- **THEN** system displays a confirmation dialog stating that activating OptiScaler will disable AFMF frame interpolation
- **AND** upon user confirmation, sets the interpolation method to None and activates OptiScaler
- **AND** upon user cancellation, restores OptiScaler selection to None.

### Requirement: MAKO FG Built-in Model Selection and Tuning
The system SHALL expose controls in the Frame Interpolation tab for `frame_generation_model` (`MAKO FG` → `mako-fg`, `LSFG Quality` → `lossless-scaling` with `performance_mode=false`, `LSFG Performance` → `lossless-scaling` with `performance_mode=true`), `mako_fg_mode` (`quality`, `balanced`, `performance`, `extra-performance`), and `frame_generation_provisioned`, serializing all three into MAKO `conf.toml` profiles.

#### Scenario: Selecting built-in MAKO FG with Performance preset
- **WHEN** user selects `MAKO FG (Built-in)` as FG model and `Performance` as MAKO FG Mode
- **THEN** `conf.toml` serializes `frame_generation_model = "mako-fg"`, `mako_fg_mode = "performance"`, and `frame_generation_provisioned = true`.

#### Scenario: Selecting LSFG Performance via FG model selector
- **WHEN** user selects `LSFG Performance` as FG model
- **THEN** `conf.toml` serializes `frame_generation_model = "lossless-scaling"` and `performance_mode = true`.

#### Scenario: Disabling Frame Generation Provisioned for scaling-only usage
- **WHEN** user disables `frame_generation_provisioned`
- **THEN** `conf.toml` serializes `frame_generation_provisioned = false` for the active MAKO profiles.

### Requirement: MAKO Native HDR Quality Configuration
The system SHALL provide an HDR Quality selector (`quality`, `balanced`, `performance`) serialized as `hdr_quality` in MAKO `conf.toml` profiles, alongside an HDR Exposure toggle controlling MAKO's native HDR launch environment (`MAKO_DISABLE_HDR_EXPOSURE=0` and `DXVK_HDR=1`), while reading legacy `hdr_mode` keys as fallback when migrating older configs.

#### Scenario: Selecting HDR Quality Balanced and enabling HDR Exposure
- **WHEN** user sets HDR Quality to `balanced` and enables MAKO HDR Exposure
- **THEN** `conf.toml` serializes `hdr_quality = "balanced"` and launch environment exports `MAKO_DISABLE_HDR_EXPOSURE=0` and `DXVK_HDR=1`.

### Requirement: MAKO Experimental Anti-Lag Integration
The system SHALL provide an experimental Anti-Lag toggle persisted as `anti_lag` in MAKO `conf.toml` profiles, and when `anti_lag = true`, `bgmod` SHALL export `MAKO_ANTI_LAG=1`, `VKD3D_SWAPCHAIN_LATENCY_FRAMES=1` (if unset), and prepend MAKO's DXVK low-latency directives to `DXVK_CONFIG` while preserving caller overrides at the end.

#### Scenario: Enabling Anti-Lag with existing DXVK_CONFIG overrides
- **WHEN** `anti_lag = true` in `conf.toml` and caller environment sets `DXVK_CONFIG="dxgi.maxFrameLatency = 2"`
- **THEN** `bgmod` exports `MAKO_ANTI_LAG=1`, `VKD3D_SWAPCHAIN_LATENCY_FRAMES=1`, and `DXVK_CONFIG` with MAKO's directives followed by caller's `dxgi.maxFrameLatency = 2`.

### Requirement: MAKO Overlay Configuration
The system SHALL provide UI controls and `conf.toml` serialization for the built-in MAKO Overlay (`overlay`, `overlay_style` [`rectangle`|`bar`|`fps-only`], `overlay_position`, `overlay_bar_position` [`top`|`bottom`], `overlay_size` [`small`|`medium`|`large`], and `overlay_opacity` [10–100]), updating position selector visibility based on the chosen overlay style.

#### Scenario: Configuring MAKO Overlay in Horizontal Bar style
- **WHEN** user enables MAKO Overlay, selects `bar` style, `bottom` bar position, `small` size, and `80` opacity
- **THEN** `conf.toml` serializes `overlay = true`, `overlay_style = "bar"`, `overlay_bar_position = "bottom"`, `overlay_size = "small"`, and `overlay_opacity = 80`.

#### Scenario: Configuring MAKO Overlay in Rectangle or FPS-Only style
- **WHEN** user selects `rectangle` or `fps-only` overlay style with position `top-right`
- **THEN** UI presents the 7-point position selector and `conf.toml` serializes `overlay_position = "top-right"`.

### Requirement: MAKO Spatial Upscaling Modal Dialog
When MAKO is active, the `Options` card SHALL display `Overlay` (with its configuration button) alongside a dynamic-state Spatial Upscaling button in Row 2, Column 4 reflecting the active scaling method (`Off`, `MAKO`, `LS1 Q`, `LS1 P`, or `Native`). Clicking this button SHALL open a modal dialog exposing Scaling Method, Scaling Factor, Sharpness, and Quality Supersampling, disabling tuning controls when Scaling Method is Disabled.

#### Scenario: Opening and saving Spatial Upscaling settings in modal
- **WHEN** user clicks the Spatial Upscaling button in the `Options` card, selects `LS1 Quality (AI)`, adjusts Scaling Factor and Sharpness, enables `Quality Supersampling`, and clicks Save
- **THEN** the modal closes, `conf.toml` serialization reflects the updated `scaling_method`, `scaling_factor`, `scaling_sharpness`, and `scaling_supersampling` values, the button caption updates to `⚙ Spatial: LS1 Q`, and the Software Status card updates `Lossless.dll` validation.

#### Scenario: Disabling tuning controls when Scaling Method is Disabled
- **WHEN** user opens the Spatial Upscaling modal and selects `Disabled (No Upscaling)`
- **THEN** Scaling Factor, Sharpness, and Quality Supersampling controls inside the modal become disabled.

#### Scenario: Canceling Spatial Upscaling modal preserves prior state
- **WHEN** user modifies controls in the Spatial Upscaling modal and clicks Cancel or presses Escape
- **THEN** prior spatial upscaling settings and the `Options` button caption remain unchanged.

### Requirement: Automatic per-game executable detection from install path
When generating per-game `conf.toml` or `lsfg.toml` profiles without a cached runtime executable, the system SHALL inspect the active game's install path to detect the real Windows PE (`.exe`), native Linux ELF, or `.AppImage` executable instead of assuming the folder name is the executable.

#### Scenario: Game folder name differs from Windows executable name
- **WHEN** a user selects a game whose folder name (`My Cool Game`) differs from its executable (`real_game.exe`) and saves `lsfg-vk` or `MAKO` settings
- **THEN** `conf.toml` emits a `[[profile]]` whose `active_in` includes `real_game.exe` (alongside Wine preloader entries) and `lsfg.toml` emits `exe = "real_game.exe"` rather than `"My Cool Game"`.

#### Scenario: Unreal Engine game with Shipping binary in subfolder
- **WHEN** a user enables `lsfg-vk` or `MAKO` for an Unreal Engine game whose root contains a bootstrapper or helper alongside `<Project>/Binaries/Win64/<Project>-Win64-Shipping.exe`
- **THEN** executable detection selects `<Project>-Win64-Shipping.exe` for `conf.toml` `active_in` and `lsfg.toml` `exe`.

#### Scenario: Native Linux ELF or AppImage game in mismatched folder
- **WHEN** a user enables `lsfg-vk` or `MAKO` for a native Linux game folder containing an ELF binary (e.g., `game.x86_64`) or an `.AppImage` path
- **THEN** `conf.toml` `active_in` and `lsfg.toml` `exe` use the detected binary filename without adding `.exe` or Wine preloader entries.

### Requirement: Cached TARGET_EXE precedence for Windows and Linux binaries
When `bgmod.conf` already contains a non-empty `TARGET_EXE` under `[Config]`, Lossless Scaling configuration generators SHALL use that cached executable for both `.exe` and native Linux binaries, and GUI-only path detection SHALL NOT overwrite `TARGET_EXE` in `bgmod.conf`.

#### Scenario: Regenerating conf.toml after bgmod recorded a Windows TARGET_EXE
- **WHEN** `bgmod.conf` contains `TARGET_EXE=GameDX12.exe` and the user adjusts `lsfg-vk` or `MAKO` settings in GOverlay
- **THEN** `conf.toml` and `lsfg.toml` preserve `GameDX12.exe` in `active_in` and `exe` instead of reverting to the game card name, and `TARGET_EXE` in `bgmod.conf` remains untouched.

### Requirement: Graceful fallback when no executable is detectable
If `TARGET_EXE` is absent and no Windows PE, native Linux ELF, or `.AppImage` executable can be detected under the active game path, the system SHALL fall back to the active game name.

#### Scenario: Active game path is empty or inaccessible
- **WHEN** a per-game profile is saved while `FActiveGamePath` is empty or does not exist on disk and `TARGET_EXE` is unset
- **THEN** `conf.toml` and `lsfg.toml` fall back to `FActiveGameName` without failing.

### Requirement: Per-game manual target executable override via hamburger menu
When editing a specific game profile in the Frame Interpolation tab with `lsfg-vk` or `MAKO` selected, the dock hamburger menu SHALL expose a single dynamic item displaying the current target executable name and allowing the user to pick an executable file (defaulting to the game folder with an `All files (*)` filter) or reset back to automatic detection.

#### Scenario: Menu item visibility across profiles and methods
- **WHEN** the user opens the dock hamburger menu on the Frame Interpolation tab
- **THEN** the target executable item is visible if and only if a specific game profile is active and the selected interpolation method is `lsfg-vk` or `MAKO` (hidden in Global mode, on other tabs, or when `None`/`AFMF` is selected).

#### Scenario: Selecting a manual executable from the game folder
- **WHEN** no manual override is set and the user clicks the target executable item
- **THEN** a file picker opens in the active game directory with an `All files (*)` filter, persists the selected file path to `[Config] MANUAL_TARGET_EXE` in the game's `bgmod.conf`, updates the item caption, and re-syncs `conf.toml` using the selected executable name.

#### Scenario: Resetting an active manual override to automatic detection
- **WHEN** a manual override is already set and the user clicks the target executable item
- **THEN** the user can either choose a different executable or reset the override to automatic detection, removing `MANUAL_TARGET_EXE` from `bgmod.conf` and re-syncing `conf.toml`.

### Requirement: Manual target executable precedence in UI and bgmod
When `[Config] MANUAL_TARGET_EXE` is set in a per-game `bgmod.conf`, both the GUI `conf.toml` generator and `bgmod` SHALL prioritize `ExtractFileName(MANUAL_TARGET_EXE)` over cached `TARGET_EXE` and automatic executable detection, and `bgmod` SHALL use `ExtractFileDir(MANUAL_TARGET_EXE)` as `GameDir` when that directory exists without overwriting `MANUAL_TARGET_EXE`.

#### Scenario: Manual override takes precedence over auto-detection and cached TARGET_EXE
- **WHEN** `bgmod.conf` defines `MANUAL_TARGET_EXE=/games/MyGame/Binaries/Win64/Game-Win64-Shipping.exe` alongside a different `TARGET_EXE` or launcher executable
- **THEN** both `ResolveActiveGameExeName` and `bgmod` resolve `TargetExeName` to `Game-Win64-Shipping.exe`, `bgmod` sets `GameDir` to `/games/MyGame/Binaries/Win64/`, `conf.toml` writes `active_in` with `Game-Win64-Shipping.exe`, and `MANUAL_TARGET_EXE` remains preserved in `bgmod.conf`.

#### Scenario: Cloning global config does not inherit per-game manual executable
- **WHEN** a global profile is cloned to a specific game profile
- **THEN** `MANUAL_TARGET_EXE` is not carried over from global config.
