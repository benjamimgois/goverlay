# Design

## Context

See `proposal.md` for motivation and the full list of `vkPost 0.9.1` options. The `vkPost` tab currently has 3 sub-tabs (`Built-in Effects`, `ReShade FX`, `Hotkeys, OSD & Bypass`), a persistent horizontal `Effect Pipeline` bar, `fx_` collision-safe ReShade shader keys, and `FCustomFxDefinitions` preservation (landed in commit `3ccd394`).

## Goals / Non-Goals

**Goals:**
- Achieve complete `vkPost 0.9.1` config key parity in `overlay_config.pas` and `vkpost_tab.pas` without adding a fourth sub-tab or breaking existing `vkPost.conf` files.
- Keep `SaveVkPostConfig` / `LoadVkPostConfig` backward-compatible with pre-0.9.0 configs by using upstream `vkPost 0.9.1` defaults.

**Non-Goals:**
- Changing `bgmod.lpr`, `optiscaler_update.pas`, or the `vkPost` installer (already aligned with `vkPost 0.9.1`).
- Adding a full ReShade `.ini` preset editor (users attach existing `.ini` files created by ReShade or manually; `vkPost` reloads them live).

## Decisions

### 1. Exact `TVkPostSettings` defaults and ranges (`vkPost 0.9.1`)
- `RcasEnabled: Boolean` (False), `RcasSharpness: Double` (0.8, range `0.0..1.0`), `RcasDenoise: Boolean` (False).
- `GrainEnabled: Boolean` (False), `GrainIntensity: Double` (0.25, range `0.0..1.0`), `GrainSize: Double` (1.5, range `1.0..4.0`), `GrainColored: Boolean` (False).
- `VignetteEnabled: Boolean` (False), `VignetteStrength: Double` (0.4, range `0.0..1.0`), `VignetteRadius: Double` (0.6, range `0.0..1.0`), `VignetteSoftness: Double` (0.6, range `0.01..2.0`).
- `ShowTimings: Boolean` (False), `TimingsKey: string` (`''`).
- `RemoteControl: Boolean` (True), `ShaderCache: Boolean` (True).
- `ReshadeDefines: string` (`''`).
- Always emit `rcas*`, `grain*`, `vignette*`, `showTimings`, `remoteControl`, `shaderCache` in `SaveVkPostConfig`; emit `timingsKey` and `reshadeDefines` when non-empty (matching upstream `vkPost.conf` conventions).
- In `LoadVkPostConfig`, treat values ending with `.fx` OR `.ini` as `Settings.ReshadeEffects` entries (instead of only `.fx`).

### 2. Technique discovery (`ParseReshadeFxTechniquesFromText` / `ParseReshadeFxTechniques`)
- Scan `.fx` source text ignoring line comments (`//`) and block comments (`/* ... */`).
- Match declarations of the form `technique <Identifier>` (optionally followed by `< ... >` annotations before `{`).
- Skip techniques whose annotation block declares `hidden = true` (case-insensitive), matching `vkPost 0.9.0`'s hidden technique behavior.
- Return `TStringArray` in declaration order.
- In `TVkPostTabHelper`, maintain `FSelectedFxTechniques: TStringList` (`NameValueSeparator := '='`, mapping `RelPath -> TechniqueName`).
  - When building `S.ReshadeEffects` in `SaveConfig`, if a shader in `FEnabledFxRelPaths` has a non-empty selected technique that differs from `(default)` (or the first declared technique), emit `fx_<BaseName> = "<Technique>@<FullPath>"`; otherwise emit the plain relative path as before.
  - When loading `SavedFx` in `LoadConfig`, if the value contains `@` before the path (e.g., `MyTech@/path/to/Shader.fx`), split it into `TechName` and `FxPath`, match `FxPath` against `FAllFxRelPaths`, and record `RelPath=TechName` in `FSelectedFxTechniques`.

### 3. Built-in Effects rows (`vkpost_tab.pas`)
- Expand `FBuiltinRows: array[0..7]` to `array[0..10]`:
  - `0: CAS`, `1: RCAS`, `2: DLS`, `3: FXAA`, `4: SMAA`, `5: Deband`, `6: Color`, `7: Film Grain`, `8: Vignette`, `9: LUT`, `10: Depth Capture`.
- Put primary slider directly in the row header (`RCAS` sharpness, `Film Grain` intensity, `Vignette` strength) and remaining controls inside each row's collapsible `Advanced ▾` drawer (`rcasDenoise`; `grainSize` + `grainColored`; `vignetteRadius` + `vignetteSoftness`) to preserve the compact layout of the tab.
- Update `IsBuiltinEffectOn`, `SetBuiltinEffectSwitch`, `OnBuiltinSwitchChange`, `SyncPipelineFromToggles`, and `PipelinePBPaint` (assigning `rcas` cyan/teal like `cas`/`dls`, `grain` and `vignette` amber/gold like `color`/`deband`/`lut`).

### 4. Hotkeys, OSD & Behavior controls (`vkpost_tab.pas`)
- In the **OSD & Bypass** card, add `Show GPU Timings` (`FOsdTimingsSwitch`) and `Timings Key` (`FTimingsKeyBtn` reusing the existing hotkey capture mechanism).
- In the **Hotkeys & Behavior** card, add `Remote Control` (`FRemoteControlSwitch`) and `Shader Cache` (`FShaderCacheSwitch`).
- Update `ReflowHotkeys`, `LoadConfig`, and `SaveConfig`.

### 5. ReShade FX `reshadeDefines`, `.ini` presets, and `Technique` dropdown (`vkpost_tab.pas`)
- Add `FReshadeDefinesEdit` near `FIncPathEdit` / `FTexPathEdit` (in the search paths / advanced footer of the `ReShade FX` sub-tab).
- Add `FAddPresetBtn` (`Add Preset (.ini)...`) opening a `TOpenDialog` filtered to `*.ini`. When chosen, add `preset_<SanitizedBaseName> = "<FileName>"` to `FCustomFxDefinitions` and `preset_<SanitizedBaseName>` to `FPipelineEffects`, rebuild chips, and auto-save.
- In the right-hand `Shader Settings` pane, when `Length(Techniques) > 1`, show a `Technique:` `TComboBox` populated with `(default)` (or the first technique) and all parsed non-hidden techniques. Changing the selection updates `FSelectedFxTechniques` and auto-saves.

## Risks / Trade-offs

- **Windows/Unix paths containing `@` in filenames**: Mitigated by only splitting `Tech@Path` when `@` appears before any `/` (`Pos('@', Val) < Pos('/', Val)`) and the prefix contains no whitespace/slashes.
- **Vertical density in `Built-in Effects`**: Mitigated by putting secondary controls (`rcasDenoise`, `grainSize`, `grainColored`, `vignetteRadius`, `vignetteSoftness`) inside collapsible `Advanced ▾` drawers, matching `CAS` and `SMAA`.
