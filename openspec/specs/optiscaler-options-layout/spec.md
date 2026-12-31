# optiscaler-options-layout Specification

## Purpose
TBD - created by archiving change optiscaler-options-height. Update Purpose after archive.

## Requirements

### Requirement: OptiScaler Options Card Height Without Vertical Scrolling
The OptiScaler tab options card SHALL fit within standard application window dimensions without causing vertical scrolling on the tab scrollbox, hosting GPU Driver selection inside the "Main" sub-column.

#### Scenario: Standard Window Height Layout
- **GIVEN** GOverlay is opened at its default window dimensions (client height ~648px)
- **WHEN** the user navigates to the OptiScaler tab
- **THEN** `FOsOptionsCard` height SHALL be less than 410px and at least 290px
- **AND** `FOsBgPanel` height SHALL NOT exceed `FOsScrollBox.ClientHeight`
- **AND** `FOsStatusCard` bottom SHALL fit completely within `FOsScrollBox.ClientHeight` without vertical scrollbar activation

### Requirement: GPU Driver Selector in Options Main Column
The system SHALL provide a GPU Driver selection dropdown (`TComboBox`) within the "Main" sub-column of the Options card (`FOsMainSec`). Changing the dropdown selection SHALL update the active driver preference, synchronize dependent controls (such as DLSS spoofing and LatencyFlex/Reflex options), and persist the selection.

#### Scenario: User selects Mesa driver
- **WHEN** the user selects "Mesa (AMD / Intel)" from the GPU Driver dropdown
- **THEN** the system marks the Mesa preference as active, enables DLSS spoofing and Reflex/LatencyFlex options, and persists `mesa` to configuration.

#### Scenario: User selects NVIDIA driver
- **WHEN** the user selects "NVIDIA" from the GPU Driver dropdown
- **THEN** the system marks the NVIDIA preference as active, disables DLSS spoofing and LatencyFlex options, and persists `nvidia` to configuration.

#### Scenario: Auto-detection indicator on startup
- **GIVEN** GOverlay starts up and initializes the OptiScaler tab
- **WHEN** hardware detection identifies whether the NVIDIA kernel module is loaded
- **THEN** the GPU Driver dropdown displays the detected driver preference with an indication of auto-detection when no manual preference overrides it.

### Requirement: FSR4 Vulkan Shortcut Toggle
The system SHALL display an "FSR4 Vulkan" toggle switch within the "Spatial Upscaler" column of the OptiScaler tab that acts as a bidirectional shortcut to the "FSR4VK" software status channel.

#### Scenario: User toggles FSR4 Vulkan on
- **WHEN** user enables the "FSR4 Vulkan" toggle switch
- **THEN** the system stores the previous channel selection and switches the Software Status channel combobox to "FSR4VK".

#### Scenario: User toggles FSR4 Vulkan off
- **WHEN** user disables the "FSR4 Vulkan" toggle switch
- **THEN** the system switches the Software Status channel combobox back to the previously stored channel (e.g. "Stable Channel" or "Bleeding-edge").

#### Scenario: User changes channel combobox directly
- **WHEN** user changes the Software Status channel combobox directly to "FSR4VK"
- **THEN** the "FSR4 Vulkan" toggle switch turns on automatically.

#### Scenario: User switches away from FSR4VK in channel combobox
- **WHEN** user changes the Software Status channel combobox from "FSR4VK" to any other channel
- **THEN** the "FSR4 Vulkan" toggle switch turns off automatically.

### Requirement: OptiScaler v0.9.5 and v10 Channel-Aware FSR4 INT8 Serialization
The system SHALL serialize the "Force FSR4-i8" toggle according to the active OptiScaler channel: emitting `Fsr4GpuSupport=2` (or `auto` when disabled) on `optiscaler-edge` (v10), and integer `Fsr4ForceEnableInt8=1` (or `0` when disabled) on `optiscaler-stable` (v0.9.5) and other channels. On load, the system SHALL accept `Fsr4GpuSupport` (`1..4`) and `Fsr4ForceEnableInt8` (`true`, `1..3`) for backward compatibility.

#### Scenario: Saving Force FSR4-i8 on optiscaler-edge (v10)
- **WHEN** the active channel is `optiscaler-edge` and the user enables Force FSR4-i8
- **THEN** `OptiScaler.ini` contains `Fsr4GpuSupport=2` under `[FSR]`

#### Scenario: Saving Force FSR4-i8 on optiscaler-stable (v0.9.5)
- **WHEN** the active channel is `optiscaler-stable` and the user enables Force FSR4-i8
- **THEN** `OptiScaler.ini` contains `Fsr4ForceEnableInt8=1` under `[FSR]`

#### Scenario: Loading legacy boolean Fsr4ForceEnableInt8
- **WHEN** an existing `OptiScaler.ini` contains `Fsr4ForceEnableInt8=true`
- **THEN** the Force FSR4-i8 toggle loads as checked

### Requirement: OptiScaler v10 Frame Generation Options and Low-Latency Controls
The system SHALL expose `XeFG (v10)` (`xefg`) in `FGInput`, `Flip Metering (AMD v10)` (`flipmeter`) in `FGOutput`, a `Disable HUDFix` toggle (`[FrameGen] DisableHUDFix`), and a `Force XeLL` toggle (`[fakenvapi] ForceXeLL`) inside the existing `FOsOptionsCard` column layout without increasing `FOsOptionsCard` height beyond the zero-scroll budget.

#### Scenario: Selecting v10 FG options and saving INI
- **WHEN** the user selects `xefg` as FGInput, `flipmeter` as FGOutput, and enables `Disable HUDFix` and `Force XeLL`
- **THEN** `OptiScaler.ini` writes `FGInput=xefg`, `FGOutput=flipmeter`, `DisableHUDFix=true` under `[FrameGen]`, and `ForceXeLL=true` under `[fakenvapi]`
- **AND** `FOsOptionsCard` height remains under 410px with no vertical scroll on standard window dimensions.

### Requirement: Compact Build Bar and Removal of OptiScaler Software Status Card
The OptiScaler tab SHALL hide the bottom `Software Status` card (`FOsStatusCard`, `Visible := False`) so passive version/status reporting remains centralized on the **Home** tab, and SHALL provide a compact `Build` bar card directly below `Method` when the `OptiScaler` method is active containing the build/channel combobox (`Stable` / `Nightly` / `Custom Build`), compact `Update` button, `In-game menu configuration only` toggle, inline update progress when updating, and the companion-library note when `Custom Build` is selected.

#### Scenario: Viewing OptiScaler method with compact Build bar
- **WHEN** the user selects the `OptiScaler` method on the OptiScaler tab
- **THEN** `FOsStatusCard` is hidden
- **AND** the compact `Build` bar card is displayed directly below the `Method` card with the build selector, compact `Update` button, and `In-game menu configuration only` toggle
- **AND** the `Options` card expands to reclaim the vertical space freed from `FOsStatusCard`.

#### Scenario: Selecting Custom Build in the Build bar
- **WHEN** the user selects `Custom Build` in the compact `Build` bar combobox
- **THEN** the companion-library inheritance note is shown inline inside the `Build` bar card.

#### Scenario: Switching away from OptiScaler method
- **WHEN** the user selects `DLSS Enabler`, `HelixSR`, `DLSS-NR`, or toggles the Method header switch OFF
- **THEN** the compact `Build` bar is hidden and `FOsStatusCard` remains hidden.
