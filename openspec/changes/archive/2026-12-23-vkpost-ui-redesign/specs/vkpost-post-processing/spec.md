# Spec Delta

## ADDED Requirements

### Requirement: vkPost Three-Sub-Tab Layout and Persistent Effect Pipeline
The `vkPost` tab SHALL organize controls into exactly three sub-tabs (`Built-in Effects`, `ReShade FX`, and `Hotkeys, OSD & Bypass`), omitting any raw-text `Presets` editor tab while silently preserving existing `[section]` preset blocks in `vkPost.conf`. A persistent horizontal `Effect Pipeline` bar SHALL remain visible below the sub-tabs with two-way live sync to all built-in and `.fx` toggles.

#### Scenario: Switching between vkPost sub-tabs keeps Effect Pipeline visible
- **WHEN** the user navigates between `Built-in Effects`, `ReShade FX`, and `Hotkeys, OSD & Bypass`
- **THEN** the horizontal `Effect Pipeline` bar remains visible below the sub-tabs with reorderable chips (`←`, `→`, `✕`) and a `Sync` button.

#### Scenario: Two-way sync between toggles and Effect Pipeline chips
- **WHEN** the user toggles a built-in effect or `.fx` shader on or clicks `✕` on a pipeline chip
- **THEN** the pipeline bar updates immediately and removing a chip disables its corresponding toggle.

#### Scenario: Existing preset sections are preserved without a Presets tab
- **WHEN** `vkPost.conf` contains `[section]` preset blocks and the user edits controls in the redesigned UI
- **THEN** those `[section]` blocks are preserved intact on save without exposing a raw preset text editor tab.

### Requirement: vkPost Built-In Effects Sliders and Progressive Disclosure
The `Built-in Effects` sub-tab SHALL use `TToggleSwitch` toggles and `TTrackBar` sliders with cyan accent readouts for primary parameters (`CAS`, `DLS`, `FXAA`, `SMAA`, `Deband`, `Color Grading`, `Color LUT`, `Depth Capture`), hiding secondary parameters inside collapsible `Advanced ▾` drawers.

#### Scenario: Expanding Advanced drawer for CAS or SMAA
- **WHEN** the user clicks `Advanced ▾` on `CAS` or `SMAA`
- **THEN** secondary parameters (`Anti-Halo`, `Denoise`, `Luma Only`, or `Depth Threshold`, `Max Search Steps`, `Diag Steps`, `Corner Rounding`) expand inline without clipping.

#### Scenario: Color Grading displays readable full-name sliders
- **WHEN** the user views the `Color Grading` section
- **THEN** all six controls display full names (`Brightness`, `Contrast`, `Gamma`, `Saturation`, `Vibrance`, `Temperature`) as sliders rather than abbreviated spinboxes.

### Requirement: vkPost ReShade FX Toggles and Dynamic Uniform Controls
The `ReShade FX` sub-tab SHALL list available `.fx` shaders with `TToggleSwitch` toggles, a live text filter, and an active count badge. Selecting a shader SHALL parse its `uniform` metadata and dynamically render `TTrackBar` sliders (`float`/`int`), `TToggleSwitch` (`bool`), `TComboBox` (`combo`), or 3-channel R/G/B sliders (`float3`) with a `Reset` button and live auto-save.

#### Scenario: Selecting a shader with editable uniforms
- **WHEN** the user clicks a shader such as `Deband.fx` or `Vibrance.fx` in the `.fx` list
- **THEN** the right pane parses its `uniform` declarations and renders matching native slider, toggle, combo, or R/G/B controls using `ui_label` and `ui_tooltip` metadata.

#### Scenario: Resetting shader uniforms restores defaults
- **WHEN** the user clicks `Reset` in the `Shader Settings` pane
- **THEN** all displayed uniform controls revert to their declared default values and `vkPost.conf` updates automatically.

### Requirement: vkPost Theme Token Alignment and Mnemonic Escaping
All `vkpost_tab.pas` cards, inputs, combos, buttons, scrollbars, and sub-tabs SHALL use `themeunit.pas` styling tokens (`DARK_CARD_BG`, `SubCardPaint`, `StyleInputControl`, `StyleActionButton`, `StyleBitBtnTheme`, `ApplyTabBarStyleSheet`, `ApplyModernScrollBarStylesheet`) and re-theme dynamically on Dark/Light switch. All literal `&` characters in captions SHALL be escaped as `&&` or have `ShowAccelChar := False`.

#### Scenario: Switching between Dark and Light themes
- **WHEN** the user toggles Goverlay's theme between Dark and Light while the `vkPost` tab is active
- **THEN** all cards, inputs, sliders, buttons, sub-tabs, and pipeline chips update consistently without hardcoded color seams or clipped text.

#### Scenario: No accidental Qt6 mnemonic underlines
- **WHEN** card titles and subtitles containing `&` render under Qt6
- **THEN** labels display `&` literally (e.g. `Hotkeys & Behavior`, `OSD & Bypass`, `Native & Proton`) instead of underscores.
