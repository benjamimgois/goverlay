# Tasks

## 1. Unified Tokens and Control Styling

- [x] 1.1 Introduce a single Designer token set (dark/light) in `themeunit` and migrate Designer ApplyTheme colors and canvas hardcoded colors (outer bg, viewport, grid, selection) to consume it via the existing theme switch; verify no divergent hardcoded surfaces remain in `mangohud_next_ui.pas`/`mangohud_next_designer_canvas.pas` Designer paths by auditing the diff.
- [x] 1.2 Apply `StyleInputControl` to all Designer edits/spins/combos and `StyleBitBtnTheme` to Designer toolbar/palette/quick-action buttons at build and on theme switch, including a visible `:focus` state for buttons; verify in both themes that controls show unified radius/hover/focus and none become illegible.

## 2. Canvas Paint Refresh

- [x] 2.1 Replace the canvas line grid with a theme-aware dot grid and make the window selection outline use the common accent (removing the yellow dashed special case); verify dots and selection are visible in both dark and light themes.
- [x] 2.2 Paint a `W × H` dimension label for window/section selections from the already-measured sizes, clamped inside the viewport near the top edge; verify the label matches the rendered element size for a known window.
- [x] 2.3 Expose canvas zoom scale (`ZoomScale` getter) and an `OnZoomChanged` notification fired by wheel/`SetFitZoom`/`SetPercentZoom`; verify Fit/100% pill states and the zoom % indicator stay in sync after mouse-wheel zoom (regression check for the desync).

## 3. Inspector and Segmented Controls

- [x] 3.1 Convert the level selector and Fit/100% zoom selector to filled-pill segmented controls (painted rounded container, accent fill on active) driven by one state-sync routine; verify selection-level and zoom changes by click, keyboard, and wheel all show the correct active pill.
- [x] 3.2 Add swatch `TColorButton`s beside Section background, Section accent color, and Chip background hex fields, two-way synced through the existing inspector change/undo-coalesce path; verify pick→hex and hex→swatch both directions, including an invalid-hex case leaving the swatch unchanged.
- [x] 3.3 Replace per-level Advanced checkboxes with collapsible section headers (chevron + divider) wired to the same panels and `DesignerAdvancedVisible` persistence; verify expand/collapse per level and persistence across restart, and update any GUI-test asserts referencing the old checkboxes.

## 4. Verification

- [x] 4.1 Build (`lazbuild goverlay.lpi --ws=qt6`) and run the GUI test project; verify all tests pass including zoom/keyboard asserts added for `designer-beginner-canvas-first`.
- [x] 4.2 Visual pass in both themes: screenshot the Designer (dark + light) and compare against the approved simulation — tokens unified, dot grid, single-accent selection with dimensions, pill segments, swatches, section headers, zoom % in sync.
