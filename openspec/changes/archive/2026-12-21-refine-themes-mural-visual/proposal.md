# Proposal

## Why

The Themes mural works, but its presentation undersells it: horizontal
theme previews are very wide strips (`~12:1`) rendered contain-fit inside a
tall fixed preview area, so they float as thin lines with large empty
margins over the card background; vertical previews become tiny thumbnails;
the pinned Stock hero card shows a small preview in a wide empty bar; the
toolbar search field is short while the `User Themes Folder` button sits
detached on a second line; and section headers carry no counts. Since each
category section contains a single preview orientation, preview area height
can be section-aware instead of one fixed height for all cards.

## What Changes

- Section-aware preview areas: `Horizontal` cards get a short, wide preview
  area (the strip fills the width instead of floating in a tall box);
  `Vertical` cards get a tall preview area; `Minimal`/`User` keep a
  medium area. Preview images remain contain-fit (never cropped/stretched)
  inside a matte preview frame (dark backing + inner border drawn by the
  card paint) so letterboxing looks intentional, not accidental.
- Pinned Stock hero card: enlarge its preview area (matte-framed, roughly
  16:9), keep title/`Active` pill/description, and align the `Edit YAML`
  action vertically centered on the right instead of the bottom corner.
- Toolbar on one row: the search field flexes to fill the available width
  (explicit width driven from the toolbar width, like the palette search
  fix), category chips stay fixed, and `User Themes Folder` sits
  right-aligned on the same row at all window widths.
- Section headers show the visible theme count (e.g. `Horizontal · 4`) with
  the existing hairline rule.
- Card footers tighten: name + `Active` badge, author/source/category meta
  on one muted line, and `Edit YAML` as a subtle ghost button; active card
  keeps the cyan highlight. No interaction semantics change: click still
  applies immediately, search/filter behavior and pinning rules unchanged.

## Capabilities

### New Capabilities

<!-- None. Presentation refinement of the existing mural. -->

### Modified Capabilities

- `mangohud-next-config-and-ui`: the Themes mural requirements gain
  presentation rules — section-aware matte-framed preview areas, enlarged
  pinned Stock preview, single-row flexible toolbar, and counted section
  headers. Grouping, filtering, click-to-apply, pinning, dedup and
  secondary-action semantics are unchanged.

## Impact

- Code: `mangohud_next_ui.pas` only (mural layout metrics in
  `LayoutMural`, card/stock paint (matte preview frame), toolbar
  construction/width sync, section header captions). No model, config,
  registry or YAML changes.
- Specs: delta in `mangohud-next-config-and-ui` modifying the mural,
  search/filtering and secondary-actions requirements (scenario names
  preserved). No other capability touched.
- Compatibility: purely visual — persisted state, theme application,
  compiled `MangoHud.yml` and gallery data are untouched; light theme
  must keep the same layout with light tokens.
- Tests: GUI mural tests extended with layout assertions (search width
  fills row, folder button on toolbar row, horizontal preview area shorter
  than vertical, Stock preview area size) in both dark/light where the
  existing harness allows.
