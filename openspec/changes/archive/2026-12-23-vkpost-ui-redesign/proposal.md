# Proposal

## Why

The initial `vkpost_tab.pas` UI stacks 5 fixed-height cards using raw, unstyled Qt6 controls with hardcoded backgrounds (`RGBToColor(32, 34, 42)` instead of `DARK_CARD_BG`), unescaped `&` mnemonics (`Hotkeys_Behavior`, `OSD_Bypass`, `Effect Pipeline_Presets`, `Native_Proton`), truncated dropdowns (`pres`, `col`), a misaligned `Uniform Overrides` label, a small 42px icon-only `vkPost` logo in the `Method` bar, and raw-text `Presets` / `Uniform Overrides` editors that are unintuitive compared to Goverlay's native sliders and toggles.

## What Changes

- Redesign `vkpost_tab.pas` using native Goverlay theme tokens from `themeunit.pas` (`DARK_CARD_BG`, `SubCardPaint`, `StyleInputControl`, `StyleActionButton`, `StyleBitBtnTheme`, `ApplyTabBarStyleSheet`, `ApplyModernScrollBarStylesheet`, `TToggleSwitch`, `TTrackBar` with cyan `CLR_TEXT_ACCENT` readouts) with full Dark/Light `UpdateTheme` support.
- Organize controls into **3 clean sub-tabs** (`Built-in Effects` | `ReShade FX` | `Hotkeys, OSD & Bypass`), removing the separate raw-text `Presets` editor tab while silently preserving any existing `[section]` preset blocks in `vkPost.conf` on round-trip.
- Anchor a **persistent horizontal Effect Pipeline bar** below the sub-tabs (always visible across all 3 sub-tabs, reorderable chips `←` / `→` / `✕` + `Sync`, two-way live-synced with built-in and `.fx` toggles).
- Upgrade `Built-in Effects` to `TToggleSwitch` + sliders + expandable **`Advanced ▾`** drawers (`CAS`, `DLS`, `FXAA`, `SMAA`, `Deband`, `Color Grading` 2×3 full-name slider grid, `Color LUT`, `Depth Capture`).
- Upgrade `ReShade FX` to **`TToggleSwitch` `.fx` shader toggles** (matching `vkBasalt`) with live search filter, active count badge, and a **dynamic Shader Settings pane** that parses `.fx` `uniform` metadata to render native `TTrackBar` sliders (`float`/`int`), `TToggleSwitch` (`bool`), `TComboBox` (`combo`), and 3-channel R/G/B sliders (`float3`) with a `Reset` button and live auto-save.
- Replace `assets/icons/method_vkpost.png` with a high-resolution **SVG icon + `vkPost` wordmark lockup** rendered from `/home/benjamim/Imagens/vkpost/vkPostLogo.svg` (`LogoW_VkPost := 110`).
- Fix all unescaped `&` mnemonics (`&&` or `ShowAccelChar := False`) in `vkpost_tab.pas` and `reshade_tab.pas` (`Native && Proton`).

## Non-goals

- Changing `bgmod.lpr`, `optiscaler_update.pas` runtime provisioning, or `vkPost.conf` file format semantics.
- Adding a visual `[section]` preset creator in this iteration (existing preset blocks are preserved silently).

## Capabilities

### Modified Capabilities
- `vkpost-post-processing`: Adds UI requirements for the 3-sub-tab layout, persistent Effect Pipeline bar, built-in sliders with progressive disclosure, dynamic ReShade `.fx` uniform controls, and theme/mnemonic alignment.
- `reshade-post-processing`: Updates the `vkPost` Method bar lockup specification (high-res SVG icon + wordmark, `LogoW_VkPost := 110`) and `Native & Proton` escaping.

## Impact

- Assets: `assets/icons/method_vkpost.png` (generated from `/home/benjamim/Imagens/vkpost/vkPostLogo.svg`).
- UI & Helpers: `vkpost_tab.pas`, `reshade_tab.pas`, `goverlay.lpi` (if a helper unit `vkpost_fx_parser.pas` is extracted).
- Tests: `tests/logic/logic_test_cases.pas` (parser tests), `tests/gui/gui_test_cases.pas` (3-sub-tab, persistent pipeline, mnemonic, and theme checks).
