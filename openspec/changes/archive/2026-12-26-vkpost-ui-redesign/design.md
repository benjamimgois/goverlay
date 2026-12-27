# Design

## Context

See `proposal.md` for motivation and the exact visual defects discovered by the `ui-qa-auditor` analysis of `vkpost_tab.pas`. All changes are scoped to `vkpost_tab.pas` and preserve every existing `vkPost.conf` key, default, and pipeline behavior.

## Goals / Non-Goals

**Goals:**
- Reduce cognitive load on `Built-in Effects` without hiding or removing any of the 11 effects.
- Fix all critical and major layout/theme bugs identified in `vkpost_tab.pas`.
- Reclaim vertical space in `ReShade FX` and eliminate header/button collisions across all three sub-tabs.

**Non-Goals:**
- Adding category filter pills (explicitly excluded by user).
- Changing `overlay_config.pas` or `vkPost.conf` format.

## Decisions

### 1. Category grouping & collapse-when-OFF in `Built-in Effects`
- Add `Category: Integer` (`0: Sharpening`, `1: Anti-Aliasing`, `2: Color & Tone`, `3: Film & Engine`), `DescLbl: TLabel`, and `Active: Boolean` fields to `TBuiltinRow` (or derive `Active` from the row's `TToggleSwitch.Checked`).
- Create 4 lightweight `TLabel` category headers (`FCategoryHeaders: array[0..3] of TLabel`) inside `FBuiltinsScroll` placed immediately before their first row in `ReflowBuiltins`:
  - `0` (`SHARPENING`): `CAS (0)`, `RCAS (1)`, `DLS (2)` — cyan accent `RGBToColor(6, 182, 212)`.
  - `1` (`ANTI-ALIASING`): `FXAA (3)`, `SMAA (4)` — emerald accent `RGBToColor(16, 185, 129)`.
  - `2` (`COLOR & TONE`): `Color Grading (6)`, `Deband (5)`, `Color LUT (9)` — amber accent `RGBToColor(245, 158, 11)`.
  - `3` (`FILM & ENGINE`): `Film Grain (7)`, `Vignette (8)`, `Depth Capture (10)` — violet accent `RGBToColor(168, 85, 247)`.
- Keep a `ROW_DISPLAY_ORDER` array `[0, 1, 2, 3, 4, 6, 5, 9, 7, 8, 10]` so `ReflowBuiltins` lays out rows grouped logically under the 4 headers without renumbering `FBuiltinRows` indices.
- Add a row `OnPaint` handler (`BuiltinRowPaint`) that paints the rounded card background, border, and—when the row's toggle is ON—a `3px` vertical left accent bar in its category color.
- Add `SyncRowExpandedState(Idx: Integer)`:
  - When **OFF**: hide primary sliders/spinboxes/combos/`AdvBtn`/`AdvPanel`, show `DescLbl` (`— <brief role>`), and set row height to `36px`.
  - When **ON**: hide `DescLbl`, show primary controls + `AdvBtn`, and set row height to `BaseH` (plus `AdvH` if `AdvExpanded`, with `Color Grading` and `Depth Capture` auto-expanding their drawers when toggled ON).
  - Call `SyncRowExpandedState` in `OnBuiltinSwitchChange`, `OnDepthSwitchChange`, `LoadConfig`, and `DisablePipelineEffect`.

### 2. Built-in layout bug fixes
- **`Deband` overlap**: Move `FDebandIterLbl` and `FDebandIterSpin` into `Deband`'s `AdvPanel` (or tighten `BarW := Max(48, AdvRight - 212 - 216)` with `FDebandIterLbl` spaced clearly from `FDebandIterSpin`) — moving `Iterations` into `AdvPanel` is cleanest and matches `SMAA` / `FXAA`.
- **`Color Grading` spacing**: Increase `LblW` from `74` to `86` in `ReflowBuiltins` so `"Temperature"` never touches `FColorTmpBar`. Increase `AdvBtn.Width` in `InitRow` from `96` to `116` so `"Hide sliders ▴"` / `"Show sliders ▾"` never clips.
- **Scrollbar margin**: Subtract `16`px (when vertical overflow exists or conservatively `20`px) in `ReflowBuiltins` so right borders stay crisp and no horizontal scrollbar appears.

### 3. `ReShade FX` collapsible `Paths & Defines ▾` bar & 2-line left header
- Replace the always-open `104px` `FReshadeTopPanel` with:
  - A `30px` toggle bar (`FPathsToggleBtn` showing `'Paths & Defines ▾'` / `'Paths & Defines ▴'` with muted hint `'Include, Texture & global reshadeDefines'`).
  - `FPathsDrawerPanel` (`Height := 104`, `Visible := False` by default) holding `Include Path`, `Texture Path`, and `Defines`.
- In the left pane:
  - Line 1: `FFxLeftHeaderLbl` (`Available .fx Shaders`) + `FAddPresetBtn` (`+ Preset (.ini)`, right-aligned, width `108px`).
  - Line 2: `FFxFilterEdit` spanning the full width `HalfW`.
- Right pane: set `FFxRightHeaderLbl.AutoSize := False` with `Width := Max(80, HalfW - 92)` and `ShowHint := True` so long `.fx` filenames cannot collide with `↻ Reset`.

### 4. `Hotkeys, OSD & Bypass` 2×2 toggle grid & spacing
- Move `Enable on Launch` and `Live Reload` off Row 1 into a clean 2×2 toggle grid at the bottom of `Hotkeys & Behavior` alongside `Remote Control` and `Shader Cache`.
- Move `FTimingsKeyBtn` to `X = 300` in the `OSD` card for clean spacing next to `"Timings Key"`.

### 5. Theme sync & font consistency
- Update `UpdateTheme` loop from `for i := 0 to 7` to `for i := 0 to High(FBuiltinRows)` (`0..10`), also re-theming `FCategoryHeaders`, `FPathsToggleBtn`, `FPathsDrawerPanel`, and calling `Invalidate` on all rows.
- Replace hardcoded `'DejaVu Sans'` in `PipelinePBPaint` with `UI_FONT_FAMILY`.

## Risks / Trade-offs

- **Controls hidden inside `Built-in Effects` row when OFF**: Mitigated by showing a clear 1-line description on every collapsed row and immediately revealing all controls on toggle ON.
- **Reordering `Color Grading` before `Deband` visually**: Mitigated by using `ROW_DISPLAY_ORDER` strictly for vertical placement in `ReflowBuiltins`, leaving all `FBuiltinRows` indices and `OnBuiltinSwitchChange` tags untouched.
