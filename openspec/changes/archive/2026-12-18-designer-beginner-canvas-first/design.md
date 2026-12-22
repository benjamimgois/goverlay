# Design

## Context

See proposal.md for motivation. Current shape (all in `mangohud_next_ui.pas` unless noted):

- `BuildDesignerTab` (:699-1150) builds an 11-control absolute-positioned toolbar, a 215px palette, a 255px inspector stacking Window+Section+Chip groups at fixed offsets in a 520px-high scroll inner (:901, :961, :1023), and the canvas panel.
- `RebuildPaletteList` (:1324-1378) creates category labels and 60 chip buttons with `Align=alTop` + `Top:=10000`; alTop stacking reverses creation order, so `EXTRA_WIDGETS` (model:507) lands on top and Performance (model:276) at the bottom, with headers below their items.
- `SyncInspectorFromSelection` (:1448-1532) only toggles group `Visible`, leaving fixed-offset holes; `InspectorControlChanged` (:3169-3200) writes all three levels on any change and pushes an undo entry per keystroke via `CommitDesignerMutation` (:1641). Autosave debounces 280ms (:1609-1624) and reloads the live HUD on save (:1693-1697) — behavior stays, it only gains disclosure.
- Canvas (`mangohud_next_designer_canvas.pas`): single fit-scale `FScale` (:598), centered viewport (:601-603), no zoom/pan/keyboard; row selection has a hitbox (:918-925) but no paint highlight (:833-872 paints chip/section/window only); drop tolerance 4px (:966-978); window drag is Alt+click (:1156).
- Global sidebar already has a 60px collapsed mode (`sidebar_nav.pas:27-28`) that the Designer does not use.
- Existing spec `mangohud-next-config-and-ui` requires `Browse All` on the Designer toolbar (its "Master-Detail Theme Gallery dialog" requirement) while its Presets scenario already exposes the same action — the delta spec in this change resolves that duplication.

Constraints carried over unchanged: public canvas API (`Select`, `SelWin/SelSec/SelRow/SelChip`, canvas:528-547), public tab-sheet properties asserted by GUI tests (`tests/gui/gui_test_cases.pas:12480-12493`), the Designer document model and persistence files.

## Goals / Non-Goals

**Goals:**
- A beginner opens the Designer on the active theme's layout (generally Stock) and can build a HUD by dragging chips — with every field labeled, the selected level obvious, and no separate Apply conceptual model.
- Slice 1 lands standalone (order/labels/highlight/keyboard/undo coalescing/status) before any structural change.
- Advanced controls remain reachable in slice 2 behind a collapsed disclosure, so the deferred advanced-tools phase extends this design instead of replacing it.

**Non-Goals:**
- No document-model, persistence, or YAML-compiler changes.
- No outline-tree navigation (direction B rejected for this change: it would displace drag-from-palette, the primary beginner gesture).
- No new template/quick-start gallery: the canvas always opens on the active theme; templates remain the Presets tab's job.
- No color-picker-first or free-form editing redesign (the future advanced-tools phase).

## Decisions

**D1 — Palette order fixed at rebuild, categories collapsible.**
Create items so visual order equals catalog order (stop relying on alTop reversal — iterate in reverse or position explicitly), and turn each category header into a clickable collapse toggle persisted per category during the session. Search filtering keeps headers only for categories with matches and shows an empty-state label on zero matches. Alternative considered: virtual `TListBox` — rejected, drag source wiring (`PaletteChipMouseDown`, ui:2805-2816) and per-item buttons already work.

**D2 — Inspector becomes single-level with Basic/Advanced disclosure.**
`SyncInspectorFromSelection` drives a segmented control (Window/Section/Row/Chip) reflecting `SelectionLevel` (canvas:540-547); only the active level's group is visible, eliminating fixed-offset holes by reflowing group `Top` positions on sync instead of the absolute :961/:1023 offsets. Each level group is split into Basic (always shown; fields per proposal) and Advanced (collapsed `TPanel` disclosure containing the existing hex/format/exec/gap controls verbatim). Control writes are scoped to the active level — fixing the write-all-levels behavior in `InspectorControlChanged` — which also makes per-field undo coalescing (push on edit-session commit, not per `OnChange`) straightforward. Every field gets a real `TLabel`, copying the Settings-tab pattern (ui:1180-1221); quick actions use full words with hints; the active anchor gets a filled background instead of bold-only.

**D3 — Toolbar slimming keeps Save.**
Remove preset combo, color combo, and Browse All from the Designer toolbar (Presets tab owns selection; delta spec modifies the gallery requirement accordingly). Keep one compact row: Undo/Redo, Save Preset (existing requirement, one button), zoom Fit/100%, Palette/Props toggles with pressed state, and the live-status text. The `BrowseThemesBtn.Visible` GUI assert (gui_test:12644-12645) is updated in the same change — the button itself is removed from the Designer, not hidden.

**D4 — Canvas zoom/pan via scale+offset fields.**
Add zoom state to `TMhDesignerCanvas`: Fit mode reproduces today's `FScale` (:598); 100% mode renders at reference scale; mouse wheel adjusts zoom, pan via drag on empty canvas (Alt+drag remains window drag; plain click on empty still deselects). Hit-test and drop math (:899-1036) must round-trip through the same transform — paint, hit-test, and drop targets share one `CanvasToDoc`/`DocToCanvas` pair. Selection painting gains an explicit row highlight and exactly one emphasized outline per level (no simultaneous chip+window outlines).

**D5 — Breadcrumb becomes the navigation/status footer.**
A bottom status bar in the canvas panel shows the 4-level breadcrumb (`Window › Section › Row › Chip`, Row included — today omitted at ui:1506-1510); clicking a segment calls `Select` with that level clipped (e.g. Section segment → `Select(win, sec, -1, -1)`), and the trailing text states "changes apply live" (or the Custom YAML exception). Undo coalescing and keyboard handlers (Ctrl+Z/Y, Delete, arrows → existing move handlers ui:3104-3115) attach at the PaintBox/canvas level.

**D6 — Sidebar collapse reuses the existing 60px mode.**
Expose the toggle in the Designer; the collapsed state is the existing global sidebar mode (`sidebar_nav.pas:27-28`) persisted with panel visibility (D5/slice 1), so returning width to the canvas needs no new nav widget. `Reflow` (ui:1884-1893) already branches on width; extend it to the slimmed toolbar instead of absolute x positions.

## Risks / Trade-offs

- [Toolbar removal breaks GUI asserts and the existing gallery requirement] → Delta spec modifies that requirement in this change; GUI asserts updated with the removal, Presets-tab Browse All scenario already covers the action.
- [Zoom transform bugs in hit-test/drag] → Single shared transform pair for paint/hit-test/drop; slice 2 lands zoom after slice 1 so regressions isolate to the canvas.
- [Palette rebuild with collapsible headers interacts with search filter and theme restyle (`ApplyTheme` calls `RebuildPaletteList`)] → Keep rebuild as the single construction path; headers carry category tags so collapsed state reapplies after rebuild/restyle.
- [Inspector write-scoping refactor touches many handlers] → Slice 1 adds labels/hints only; write-scoping lands in slice 2 with the segmentation, covered by existing GUI tests (`InsertPaletteChip`, `SaveAsUserPreset` flows).
- [Beginner/basic split hides controls power users expect] → Advanced disclosure is one click, collapsed by default but expanded state remembered next to panel persistence; phase 3 redefines this layer deliberately.
