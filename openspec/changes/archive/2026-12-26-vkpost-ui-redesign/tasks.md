# Tasks

## 1. Built-in Effects Category Grouping, Progressive Disclosure & Bug Fixes (`vkpost_tab.pas`)

- [x] 1.1 Extend `TBuiltinRow` with `Category: Integer`, `DescLbl: TLabel`, and `Toggle: TToggleSwitch`, add 4 category headers (`SHARPENING`, `ANTI-ALIASING`, `COLOR & TONE`, `FILM & ENGINE`) in `BuildBuiltinsTab`, and create `BuiltinRowPaint` to render a `3px` category-colored left accent stripe on active rows. Verify all 11 rows are grouped logically with no filter pills.
- [x] 1.2 Implement `SyncRowExpandedState(Idx)` so disabled rows collapse to `36px` showing only toggle, name, and 1-line muted description, while enabled rows expand to show their controls and `Advanced ▾` button (auto-expanding `Color Grading` and `Depth Capture` drawers when ON). Wire it into `OnBuiltinSwitchChange`, `OnDepthSwitchChange`, `LoadConfig`, and `DisablePipelineEffect`.
- [x] 1.3 Fix built-in layout bugs in `BuildBuiltinsTab` and `ReflowBuiltins`: move `Deband` `Iterations` into `Deband`'s `AdvPanel` to eliminate the `Advanced ▾` overlap, widen `AdvBtn` to `116px`, increase `Color Grading` `LblW` to `86` for `"Temperature"`, and account for vertical scrollbar width in `ReflowBuiltins`.

## 2. ReShade FX Collapsible `Paths & Defines` & 2-Line Header (`vkpost_tab.pas`)

- [x] 2.1 Convert `FReshadeTopPanel` into a `30px` collapsible `Paths & Defines ▾` toggle bar (`FPathsToggleBtn`) + `FPathsDrawerPanel` (collapsed by default) containing `Include Path`, `Texture Path`, and `Defines`. Verify toggling expands/collapses the drawer and reflows the shader list height smoothly.
- [x] 2.2 Update `BuildReshadeTab` and `ReflowReshade` to use a 2-line left header (`Available .fx Shaders` + `+ Preset (.ini)` on line 1; full-width `Filter shaders...` on line 2) and set `FFxRightHeaderLbl.AutoSize := False` with `ShowHint := True` so long shader filenames cannot collide with `↻ Reset`.

## 3. Hotkeys & OSD 2×2 Toggle Grid & Spacing Fixes (`vkpost_tab.pas`)

- [x] 3.1 Move `Enable on Launch` and `Live Reload` off Row 1 in `Hotkeys & Behavior` into a clean 2×2 toggle grid alongside `Remote Control` and `Shader Cache`, and move `FTimingsKeyBtn` to `X = 300` in the `OSD` card. Verify zero crowding at default window width.

## 4. Theme Sync, Font Consistency & Build Verification

- [x] 4.1 Update `UpdateTheme` to loop `0..High(FBuiltinRows)` (`0..10`), re-theme `FCategoryHeaders`, `FPathsToggleBtn`, and `FPathsDrawerPanel`, invalidate all built-in rows, and replace hardcoded `'DejaVu Sans'` in `PipelinePBPaint` with `UI_FONT_FAMILY`.
- [x] 4.2 Run `make goverlay` and `make test-logic` and verify compilation succeeds with zero errors and all `vkPost` tests pass.

## Workflow follow-up

- Review visually in Goverlay (Dark and Light themes) and archive the change once satisfied.
