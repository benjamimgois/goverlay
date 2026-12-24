# Tasks

## 1. High-Res vkPost Wordmark Lockup and Mnemonic Fixes

- [x] 1.1 Generate high-resolution `assets/icons/method_vkpost.png` (height `140px`, transparent RGBA) combining `/home/benjamim/Imagens/vkpost/vkPostLogo.svg` with a crisp `vkPost` wordmark matching `method_reshade.png` and `method_vkbasalt.png`; verify dimensions and visual balance.
- [x] 1.2 Update `reshade_tab.pas` to set `LogoW_VkPost := 110`, escape `'Native && Proton'` (or disable `ShowAccelChar`), and ensure `Method` card reflow stays symmetric; verify clean compilation.

## 2. ReShade `.fx` Uniform Metadata Parser

- [x] 2.1 Implement `ParseReshadeFxUniforms` (in `vkpost_fx_parser.pas`, registered in `goverlay.lpi`, or inside `overlay_config.pas`) parsing `float`, `int`, `bool`, `float2`, `float3`, `ui_label`, `ui_tooltip`, `ui_category`, `ui_type`, `ui_min`, `ui_max`, `ui_step`, `ui_items`, and default values; verify with unit tests in `tests/logic/logic_test_cases.pas` covering `Deband.fx` / `Vibrance.fx`-style headers and shaders with no uniforms.

## 3. 3-Sub-Tab Architecture, Theme Tokens & Persistent Effect Pipeline

- [x] 3.1 Refactor `vkpost_tab.pas` to use a themed `TPageControl` (`ApplyTabBarStyleSheet`) with exactly 3 sub-tabs (`Built-in Effects`, `ReShade FX`, `Hotkeys, OSD & Bypass`), removing the raw `Presets` editor tab while preserving `PresetsRaw` silently in `LoadConfig`/`SaveConfig`.
- [x] 3.2 Implement the persistent horizontal `Effect Pipeline` card below the sub-tabs with reorderable chips (`←`, `→`, `✕`), built-in vs `.fx` visual distinction, `Sync` button, and two-way live sync with all built-in and `.fx` toggles.
- [x] 3.3 Apply `themeunit.pas` styling across all cards/widgets (`DARK_CARD_BG`, `SubCardPaint`, `StyleInputControl`, `StyleActionButton`, `StyleBitBtnTheme`, `ApplyModernScrollBarStylesheet`), escape all `&` captions (`&&` or `ShowAccelChar := False`), and recursively update themes in `UpdateTheme`.

## 4. Built-in Effects Sliders & Progressive Disclosure

- [x] 4.1 Rebuild the `Built-in Effects` sub-tab with `TToggleSwitch` + `TTrackBar` sliders + cyan `CLR_TEXT_ACCENT` readouts for `CAS`, `DLS`, `FXAA`, `SMAA`, `Deband`, `Color Grading` (2×3 full-name slider grid), `Color LUT`, and `Depth Capture`, placing secondary parameters inside inline collapsible `Advanced ▾` drawers.

## 5. ReShade FX Toggles & Dynamic Uniform Controls

- [x] 5.1 Rebuild the `ReShade FX` sub-tab with full-width `Include Path` / `Texture Path` edits, aligned 50/50 split headers, live text filter, active count badge on the sub-tab title, and `TToggleSwitch` rows for every `.fx` shader synced two-way with the persistent pipeline bar.
- [x] 5.2 Build the dynamic right-hand `Shader Settings` pane rendering native `TTrackBar`, `TToggleSwitch`, `TComboBox`, and R/G/B `float3` sliders from `ParseReshadeFxUniforms`, with `↻ Reset` button and live `vkPost.conf` auto-save.

## 6. Hotkeys, OSD & Bypass Sub-Tab Polish

- [x] 6.1 Rebuild the `Hotkeys, OSD & Bypass` sub-tab with unclipped dropdowns (`Mode` segmented `Press │ Hold` pill or `≥115px` combo, `OSD Position` `≥130px`), `TToggleSwitch` toggles, `Split Position` slider, and responsive full-width `Screenshot Dir` and `Bypass Apps` inputs.

## 7. Build, Test & Verification

- [x] 7.1 Update/add GUI tests in `tests/gui/gui_test_cases.pas` covering the 3 sub-tabs (no Presets tab), persistent pipeline visibility across sub-tabs, two-way `.fx`/built-in chip sync, dynamic uniform control rendering, and escaped `&` captions; build `goverlay` and run `logic_tests` and `gui_tests` and verify all new/affected checks pass.
