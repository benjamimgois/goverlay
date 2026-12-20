# Tasks

## 1. Canvas zoom stepping

- [x] 1.1 Extract wheel zoom stepping into a public `ZoomStep` on `TMhDesignerCanvas` (×1.1/÷1.1, clamp 10–400%, clears Fit, fires `OnZoomChanged`); the wheel handler calls it — verify by building and confirming wheel zoom behaviour is unchanged (segment now shows step values, task 3.2 covers the display).
- [x] 1.2 Confirm no existing test references the toolbar fields being renamed/removed (`FPaletteModeBtn`, `FZoomLbl`) via grep over `tests/` — verify grep output is empty before proceeding.

## 2. Palette-mode control moves to the search row

- [x] 2.1 Create list/grid segmented buttons (`☰`/`⊞`, ~30px each) parented to `FPaletteSearchRow`, right of the count label; widen the search edit's right reservation to ~142px — verify no overlap/clipping at 240px palette width in a running build.
- [x] 2.2 Make `PaletteModeBtnClick` tag-driven (0=list, 1=grid): set `FPaletteGridMode` idempotently, persist only on change, rebuild palette; remove the old toolbar button creation — verify clicking each segment toggles P2/P3 and the active segment is highlighted.
- [x] 2.3 Update `UpdatePaletteModeUI` to highlight the active segment instead of swapping an action glyph — verify highlight follows the persisted mode after restart (INI `PaletteGridMode` round-trip).

## 3. Toolbar zones, zoom segment, autosave status

- [x] 3.1 Rewrite `LayoutDesignerToolbar` into three zones: left = Save Preset/undo/redo; center = `Canvas:` label + resolution combo + zoom steppers/segment, centered over the canvas area using current palette width (0 when hidden); right = autosave status label — verify center group re-centers when the palette is collapsed/hidden and during panel animation.
- [x] 3.2 Build the joined zoom segment `[Fit | <pct>% | 100%]` (gap 0, `StylePill` positions 0/1/2) with `−`/`+` steppers wired to `ZoomStep`; active rules: Fit ⇔ fit mode, percent ⇔ neither fit nor exactly 100% (caption = real %), 100% ⇔ exactly 100% — verify by wheel-zooming to ~143% and observing the percent segment active with `100%` inactive, and `+` from Fit entering percent mode.
- [x] 3.3 Remove `FZoomLbl` from the bottom status bar plus its caption/theme update sites — verify `grep FZoomLbl` is empty, status bar still shows breadcrumb, Labels/Values and live message.
- [x] 3.4 Add autosave status label: pending state from `ScheduleAutosave`, `● salvo HH:MM` after `AutosaveTimerTick`/`FlushPendingAutosave` complete a save — verify by editing the layout and observing pending → saved transition with current time.
- [x] 3.5 Responsive rules: hide steppers, then `Canvas:` label, then autosave label as width shrinks; clamp center group after the left group — verify at narrow window widths nothing clips or overlaps and primary controls remain visible.
- [x] 3.6 Visual cohesion: toolbar `OnPaint` bottom border in `Tok.Border`; toolbar/segment buttons styled from designer tokens (extend the `StylePill` QSS pattern); undo/redo widened to 34px — verify toolbar visually matches palette/inspector panels in dark and light themes.

## 4. Integration verification

- [x] 4.1 Full build: `lazbuild goverlay.lpi --bm=Release` succeeds with no new warnings in touched units.
- [x] 4.2 Manual pass against the simulation (`scratch/toolbar-proposals.html` C): toolbar zones, search-row mode segment, truthful zoom, saved indicator, Labels/Values still in status bar, gallery/preset duplication prohibition intact.
- [x] 4.3 Run existing GUI test project (`tests/gui`) and confirm no regressions from field/control changes.

## Workflow follow-up

- Archive the change after review requirements are satisfied.
- Verify the archived result.
