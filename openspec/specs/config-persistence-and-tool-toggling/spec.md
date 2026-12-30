## Purpose

Ensures that enabling or disabling overlay tools (MangoHud, vkBasalt, vkSumi, OptiScaler, and Tweaks) persists across application launches without destructively deleting user configuration files or reset values.

## Requirements

### Requirement: Passive Sidebar Status Indicators
The system SHALL display a small, read-only status dot indicator on each tool category item in the sidebar navigation rail (`MangoHud`, `Post processing`, `Upscalers`, `Tweaks`) in both expanded and collapsed modes, reflecting whether at least one tool in that category is enabled in the active profile (`GOVERLAY_MANGOHUD`, `GOVERLAY_VKBASALT`/`GOVERLAY_VKPOST`/`GOVERLAY_RESHADE`/`GOVERLAY_VKSUMI`, `GOVERLAY_OPTISCALER`/`GOVERLAY_LOSSLESS`/`GOVERLAY_VKNEMU`, and `GOVERLAY_TWEAKS`). The sidebar SHALL NOT expose clickable ON/OFF toggle buttons; tool toggling SHALL be performed inside the Game Profile Hub or Global Profile Hub.

#### Scenario: Sidebar displays active indicator dot without clickable toggle
- **WHEN** the user views any tool tab or switches profiles in expanded or collapsed sidebar mode
- **THEN** each sidebar tool category whose aggregate state is enabled in the active profile shows a passive status dot
- **THEN** clicking anywhere on the sidebar item navigates to that tool section instead of toggling it on or off

#### Scenario: Tool configuration controls remain editable when category is disabled
- **WHEN** a tool category is disabled in the active profile (e.g., `GOVERLAY_OPTISCALER=0`) and the user opens its configuration tab
- **THEN** the tab's controls remain enabled and editable (subject only to intra-tab dependency rules such as `None` upscaler or GPU vendor options) and the Save action remains available

#### Scenario: Status dot updates immediately after Profile Hub toggle
- **WHEN** the user toggles a tool switch inside the Game or Global Profile Hub
- **THEN** the corresponding category's passive status dot in the sidebar updates immediately to reflect the new aggregate state

### Requirement: Non-destructive tool toggle state persistence
The system SHALL control tool activation by writing `GOVERLAY_MANGOHUD`, `GOVERLAY_VKBASALT`, `GOVERLAY_VKSUMI`, `GOVERLAY_OPTISCALER`, and `GOVERLAY_TWEAKS` flags into `bgmod.conf` without deleting configuration files (`MangoHud.conf`, `vkBasalt.conf`, `vkSumi.conf`, `OptiScaler.ini`) or clearing `[Env]` variables. Navigating between tool tabs while a tool is disabled SHALL NOT trigger saving or alter existing disabled toggle flags in `bgmod.conf`. When launching 3D preview, the system SHALL only inject environment variables and activation flags for tools that are currently enabled in the active profile (global or game-specific). When toggling on the Upscalers tool from the Profile Hub, the system SHALL only set `GOVERLAY_OPTISCALER=1` if an active upscaler method is configured (`UPSCALER_TYPE <> 2`), and SHALL only set `GOVERLAY_LOSSLESS=1` if a frame interpolation method is configured (`INTERPOLATION_METHOD <> 'none'`). Clean profiles without a `bgmod.conf` file SHALL default to inactive upscaler state (`UPSCALER_TYPE=2`).

#### Scenario: User disables MangoHud globally
- **WHEN** user toggles off MangoHud in the Global Profile Hub
- **THEN** system sets `GOVERLAY_MANGOHUD=0` in `bgmod.conf`
- **THEN** system preserves `MangoHud.conf` on disk so user customization remains intact

#### Scenario: User disables Tweaks globally
- **WHEN** user toggles off Tweaks in the Global Profile Hub
- **THEN** system sets `GOVERLAY_TWEAKS=0` in `bgmod.conf`
- **THEN** system preserves all key-value entries in the `[Env]` section of `bgmod.conf`

#### Scenario: Application restart preserves disabled tool states
- **WHEN** user restarts GOverlay after disabling tools in global mode
- **THEN** system reads tool states from `bgmod.conf` and keeps those tools disabled
- **THEN** system does not overwrite existing configuration files with default templates

#### Scenario: Accessing MangoHud tab when disabled preserves toggle state
- **WHEN** MangoHud is disabled (`GOVERLAY_MANGOHUD=0` in `bgmod.conf`) and user accesses the MangoHud tab
- **THEN** system populates editable controls without firing AutoSave events
- **THEN** system preserves `GOVERLAY_MANGOHUD=0` in `bgmod.conf`

#### Scenario: Preview launch respects disabled tool toggles
- **WHEN** an overlay tool (MangoHud, vkBasalt, vkSumi, Lossless Scaling, or EnvVars) is disabled in the active profile (global or game) and user clicks Preview
- **THEN** system does not inject the activation environment variables for the disabled tool when launching `pascube` or `vkcube`

#### Scenario: Toggling on Upscalers with method set to None
- **WHEN** user toggles on Upscaler in the Profile Hub for a profile where no upscaler (`UPSCALER_TYPE=2`) and no frame interpolation (`INTERPOLATION_METHOD=none`) are selected
- **THEN** system persists `GOVERLAY_OPTISCALER=0` and `GOVERLAY_LOSSLESS=0` in `bgmod.conf`
- **THEN** system does not deploy proxy DLL overrides when the game is launched

#### Scenario: Clean game profile defaults upscaler to None
- **WHEN** user creates or opens a clean game profile where `bgmod.conf` is missing
- **THEN** system initializes `Settings.UpscalerTypeItemIndex` to `2` (None)
- **THEN** the OptiScaler tab reflects upscaler as disabled

### Requirement: OptiScaler game folder cleanup on toggle-off
The system SHALL preserve user `OptiScaler.ini` preferences in GOverlay's config folder while purging proxy DLLs and restoring original DLL backups in the game's actual installation directory when OptiScaler is disabled.

#### Scenario: OptiScaler disabled for a game
- **WHEN** user toggles off OptiScaler for a specific game
- **THEN** system sets `GOVERLAY_OPTISCALER=0` in that game's `bgmod.conf`
- **THEN** system retains `OptiScaler.ini` in the game profile directory
- **THEN** `bgmod` cleans proxy DLLs and restores original DLL backups when the game is launched

### Requirement: Profile context synchronization across tool helpers
The system SHALL synchronize the active configuration of all singleton tab helpers (including `FLosslessScalingHelper`, `FOptiScalerHelper`, and `FMangoHelper`) whenever the active profile context changes (`FActiveGameName`), cancelling any pending auto-save timer before switching and reloading saved configuration from the target profile to prevent in-memory state leakage.

#### Scenario: Switching from global AFMF to clean game profile
- **WHEN** user activates AFMF in the global profile, navigates to a game profile where frame interpolation is disabled or unconfigured, and selects OptiScaler in the UI
- **THEN** system reloads frame interpolation settings from the active game profile
- **THEN** system detects no active AFMF in the game profile and activates OptiScaler without presenting an AFMF conflict prompt

#### Scenario: Returning from game profile to global mode prevents MangoHud state leakage
- **WHEN** user edits MangoHud settings in a game profile and returns to global mode before the auto-save debounce expires or before opening the MangoHud tab
- **THEN** system cancels any pending auto-save timer prior to updating `FActiveGameName` and `MANGOHUDCFGFILE`
- **THEN** system reloads MangoHud controls from the global `MangoHud.conf` so the previous game's `output_folder` and UI state cannot be written to global `MangoHud.conf`

### Requirement: Upscalers tab saves respect sidebar tool toggle state
When saving OptiScaler or Frame Interpolation / Lossless Scaling settings while the corresponding tool is disabled in the active profile, the system SHALL persist the tab configuration values in `bgmod.conf` while keeping `GOVERLAY_OPTISCALER=0` and `GOVERLAY_LOSSLESS=0`.

#### Scenario: Saving OptiScaler settings while Upscalers tool is disabled
- **WHEN** OptiScaler is disabled in the active profile (`GOVERLAY_OPTISCALER=0`) and OptiScaler configuration is saved with a non-None upscaler selected
- **THEN** system writes the selected `UPSCALER_TYPE` and related settings to `bgmod.conf`
- **THEN** system writes `GOVERLAY_OPTISCALER=0` in `bgmod.conf`

#### Scenario: Saving Frame Interpolation settings while Upscalers tool is disabled
- **WHEN** Frame Generation is disabled in the active profile (`GOVERLAY_LOSSLESS=0`) and Frame Interpolation configuration is saved with AFMF, MAKO, or LSFG selected
- **THEN** system writes `INTERPOLATION_METHOD` and related settings to `bgmod.conf`
- **THEN** system writes `GOVERLAY_LOSSLESS=0` in `bgmod.conf`

### Requirement: Method Selection Controls Activation for Method-Based Tools
For **Upscaler**, **Frame Generation**, and **Reshade method**, selecting a non-`None` method inside the tool's configuration tab SHALL automatically enable that tool's `GOVERLAY_*` flag and passive sidebar dot, while selecting `None` SHALL disable it. Passive sidebar dots SHALL only light up when at least one tool in that category has a real active state (never for `None` methods).

#### Scenario: Selecting an upscaler method enables Upscalers
- **WHEN** the user selects `OptiScaler`, `DLSS Enabler`, `HelixSR`, or `DLSS-NR` on the Optiscaler tab
- **THEN** the system persists `GOVERLAY_OPTISCALER=1` and updates the Upscalers sidebar dot to active

#### Scenario: Selecting None upscaler disables Upscaler
- **WHEN** the user selects `None` on the Optiscaler tab
- **THEN** the system persists `GOVERLAY_OPTISCALER=0` and `UPSCALER_TYPE=2` and refreshes the Hub and sidebar dot state

#### Scenario: Selecting None frame interpolation disables Frame Generation
- **WHEN** the user selects `None` on the Frame Interpolation tab
- **THEN** the system persists `GOVERLAY_LOSSLESS=0` and `INTERPOLATION_METHOD=none` and refreshes the Hub and sidebar dot state
