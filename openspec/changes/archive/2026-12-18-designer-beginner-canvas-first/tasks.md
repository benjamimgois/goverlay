# Tasks

## 1. Slice 1 — Palette and Inspector Legibility

- [x] 1.1 Fix palette ordering in `RebuildPaletteList` so chips render in catalog order (Performance first) with each category header above its items, and show a "no results" empty state when search matches nothing; verify by opening the Designer, seeing FPS/GPU chips without scrolling, and searching a nonsense term.
- [x] 1.2 Add real `TLabel`s to all hint-only inspector spins/hex fields (Settings-tab pattern), rename `+Win/+Sec/+Row/Del` to full words with hints, hint the anchor glyphs, and mark the active anchor with a filled background; verify no field relies on `Hint`/`TextHint` alone by inspecting every inspector field.
- [x] 1.3 Paint a row selection highlight on the canvas and include Row in the breadcrumb text; verify selecting a row highlights it and the breadcrumb reads Window › Section › Row › Chip.
- [x] 1.4 Wire canvas keyboard editing — Ctrl+Z/Ctrl+Y, Delete, arrow keys move selection — reusing existing undo/move handlers; verify each shortcut with a chip selected and that Delete is undoable.
- [x] 1.5 Coalesce inspector undo entries per field edit session (one undo step per field, not per keystroke) and persist Palette/Props visibility; verify typing a hex value then one Undo restores the pre-edit value, and panel state survives a restart.

## 2. Slice 1 — Verification

- [x] 2.1 Build (`lazbuild goverlay.lpi`) and run the GUI test project (`tests/gui/gui_tests.lpi`); verify both pass with no new failures against the pre-change baseline.

## 3. Slice 2 — Canvas-First Structure

- [x] 3.1 Slim the Designer toolbar: remove preset combo, color-theme combo, and Browse All (keep Undo/Redo, Save Preset, panel toggles); update the `BrowseThemesBtn.Visible` GUI assert; verify the Designer shows no preset/gallery duplicates while `Browse All` still opens the gallery from the Presets tab.
- [x] 3.2 Add the global-sidebar collapse toggle (reuse the 60px mode) to the Designer, persist its state with panel visibility, and make the toolbar reflow instead of absolute positions; verify at a narrow window width that no toolbar control clips and the canvas gains the reclaimed width.
- [x] 3.3 Turn palette categories into collapsible headers (open by default, search shows only matching categories) and draw a visible insertion indicator with an expanded drop tolerance on the canvas; verify dragging a chip beside a chip, between rows, and onto empty canvas lands in the indicated place.
- [x] 3.4 Convert the Inspector to single-level segmented display (Window/Section/Row/Chip) with Basic groups per level and the existing advanced controls under a collapsed Advanced disclosure, scoping control writes to the active level only; verify editing a chip field changes only the chip, and Advanced expands to the former controls.
- [x] 3.5 Add canvas zoom (Fit/100% + mouse wheel) and pan behind one shared canvas↔document transform used by paint, hit-test, and drop targets, with a single emphasized selection outline per level; verify clicking/dragging chips at 100% zoom hits the same elements as at Fit.
- [x] 3.6 Add the status footer: clickable 4-level breadcrumb segments that select that level, "changes apply live" text (with the Custom YAML exception), and an empty-canvas state offering to restore the active theme; verify the canvas opens on the active theme (Stock by default), never blank, and restore works after deleting all windows.

## 4. Slice 2 — Verification

- [x] 4.1 Build and run the GUI test project; verify all tests pass including the updated toolbar asserts and the `InsertPaletteChip`/`SaveAsUserPreset` flows.
- [x] 4.2 Walk the beginner flow end-to-end (open on Stock → drag FPS/GPU chips → select chip → edit text/color/size → confirm live YAML/autosave → Ctrl+Z) and verify each step behaves as specified in the delta spec.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Verify the archived result.
