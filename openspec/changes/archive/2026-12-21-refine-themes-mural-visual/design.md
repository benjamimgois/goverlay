# Design

## Context

See `proposal.md` for motivation. Current mural implementation
(`mangohud_next_ui.pas`, from `replace-presets-with-themes-wall`):
`BuildPresetsTab` builds a fixed toolbar (search `TEdit` fixed width,
5 chip buttons, folder button anchored right) above the scroll box;
`LayoutMural` computes one preview height for all cards
(`PrevH = clamp(cardW*9/16, 96..168)`, `CardH = PrevH+62`) regardless of
section; cards are `TPanel`s with `MuralCardPaint` (chrome via
`DrawCardChrome`) and child `TImage` (Stretch+Proportional = contain-fit)
plus name/meta labels and an `Edit YAML` button; the pinned Stock panel
is 104px tall with a 190x88 image. Bundled preview images differ wildly
by orientation: horizontal HUD strips (~12:1), vertical stacks (~1:2),
so one fixed preview height necessarily misfits half the mural.

## Goals / Non-Goals

**Goals:**

- Preview areas sized per section orientation so each preview fills its
  area sensibly contain-fit, framed by an intentional matte backing.
- Stock hero with a properly sized preview; toolbar on one row with a
  flexible search field; counted section headers.
- Pure presentation: no layout-engine, registry, filter, apply or
  persistence changes.

**Non-Goals:**

- No new preview generation/cropping of theme assets (contain-fit only;
  `preview.png` files untouched).
- No changes to columns logic beyond preview metrics, card interactions,
  or the Designer/Settings tabs.

## Decisions

### 1. Section-aware preview metrics in LayoutMural

Preview height becomes a per-section parameter instead of one global value:

| Section | Preview height rule |
|---|---|
| Horizontal | short/wide: `clamp(cardW div 5, 64, 110)` — strips fill width |
| Vertical | tall: `clamp(cardW * 9 div 10, 150, 230)` |
| Minimal / User | medium: current rule `clamp(cardW*9/16, 96, 168)` |

Row height per section = that section's preview height + fixed footer
(62px). Sections already stack independently in `LayoutMural`, so per-section
row heights slot into the existing Y accumulation; cards in a row share the
section height. Stock hero preview area grows to ~300x140 (from 190x88)
with the hero panel height derived from it (about 168px).

Alternative rejected: crop-to-fill (stretch) — would crop HUD edges of
strip previews and distort the very thing users judge themes by.

### 2. Matte frame drawn by card paint, image stays contain-fit

`MuralCardPaint` first fills the preview sub-rect (image bounds area) with
the matte color (near-black `RGB(5,7,10)` dark / light equivalent) plus a
1px inner border in the token border color, then chrome. The child
`TImage` (Proportional, Stretch, Center) paints over it; transparent
letterbox margins show matte instead of card background, reading as an
intentional frame. Placeholder (no preview file) renders name text on the
same matte. Light theme uses the light tokens' panel/border colors so the
frame stays visible without dark boxes.

Alternative rejected: per-image backing via a dedicated panel behind each
`TImage` — extra controls and z-order friction for what one filled rect
in the existing paint handler achieves.

### 3. Toolbar width is computed, not anchored

The search edit loses its fixed width: `LayoutMural`/toolbar resize sets
`FMuralSearchEdit.Width = toolbarClientWidth - left(12) - chips(5*84+4*gap)
- folderBtn(176) - gaps`, minimum 160px (chips/folder keep fixed widths
and right anchor as today). This mirrors the palette-search fix
(`PaletteSearchRowResize`): anchor-captured spacings at build time were
the original cause of dead space. Folder button stays `akRight` on the
same row; at narrow widths the search field shrinks to its minimum before
anything overlaps (existing minimum window sizes already exceed the sum).

### 4. Counted headers from the existing visible set

Section header captions become `Horizontal · 4` style using the
already-computed visible counts in `RebuildMural` (no extra registry
queries); counts reflect filter/search narrowing, hidden sections stay
hidden as today.

## Risks / Trade-offs

- [Row heights differ per section, breaking grid rhythm expectations] →
  Accepted by design: sections are independent bands; within a section
  rows stay uniform.
- [Very wide windows make horizontal preview areas capped short while
  cards widen] → Cap keeps strips from becoming giant; contain-fit
  centers the strip in the matte frame.
- [User themes with unusual aspect ratios in Minimal/User] → Medium
  default area with contain-fit is today's behavior for those sections.
- [Toolbar minimum widths at small window sizes] → Search min 160px;
  below the app's supported minimum width chips/folder may crowd — same
  constraint as today, no regression.

## Migration Plan

1. Presentation-only change; no state or spec-format migration. Rollback
   = revert (mural data/routing untouched).
2. Verify light theme alongside dark in GUI tests/screenshot pass.

## Open Questions

- Exact preview-height constants per section — tune against bundled
  preview aspects during apply; the spec fixes the ordering (Horizontal
  shortest, Vertical tallest), not the numbers.
- Whether hover-only `Edit YAML` (dense variant B) is worth it — rejected
  for now: discoverability beats density here; ghost styling only.
