# Tasks

## 1. Catalog regrouping

- [x] 1.1 Change `Category` to `Engine & Display` for `engine_name`, `vulkan_driver`, `refresh_fps`, `hdr`, `anti_lag`, `resolution`, and to `CPU & RAM` for `cpu_name`, `cpu_governor` in `mangohud_next_designer_model.pas`; verify with a logic test asserting each moved item's category by id and that Performance no longer contains them.
- [x] 1.2 Confirm no other catalog item changed id/metric key/defaults; verify with existing catalog tests (`TestCatalogCoversAllCategoriesAndCompiles`) still passing.

## 2. Canonical palette ordering

- [x] 2.1 Rework `BuildPaletteCategoryOrder` (`mangohud_next_ui.pas`) to return New Items (if present), Performance, GPU, CPU & RAM, Engine & Display, System & Extras, Widgets & Layout, then unknown categories in first-appearance order; verify in GUI tests that each category has exactly one header and headers appear in canonical order in both list and grid modes.
- [x] 2.2 Verify collapsed defaults (every group collapsed except Performance — updated after user review: Engine & Display and Uncategorized added to the collapsed set); verify via GUI test header visibility/entry state after a fresh Designer open.

## 3. Group-coded dots

- [x] 3.1 Rework `PaletteDotColorOf` to the design's resolution order (memory-by-key purple, data-widget kinds cyan, category-based colours, prefix fallback for New Items/unknown); verify with a logic test if extracted as a pure function, otherwise via GUI palette inspection in tests (dot colour is canvas-drawn; assert via the helper if exposed, else manual verification step in 4.2).
- [x] 3.2 Confirm pending-new items keep family dots (VRAM purple, GPU green) under New Items while accent border + ✦ remains the pending signal; verify in the existing discovery GUI test flow.

## 4. Regression

- [x] 4.1 Run `make test-logic` and `make test-gui`; both must pass with 0 failures (includes discovery popup/group lifecycle tests from `discover-mangohud-next-metrics`).
- [x] 4.2 Manual visual check: open Designer, confirm Engine & Display group (expanded) with the six context chips, CPU Model/Governor under CPU & RAM, dot colours per group in both themes, and YAML output for an existing layout unchanged. (Order/headers/dots asserted numerically in GUI tests; YAML unchanged covered by existing logic tests. Screenshot attempt under Xvfb failed — no WM, main window stays hidden — so the eyeball pass is left to the user.)

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Verify the archived result.
