# Tasks

## 1. Config Serialization & Technique Parser (`overlay_config.pas`)

- [x] 1.1 Extend `TVkPostSettings` and `InitDefaultVkPostSettings` with `rcas` (`RcasEnabled`, `RcasSharpness`, `RcasDenoise`), `grain` (`GrainEnabled`, `GrainIntensity`, `GrainSize`, `GrainColored`), `vignette` (`VignetteEnabled`, `VignetteStrength`, `VignetteRadius`, `VignetteSoftness`), `ShowTimings`, `TimingsKey`, `RemoteControl`, `ShaderCache`, and `ReshadeDefines` using `vkPost 0.9.1` defaults. Verify declarations compile cleanly.
- [x] 1.2 Update `SaveVkPostConfig` and `LoadVkPostConfig` to round-trip all new v0.9.1 keys and treat both `.fx` and `.ini` paths (including `Technique@Path`) as `ReshadeEffects` entries. Verify via unit tests in `tests/logic/logic_test_cases.pas`.
- [x] 1.3 Add `ParseReshadeFxTechniquesFromText` and `ParseReshadeFxTechniques` in `overlay_config.pas` (skipping `hidden = true` techniques and comments). Verify with a unit test covering multiple techniques, comments, and a hidden technique.

## 2. Built-In Effects Cards: RCAS, Film Grain & Vignette (`vkpost_tab.pas`)

- [x] 2.1 Expand `FBuiltinRows` to `array[0..10]` and add `RCAS`, `Film Grain`, and `Vignette` rows with `TToggleSwitch`, primary `TTrackBar` slider, and collapsible `Advanced ▾` drawers for secondary parameters (`rcasDenoise`, `grainSize`, `grainColored`, `vignetteRadius`, `vignetteSoftness`). Verify `ReflowBuiltins` and `UpdateBuiltinReadouts` handle all 11 rows without clipping.
- [x] 2.2 Update `IsBuiltinEffectOn`, `SetBuiltinEffectSwitch`, `OnBuiltinSwitchChange`, `SyncPipelineFromToggles`, `LoadConfig`, `SaveConfig`, and `PipelinePBPaint` so `rcas`, `grain`, and `vignette` sync bidirectionally with pipeline chips. Verify chip colors and labels render cleanly in Dark and Light themes.

## 3. Hotkeys, OSD & Behavior Controls (`vkpost_tab.pas`)

- [x] 3.1 Add `Show GPU Timings` (`FOsdTimingsSwitch`) and `Timings Key` (`FTimingsKeyBtn` with hotkey capture) to the OSD card, and `Remote Control` (`FRemoteControlSwitch`) and `Shader Cache` (`FShaderCacheSwitch`) to the Behavior card, updating `ReflowHotkeys`, `LoadConfig`, and `SaveConfig`. Verify controls reflow cleanly and persist to `vkPost.conf`.

## 4. ReShade FX Controls: Defines, `.ini` Presets & `Technique@File.fx` (`vkpost_tab.pas`)

- [x] 4.1 Add the `reshadeDefines` edit field (`FReshadeDefinesEdit`) and `Add Preset (.ini)...` button (`FAddPresetBtn`) storing `preset_<BaseName> = "<Path>"` in `FCustomFxDefinitions` and `FPipelineEffects`. Verify added `.ini` presets appear as pipeline chips and persist across reload.
- [x] 4.2 Add `FSelectedFxTechniques: TStringList` and a `Technique:` `TComboBox` in the `Shader Settings` pane when a selected `.fx` file declares multiple non-hidden techniques, emitting `Technique@<FullPath>` on save and parsing it back on load (only splitting `@` before `/`). Verify single-technique shaders hide the dropdown and multi-technique shaders persist the selected technique.

## 5. Unit Tests & Build Verification

- [x] 5.1 Add unit tests in `tests/logic/logic_test_cases.pas` covering `rcas`/`grain`/`vignette`, `showTimings`/`timingsKey`, `remoteControl`/`shaderCache`, `reshadeDefines`, `.ini` preset entries, `Technique@File.fx`, and `ParseReshadeFxTechniquesFromText`.
- [x] 5.2 Run `make goverlay` and `make test-logic` and verify compilation succeeds with zero errors and all `vkPost` tests pass.

## Workflow follow-up

- Review and archive the change once verified.
