# Tasks

## 1. Scroll guarantee (wheel + scrollbar)

- [x] 1.1 Add explicit mouse-wheel forwarding on the mural wrapper to `FPresetsScrollBox` (3 lines/notch, clamped, handled) covering card/image/label children; verify GUI test: wheel event delivered over a card image scrolls the mural and moves the scrollbar position
- [x] 1.2 Sync scrollbar range/page size/visibility in `LayoutMural` from wrapper height vs client height (always visible when content exceeds viewport, proportional thumb, no fade/pill elements); verify GUI test: at default size with content taller than viewport the vertical scrollbar is visible with Range > PageSize, and fills when height suffices

## 2. Responsive density + compact hero

- [x] 2.1 Lower the mural minimum card width to ~240px (column cap stays 4) in `LayoutMural`; verify GUI test: three Horizontal cards share the first row at default window width
- [x] 2.2 Make the Stock hero height-aware (compact ~128px panel/preview at small viewport heights, current 168px presentation when tall); verify GUI test: Stock panel height at default size is smaller than at wide/tall size while its preview remains fully inside the matte frame

## 3. Focus navigation (keyboard mirror + gamepad integration)

- [x] 3.1 Spike-verify child click delivery: strip `OnClick`/hand cursor from mural card image/label children and confirm via GUI test that clicking the image area still applies the card theme (panel-only targets); if delivery fails, restore child handlers and record the fallback in design.md
- [x] 3.2 Add helper keyboard focus for the mural (`FMuralFocusThemeId` + nav-mode flag): arrows move geometrically between visible cards incl. Stock, focus scrolls into view, Enter applies via existing click semantics, PgUp/PgDn scroll by page — routed from `AppKeyDownHook` only while Themes is active and no text-entry control has focus; verify GUI test: arrow sequence lands focus on the expected card, Enter applies it, and mouse click afterwards hides the ring
- [x] 3.3 Draw the keyboard focus ring in card/Stock paint (only in keyboard-nav mode) and show the English hint bar (resourcestring) only in that mode; verify GUI test: ring visible after arrow key, hidden initially and after mouse click, hint bar text is the English resourcestring
- [x] 3.4 Confirm gamepad collector compatibility: with Themes active, `CollectFocusableControls`-equivalent traversal includes card panels (not shadow duplicates), auto-scrolls to the focused card, and confirm activates it; mural cards receive no focus while Designer/Settings is active; verify via GUI test against the nav manager APIs or a text-entry-free key simulation matching its dispatch

## 4. Regression sweep

- [x] 4.1 Re-run mural interaction tests (search/filter/empty state, click-apply editable/YAML/Stock, Edit YAML, folder) and keyboard-shortcut suite unchanged; verify full GUI suite passes
- [x] 4.2 Visual pass at default and wide sizes in dark and light themes: scrollbar thumb proportional, no toolbar overlap at minimum width, focus ring contrast; verify with `openspec validate themes-mural-navigation` passing
