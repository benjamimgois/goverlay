# vknemu-idle-limiter Specification

## Purpose
Automates the provisioning, update monitoring, UI configuration in the MangoHud Limiters panel, and runtime environment variable injection for the vkNemu idle frame limiter Vulkan layer.

## Requirements

### Requirement: Automated vkNemu Runtime Provisioning
Goverlay SHALL verify the presence of the vkNemu Vulkan layer on startup and, if missing or outdated in a native Linux environment, download the latest release package, extract the shared library into the user data layers directory, validate binary integrity, and register an implicit Vulkan layer manifest.

#### Scenario: Missing layer download and registration
- **WHEN** Goverlay starts in a native (non-Flatpak) environment and vkNemu is not installed
- **THEN** it downloads the latest release from GitHub, extracts `libVkLayer_vknemu.so` to `~/.local/share/goverlay/layers/vknemu/`, verifies the shared library, and creates `~/.local/share/vulkan/implicit_layer.d/vknemu.json`

#### Scenario: Flatpak sandbox bypass
- **WHEN** Goverlay starts inside a Flatpak sandbox
- **THEN** automated host layer download and registration is skipped immediately to avoid host corruption

#### Scenario: Corrupted download prevention
- **WHEN** the downloaded archive or extracted library fails binary validation
- **THEN** the corrupt file is deleted immediately and no manifest file is generated

### Requirement: Upstream Update Detection
The system SHALL query the latest vkNemu release from the upstream GitHub repository during startup and detect when a new version is available by comparing the remote release tag against the locally installed version tag.

#### Scenario: Update available
- **WHEN** a newer release tag exists upstream than the tag stored in local variables
- **THEN** the system triggers an update download and replaces the local shared library and manifest

#### Scenario: Upstream unreachable
- **WHEN** GitHub API is unavailable or returns an error during startup
- **THEN** Goverlay uses existing local files without blocking application startup

### Requirement: Limiters Card UI Integration
Goverlay SHALL display dedicated controls for vkNemu inside a dedicated **Frame Limiter** sub-tab under the **Upscalers** section (`Upscalers` | `Frame Generation` | `Frame Limiter`), presenting 4 Radeon Chill-style profile cards (`Gaming`, `eSports`, `Mobile`, `Custom`), unified `Min FPS` (vkNemu) and `Max FPS` (MangoHud) sliders with numeric inputs, and vkNemu's idle throttling parameters and flow diagram directly below the sliders regardless of whether MangoHud Classic or Next is active.

#### Scenario: Control presentation
- **WHEN** the user views the **Frame Limiter** sub-tab under **Upscalers**
- **THEN** the panel displays a master toggle switch, 4 profile cards (`Gaming`, `eSports`, `Mobile`, `Custom`), coupled `Min FPS` / `Max FPS` sliders with numeric inputs, and the vkNemu section containing Timeout, Input device selector, Resume delay, and Cap on Unfocus toggle directly below

#### Scenario: Disabled state dimming
- **WHEN** the vkNemu master toggle switch is turned off
- **THEN** the vkNemu parameter controls (Idle FPS, Timeout, Input, Unfocus) are disabled and visually dimmed

#### Scenario: Accessible under MangoHud Next
- **WHEN** the user has MangoHud Next selected as the active MangoHud engine and opens **Upscalers → Frame Limiter**
- **THEN** the profile cards, Min/Max FPS sliders, vkNemu controls, and flow diagram remain visible and editable even though MangoHud Classic's Performance tab is hidden

### Requirement: Radeon Chill-Style Profile Cards with Monitor Refresh Rate Auto-Tuning
The **Frame Limiter** sub-tab SHALL display 4 icon-and-label profile cards (`Gaming`, `eSports`, `Mobile`, `Custom`) tuned to the primary monitor's refresh rate `R` (fallback `60 Hz`): `Gaming` (`max(30, round(R/2))`–`R`, 5s timeout), `eSports` (`max(30, R-3)`–`max(30, R-3)`, 15s timeout), `Mobile` (`20`–`40`, 3s timeout), and `Custom` (auto-selected on manual edits). Each preset card SHALL display its computed FPS range subtitle.

#### Scenario: Preset cards adapt to detected monitor refresh rate
- **WHEN** the user opens **Upscalers → Frame Limiter** on a 144 Hz display
- **THEN** the `Gaming` card displays `72–144 FPS`, `eSports` displays `141–141 FPS`, and `Mobile` displays `20–40 FPS`

#### Scenario: Refresh rate detection falls back safely to 60 Hz
- **WHEN** the primary display refresh rate cannot be detected or is outside `30..360 Hz`
- **THEN** the system uses `60 Hz` as the baseline (`Gaming` `30–60 FPS`, `eSports` `57–57 FPS`, `Mobile` `20–40 FPS`)

#### Scenario: Selecting a profile card applies Min FPS, Max FPS, and idle parameters
- **WHEN** the user clicks the `eSports` profile card
- **THEN** the system sets `Min FPS` and `Max FPS` to `max(30, R-3)`, sets idle timeout to `15s`, delay to `0ms`, wake input to `all`, unfocused cap to enabled, and highlights the `eSports` card

#### Scenario: Manual edits automatically switch highlight to Custom
- **WHEN** the user adjusts Min FPS, Max FPS, or idle timeout to values that do not match `Gaming`, `eSports`, or `Mobile`
- **THEN** the active profile highlight automatically moves to `Custom`

### Requirement: Unified Min FPS and Max FPS Sliders with MangoHud Synchronization
The **Frame Limiter** sub-tab SHALL provide coupled `Min FPS` (`10..300`, vkNemu `VKNEMU_IDLE_FPS`) and `Max FPS` (`0..300`, `0 = Unlimited`, active MangoHud engine `fps_limit`) sliders paired with direct numeric inputs. When `Max FPS > 0`, raising `Min` above `Max` SHALL raise `Max` to match, and lowering `Max` below `Min` SHALL lower `Min`. When MangoHud is disabled (`GOVERLAY_MANGOHUD=0`) and `Max FPS > 0`, a discrete warning SHALL appear below the `Max FPS` slider.

#### Scenario: Adjusting Max FPS updates active MangoHud engine limit
- **WHEN** the user changes `Max FPS` via slider or numeric input to `120`
- **THEN** the system updates `fps_limit` in MangoHud Classic (`MangoHud.conf`) or `FpsLimit` in MangoHud Next depending on the active engine

#### Scenario: Min and Max sliders stay coupled like Radeon Chill
- **WHEN** `Max FPS` is `100` and the user raises `Min FPS` to `120`
- **THEN** `Max FPS` automatically rises to `120`
- **WHEN** `Min FPS` is `120` and the user lowers `Max FPS` to `90`
- **THEN** `Min FPS` automatically lowers to `90`

#### Scenario: Discrete warning shown when MangoHud is disabled
- **WHEN** MangoHud is disabled in the active profile (`GOVERLAY_MANGOHUD=0`) and `Max FPS > 0`
- **THEN** a discrete warning label appears beneath the `Max FPS` slider advising the user to enable MangoHud in the Profile Hub

### Requirement: Configuration Persistence
The system SHALL persist all vkNemu user preferences to Goverlay configuration files and restore them when loading global or per-game configurations.

#### Scenario: Saving preferences
- **WHEN** the user changes vkNemu settings and saves configuration
- **THEN** the values for enabled state, idle FPS, timeout, unfocused cap, input mode, and delay are written to the active configuration profile

#### Scenario: Per-game configuration loading
- **WHEN** the user switches between games or global profile
- **THEN** the vkNemu UI controls update to reflect the selected profile's saved settings

### Requirement: Launch Environment Variable Injection
Goverlay SHALL inject vkNemu environment variables into game launch commands and test executions when the feature is enabled in the active profile.

#### Scenario: Enabled launch environment
- **WHEN** vkNemu is enabled in the active configuration and a game or preview is launched
- **THEN** `VKNEMU=1` along with configured `VKNEMU_IDLE_FPS`, `VKNEMU_TIMEOUT`, `VKNEMU_UNFOCUSED`, and `VKNEMU_INPUT` environment variables are prepended to the command line

#### Scenario: Disabled launch environment
- **WHEN** vkNemu is disabled in the active configuration
- **THEN** `DISABLE_VKNEMU=1` or omitting `VKNEMU=1` ensures the layer remains inactive
