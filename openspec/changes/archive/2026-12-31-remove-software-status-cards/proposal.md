# Proposal

## Why

The bottom `Software Status` cards in **OptiScaler** (`FOsStatusCard`), **Frame Interpolation** (`FLsStatusCard`), and **ReShade / Post-Processing** (`FStatusCard`) consume 126–195px of vertical space, collide visually with the floating bottom-right dock (`[≡ | Preview | ✓ Apply]`), duplicate version/status reporting already centralized on the **Home** tab, and mix method-specific functional controls (`optversionComboBox`, `nvngx_dlssnr.dll`, `Lossless.dll`, `lsfg-vk Assistant`, `HelixSR License`) with passive status rows. **Frame Limiter** already hides `FFrameLimiterStatusCard`.

## What Changes

- **Hide bottom `Software Status` cards** across all three tabs (`FOsStatusCard`, `FLsStatusCard`, and `FStatusCard` set `Visible := False`), reclaiming 126–170px of vertical height per tab for active configuration controls. Passive version/status reporting remains centralized on the **Home** tab.
- **OptiScaler (`optiscaler_tab.pas`, `overlayunit.pas`)**:
  - Add a **compact `Build` bar card** directly below `Method` (visible only when the `OptiScaler` method is active) containing the build/channel combobox (`optversionComboBox`: Stable / Nightly / Custom Build), compact `Update` button (`updateBitBtn` / `checkupdBitBtn`), `In-game menu configuration only` toggle (`FUnmanagedIniToggle`), inline update progress (`updateProgressBar` / `updatestatusLabel`), and the Custom Build companion-library note (`FOsCustomInfoLbl`) when `Custom Build` is selected.
  - Relocate **`Select nvngx_dlssnr.dll...`** (`FDlssNrModelDllBrowseBtn` + status indicator/path) into the top row of the **DLSS-NR** configuration card (visible only when `DLSS-NR` is active).
  - Relocate **`View License`** (`FOsHelixLicenseBtn`) into the header of the **HelixSR** configuration card (visible only when `HelixSR` is active).
- **Frame Interpolation (`lossless_scaling_tab.pas`)**:
  - Relocate the **Lossless Scaling DLL row** (`FLsDllPathEdit` + `FLsBrowseDllBtn` + optional/required indicator) into the `Frame Generation` card when **LSFG-VK** or **MAKO** is active (preserving optional-DLL semantics for `mako-fg` + `mako`/`native`).
  - Relocate **`lsfg-vk Assistant`** (`FLsLsfgAssistantBtn`) alongside the DLL row for **LSFG-VK** only.
  - Show the short Wayland note (`Wayland envvar is disabled with MAKO`) inline under **MAKO** only.
  - Show **no** Lossless DLL or Assistant controls when **AFMF** is active, giving 100% of reclaimed space to AFMF cards.
- **ReShade / Post-Processing (`reshade_tab.pas`)**:
  - Hide `FStatusCard` cleanly — no unique functional controls remain there, so all ~126px freed go directly to `Shaders`, `vkBasalt`, and `vkPost`.

## Capabilities

### New Capabilities
<!-- None; all changes modify existing tab layout and runtime UI specifications. -->

### Modified Capabilities
- `optiscaler-options-layout`: Add the compact `Build` bar below `Method` for `OptiScaler` and hide `FOsStatusCard`, reclaiming vertical height for `Options`.
- `dlss-nr-runtime-management`: Move DLSS-NR `Model DLL` selection/readiness indicator into the DLSS-NR options card while keeping version reporting centralized on Home.
- `helixsr-runtime-management`: Relocate the `View License` button into the HelixSR options card header.
- `lossless-scaling-config`: Hide `FLsStatusCard` and relocate `Lossless.dll` path, Browse button, `lsfg-vk Assistant`, and MAKO Wayland note contextually into `LSFG-VK`/`MAKO` cards (omitted under `AFMF`).
- `reshade-post-processing`: Hide `FStatusCard` and reclaim its vertical height for `Shaders`, `vkBasalt`, and `vkPost`.

## Impact

- **UI files**: `optiscaler_tab.pas`, `overlayunit.pas`, `lossless_scaling_tab.pas`, `reshade_tab.pas`.
- **Tests**: `tests/gui/gui_test_cases.pas` (update assertions referencing `FOsStatusCard`/`FLsStatusCard`/`FStatusCard` visibility or layout and add coverage for the new contextual placements).
- **Non-goals**: No changes to `home_tab.pas` status/update logic, config file formats, or `bgmod` runtime scripts.
