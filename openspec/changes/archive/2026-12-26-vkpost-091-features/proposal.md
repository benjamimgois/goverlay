# Proposal

## Why

`vkPost` v0.9.0/v0.9.1 introduced three new built-in effects (`rcas`, `grain`, `vignette`), GPU timing OSD controls (`showTimings`, `timingsKey`), behavior switches (`remoteControl`, `shaderCache`), global ReShade preprocessor defines (`reshadeDefines`), ReShade `.ini` presets as pipeline effects, and per-shader technique selection (`Technique@File.fx`). Exposing all v0.9.1 options in Goverlay brings full feature parity with upstream `vkPost` as requested in GitHub issue #529.

## What Changes

- **Config serialization & technique parsing (`overlay_config.pas`)**:
  - Extend `TVkPostSettings`, `InitDefaultVkPostSettings`, `SaveVkPostConfig`, and `LoadVkPostConfig` with `rcas` (`rcasSharpness`, `rcasDenoise`), `grain` (`grainIntensity`, `grainSize`, `grainColored`), `vignette` (`vignetteStrength`, `vignetteRadius`, `vignetteSoftness`), `showTimings`, `timingsKey`, `remoteControl`, `shaderCache`, and `reshadeDefines`.
  - Update `LoadVkPostConfig` to recognize both `.fx` shader entries and `.ini` ReShade preset entries as effect definitions.
  - Add `ParseReshadeFxTechniquesFromText` / `ParseReshadeFxTechniques` to discover non-hidden `technique <Name>` declarations inside `.fx` files.
- **Built-in Effects sub-tab (`vkpost_tab.pas`)**:
  - Add `RCAS` (AMD FSR 1 Sharpening), `Film Grain`, and `Vignette` built-in cards with `TToggleSwitch` toggles, `TTrackBar` sliders, and accent value readouts, plus pipeline chip styling and two-way sync.
- **Hotkeys, OSD & Bypass sub-tab (`vkpost_tab.pas`)**:
  - Add `Show GPU Timings` (`showTimings`) and `Timings Key` (`timingsKey` key-capture button) in the OSD card, and `Remote Control` (`remoteControl`) and `Shader Cache` (`shaderCache`) switches in the behavior/bypass area.
- **ReShade FX sub-tab (`vkpost_tab.pas`)**:
  - Add a `reshadeDefines` input field for comma-separated global preprocessor definitions.
  - Add an `Add Preset (.ini)...` button to attach `ReShadePreset.ini` files as pipeline effects (`preset_<BaseName> = "<Path>"`).
  - Add a `Technique` dropdown in the shader settings pane when the selected `.fx` file declares multiple techniques, persisting `Technique@<FullPath>` when a non-default technique is chosen.
- **Unit tests (`tests/logic/logic_test_cases.pas`)**:
  - Add round-trip serialization tests for all v0.9.1 keys, `.ini` presets, `Technique@File.fx` entries, and `ParseReshadeFxTechniquesFromText`.

## Capabilities

### New Capabilities

<!-- None -->

### Modified Capabilities

- `vkpost-post-processing`: Extend built-in effect serialization, ReShade FX paths/uniforms/presets/techniques, hotkeys/OSD/behavior options, Built-in Effects UI cards, and ReShade FX UI controls to full `vkPost 0.9.1` parity.

## Impact

- Config serialization & `.fx` technique parser: `overlay_config.pas`
- `vkPost` tab UI & pipeline controls: `vkpost_tab.pas`
- Unit tests: `tests/logic/logic_test_cases.pas`
