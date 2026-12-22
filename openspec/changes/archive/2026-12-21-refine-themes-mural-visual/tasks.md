# Tasks

## 1. Section-aware preview areas + matte framing

- [x] 1.1 Make `LayoutMural` preview height per-section (Horizontal short/wide, Vertical tall, Minimal/User medium per design table) with per-section row heights in the Y accumulation; verify GUI test: a Horizontal card's image height is smaller than a Vertical card's at the same window width, and no card overlaps its section header
- [x] 1.2 Draw the matte preview frame (dark backing + 1px inner border, light-token equivalent in light theme) in `MuralCardPaint` behind the child image; verify by screenshot/GUI smoke in dark and light themes that letterboxed previews sit on the matte, not the card background, and placeholders render on the same frame
- [x] 1.3 Enlarge the pinned Stock hero preview area (~300x140 matte-framed) with panel height derived from it and keep title/meta/`Edit YAML` layout (button vertically centered right); verify GUI test: Stock image bounds are at least 280px wide at wide window widths

## 2. Toolbar single row + counted headers

- [x] 2.1 Drive mural search width from toolbar client width in the layout pass (flex between left edge and chips, min 160px), keeping chips fixed and `User Themes Folder` right-aligned on the same row; verify GUI test: at wide width the search right edge reaches the first chip (no dead gap) and the folder button's top aligns with the search field
- [x] 2.2 Show visible counts in section headers (`Horizontal · n` etc.) from the rebuild's filtered set, hiding empty sections as today; verify GUI test: unfiltered header shows the bundled horizontal count and filtering to Vertical hides the Horizontal header entirely

## 3. Regression sweep

- [x] 3.1 Re-run mural interaction tests (search/filter/empty state, click-apply editable/YAML/Stock, Edit YAML card action, folder action) unchanged; verify full GUI suite passes with no mural assertion regressions beyond the new layout ones
- [x] 3.2 Visual pass at minimum and wide window widths in dark and light themes (screenshot check): no clipped previews, overlapping footers, or toolbar collisions; verify with `openspec validate refine-themes-mural-visual` passing
