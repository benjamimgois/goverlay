# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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
