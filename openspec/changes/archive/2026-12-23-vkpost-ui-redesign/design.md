# Design

## Context

See `proposal.md` for motivation and visual defects identified by `ui-qa-auditor`. The approved interactive mockup lives at `vkpost_ui_mockup.html` in the conversation artifact directory.

## Architecture

```text
+-----------------------------------------------------------------------+
|  METHOD:  ( ) NONE  |  ( ) ReShade  |  ( ) vkBasalt  |  (o) [SVG]vkPost|
+-----------------------------------------------------------------------+
|  [Built-in Effects] [ReShade FX (N)] [Hotkeys, OSD & Bypass]          |
|  +-----------------------------------------------------------------+  |
|  | Active sub-tab content (themed cards, TToggleSwitch, sliders)   |  |
|  +-----------------------------------------------------------------+  |
+-----------------------------------------------------------------------+
|  EFFECT PIPELINE (persistent across all 3 sub-tabs)        [ Sync ]   |
|  [1. smaa <- -> x] [2. cas <- -> x] [3. deband <- -> x] [4. Vibrance] |
+-----------------------------------------------------------------------+
```

## Decisions

### 1. 3-Sub-Tab `TPageControl` + Persistent Effect Pipeline Bar
- Replace the 5-card vertical wall in `vkpost_tab.pas` with a `TPageControl` styled via `ApplyTabBarStyleSheet` (`themeunit.pas`) containing 3 sub-tabs:
  1. **Built-in Effects**: `TToggleSwitch` + `TTrackBar` sliders + cyan `CLR_TEXT_ACCENT` numeric readouts, with inline expandable `Advanced ▾` drawers for secondary params (`CAS` anti-halo/denoise/luma-only, `FXAA` edge/edge-min, `SMAA` depth-thresh/steps/diag/corner, `Deband` avg/max/mid diff, `Color Grading` 2×3 full-name slider grid, `Depth Capture` flags/multiplier/far plane).
  2. **ReShade FX**: Full-width `Include Path` / `Texture Path` edits + responsive 50/50 split:
     - Left: Live search filter + scrollable list of `.fx` shader rows rendered with `TToggleSwitch` (active count badge in sub-tab title).
     - Right: **Dynamic Shader Settings pane** showing parsed `uniform` controls for the selected `.fx` shader, `↻ Reset` button, and a live `vkPost.conf` preview line.
  3. **Hotkeys, OSD & Bypass**: Clean responsive grid with `≥115px` unclipped dropdowns (`Mode` as `Press │ Hold` segmented pill or wide combo, `OSD Position` `≥130px`), `TToggleSwitch` booleans, `Split Position` slider, and full-width `Screenshot Dir` / `Bypass Apps` edits.
- Pin a **persistent Effect Pipeline card** (`Height ~76px`) below the `TPageControl`, displaying reorderable horizontal pill chips (built-in neutral vs ReShade `.fx` cyan-accented) with `←` / `→` / `✕` buttons and a `Sync` button. Toggling any built-in or `.fx` shader adds/removes its chip live; clicking `✕` turns its toggle off.
- Remove the raw `[section]` Presets text editor tab while preserving `S.PresetsRaw` untouched on `LoadConfig` / `SaveConfig` round-trip.

### 2. ReShade `.fx` Uniform Metadata Parser
- Implement `ParseReshadeFxUniforms(const AFxPath: string): TVkPostFxUniformArray` (in a focused helper unit `vkpost_fx_parser.pas` or `overlay_config.pas`) scanning `uniform <type> <name> < ... > = <default>;` blocks.
- Supported types: `float`, `int`, `bool`, `float2`, `float3`.
- Supported annotations: `ui_label`, `ui_tooltip`, `ui_category`, `ui_type` (`slider`/`combo`/`radio`), `ui_min`, `ui_max`, `ui_step`, `ui_items` (null-separated `\0` list in ReShade FX).
- Fallback: when a shader has no editable uniforms, show a clean muted message (`"No configurable uniforms declared in this shader."`).
- Writing back: changing any control updates `ReshadeUniforms` (`Key=Value` or `Key=r,g,b`) and triggers `SaveConfig` so `vkPost` live-reloads immediately.

### 3. High-Res `vkPost` Wordmark Lockup
- Rasterize `/home/benjamim/Imagens/vkpost/vkPostLogo.svg` at crisp high DPI and compose a horizontal lockup PNG (`icon + bold "vkPost" wordmark`, height `140px`, transparent RGBA) at `assets/icons/method_vkpost.png` matching `method_reshade.png` and `method_vkbasalt.png`.
- Update `LogoW_VkPost := 110` in `reshade_tab.pas` so all 3 tool lockups have balanced visual weight.

### 4. Theme Token Alignment & Mnemonic Escaping
- Replace hardcoded `RGBToColor(32, 34, 42)` with `DARK_CARD_BG` (`$002E1E1A`) / `LightBackgroundColor` and attach `SubCardPaint` on every card panel.
- Call `StyleInputControl` on all `TEdit`/`TComboBox`/`TSpinEdit`/`TFloatSpinEdit`, `StyleActionButton`/`StyleBitBtnTheme` on all `TBitBtn`, and `ApplyModernScrollBarStylesheet` on scrollable containers.
- Escape every literal `&` as `&&` (or set `ShowAccelChar := False`) in `vkpost_tab.pas` and `reshade_tab.pas` (`Native && Proton`).
- Make `TVkPostTabHelper.UpdateTheme` recursively re-theme all labels, inputs, buttons, toggles, sliders, tab bar, and pipeline chips on Dark/Light toggle.

## Risks / Trade-offs

- **[Complex `.fx` preprocessor directives / unusual uniform syntax]** → Parser is strictly best-effort, never crashes or blocks shader activation, and safely skips malformed blocks while preserving existing raw `ReshadeUniforms` entries.
- **[Vertical height on smaller screens (e.g. 720p)]** → Scrollable `TScrollBox` inside `Built-in Effects` and `ReShade FX` keeps the persistent `Effect Pipeline` bar anchored and accessible without clipping.
