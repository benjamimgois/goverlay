# Spec Delta

## MODIFIED Requirements

### Requirement: vkPost Built-In Effects Sliders and Progressive Disclosure
The `Built-in Effects` sub-tab SHALL group all 11 built-in rows under 4 lightweight category headers (`Sharpening`, `Anti-Aliasing`, `Color & Tone`, `Film & Engine`) without filter pills. Disabled rows SHALL collapse to a compact row showing only the toggle, name, and a 1-line description; enabled rows SHALL auto-expand with a `3px` category-colored left accent stripe, revealing their primary controls, `Advanced ▾` drawer, or `Color Grading` slider grid.

#### Scenario: Expanding Advanced drawer for CAS or SMAA
- **WHEN** the user clicks `Advanced ▾` on `CAS` or `SMAA`
- **THEN** secondary parameters (`Anti-Halo`, `Denoise`, `Luma Only`, or `Depth Threshold`, `Max Search Steps`, `Diag Steps`, `Corner Rounding`) expand inline without clipping.

#### Scenario: Color Grading displays readable full-name sliders
- **WHEN** the user enables `Color Grading` and views its expanded grid
- **THEN** all six controls display full names (`Brightness`, `Contrast`, `Gamma`, `Saturation`, `Vibrance`, `Temperature`) as sliders with no label/slider overlap.

#### Scenario: Configuring RCAS, Film Grain, and Vignette controls
- **WHEN** the user toggles `RCAS`, `Film Grain`, or `Vignette` on in `Built-in Effects` and adjusts their sliders or switches
- **THEN** each effect appears in the `Effect Pipeline` bar with two-way sync and `vkPost.conf` updates immediately with the chosen parameters.

#### Scenario: Disabled effects collapse cleanly and active effects expand with category accent
- **WHEN** a built-in effect toggle (including `Color Grading`, `RCAS`, `Film Grain`, or `Vignette`) is OFF and then switched ON
- **THEN** the row collapses to toggle, name, and 1-line summary when OFF, and expands to reveal its controls with a `3px` category-colored left border when ON.

### Requirement: vkPost ReShade FX Toggles and Dynamic Uniform Controls
The `ReShade FX` sub-tab SHALL place `Include Path`, `Texture Path`, and `Defines` inside a collapsible `Paths & Defines ▾` bar (collapsed by default), use a 2-line left header (`Available .fx Shaders` with `+ Preset (.ini)` on line 1 and full-width filter below), and prevent long shader names from colliding with `↻ Reset`. Selecting a shader SHALL parse its uniforms and techniques with dynamic controls, `Reset`, and live auto-save.

#### Scenario: Selecting a shader with editable uniforms
- **WHEN** the user clicks a shader such as `Deband.fx` or `Vibrance.fx` in the `.fx` list
- **THEN** the right pane parses its `uniform` declarations and renders matching native slider, toggle, combo, or R/G/B controls using `ui_label` and `ui_tooltip` metadata.

#### Scenario: Resetting shader uniforms restores defaults
- **WHEN** the user clicks `Reset` in the `Shader Settings` pane
- **THEN** all displayed uniform controls revert to their declared default values and `vkPost.conf` updates automatically.

#### Scenario: Picking a technique for a multi-technique shader
- **WHEN** the user selects a `.fx` file that declares multiple non-hidden techniques
- **THEN** the right pane displays a `Technique` dropdown populated with those techniques and persists `Technique@<FullPath>` when a non-default technique is chosen.

#### Scenario: Toggling Paths & Defines drawer
- **WHEN** the user opens the `ReShade FX` tab and clicks `Paths & Defines ▾`
- **THEN** the drawer starts collapsed to maximize shader list height and expands inline to reveal `Include Path`, `Texture Path`, and `Defines`.

### Requirement: vkPost Theme Token Alignment and Mnemonic Escaping
All `vkpost_tab.pas` controls—including all 11 built-in rows (`0..10`) and the `Hotkeys & Behavior` 2×2 toggle grid—SHALL use `themeunit.pas` styling tokens, re-theme dynamically on Dark/Light switch, use `UI_FONT_FAMILY` in pipeline chips, and escape literal `&` characters as `&&` or set `ShowAccelChar := False`.

#### Scenario: Switching between Dark and Light themes
- **WHEN** the user toggles Goverlay's theme between Dark and Light while the `vkPost` tab is active
- **THEN** all 11 built-in rows (including `Vignette`, `Color LUT`, and `Depth Capture`), cards, inputs, sliders, buttons, sub-tabs, and pipeline chips update consistently without stale colors or clipped text.

#### Scenario: No accidental Qt6 mnemonic underlines
- **WHEN** card titles and subtitles containing `&` render under Qt6
- **THEN** labels display `&` literally (e.g. `Hotkeys & Behavior`, `OSD & Bypass`, `Native & Proton`) instead of underscores.
