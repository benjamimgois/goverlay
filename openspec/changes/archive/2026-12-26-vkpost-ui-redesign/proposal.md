# Proposal

## Why

With 11 stacked built-in rows (`CAS`, `RCAS`, `DLS`, `FXAA`, `SMAA`, `Deband`, `Color Grading`, `Film Grain`, `Vignette`, `Color LUT`, `Depth Capture`), the `Built-in Effects` sub-tab feels visually dense and intimidating—especially with `Color Grading` force-expanded while OFF and disabled rows displaying full-contrast sliders. A UI geometry audit of `vkpost_tab.pas` also uncovered layout and theme defects (missing `UpdateTheme` coverage for rows 8–10, `Deband` `Iterations` overlapping `Advanced ▾`, `Color Grading` `Temperature` label colliding with its slider, `Hide sliders ▴` clipping in `96px`, `ReShade FX` header collision with `+ Preset (.ini)`, and `Hotkeys & Behavior` Row 1 crowding).

## What Changes

- **Built-in Effects category grouping & progressive disclosure (without filter pills)**:
  - Group all 11 rows under 4 lightweight category headers (**Sharpening**: `CAS`, `RCAS`, `DLS`; **Anti-Aliasing**: `FXAA`, `SMAA`; **Color & Tone**: `Color Grading`, `Deband`, `Color LUT`; **Film & Engine**: `Film Grain`, `Vignette`, `Depth Capture`).
  - Collapse disabled rows (`36px`) to `[Toggle] Name — 1-line muted description`, hiding sliders, spinboxes, and `Advanced ▾` until enabled.
  - Auto-expand enabled rows (revealing primary slider + `Advanced ▾`, or the 3×2 slider grid for `Color Grading` only when ON) with a `3px` category-colored left accent stripe matching the `Effect Pipeline` chips (Cyan = Sharpening, Emerald = Anti-Aliasing, Amber = Color & Tone, Violet = Film & Engine).
- **ReShade FX cleaner chrome**:
  - Collapse `Include Path`, `Texture Path`, and `Defines` into a single `Paths & Defines ▾` collapsible bar (collapsed by default), reclaiming ~74px of vertical height for the shader list and uniform pane.
  - Switch the left-pane header to 2 lines (`Available .fx Shaders` + `+ Preset (.ini)` on line 1; full-width `Filter shaders...` on line 2) and prevent long shader filenames from overlapping `↻ Reset`.
- **Hotkeys, OSD & Bypass layout cleanup**:
  - Move `Enable on Launch` and `Live Reload` off Row 1 into a clean 2×2 toggle grid alongside `Remote Control` and `Shader Cache`, and give `Timings Key` clean spacing.
- **UI audit bug fixes**:
  - Update `UpdateTheme` loop to `0..High(FBuiltinRows)`.
  - Fix `Deband` `Iterations` / `Advanced ▾` overlap and `Color Grading` `Temperature` label spacing + `Hide sliders ▴` button width (`116px`).
  - Subtract vertical scrollbar width in `ReflowBuiltins` and use `UI_FONT_FAMILY` in `PipelinePBPaint`.

### Non-goals

- Category filter pills (explicitly excluded by user preference).
- Changing `vkPost.conf` serialization keys or defaults.

## Capabilities

### New Capabilities

<!-- None -->

### Modified Capabilities

- `vkpost-post-processing`: Refine `Built-in Effects` (category headers, collapse-when-OFF progressive disclosure, `3px` category accent bar, no filter pills), `ReShade FX` (collapsible `Paths & Defines ▾` bar and 2-line left header), and theme/layout alignment across all 11 rows and `Hotkeys, OSD & Bypass`.

## Impact

- UI layout, theming, and event logic: `vkpost_tab.pas`
