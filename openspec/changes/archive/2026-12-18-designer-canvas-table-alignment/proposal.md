# Proposal

## Why

The Designer canvas lays chips out in a left-to-right flow, while the
mangohud-next engine lays them out as a table with aligned columns, so the
canvas does not represent the live overlay: in a GPU/CPU section the CPU
values flush against the section's right edge in the engine while GPU values
end mid-width, yet the canvas shows both glued to their labels. The canvas
also never uses the `align`/`colspan`/`value_reserve` properties it exports,
so the WYSIWYG promise in the existing spec is broken for the most common
rows (label → value pairs).

## What Changes

- Canvas renders every section with the engine's table layout, generalized
  from the initially shipped two-column alignment after live validation
  exposed its limits: per-column widths are the widest span-1 cell, a
  `colspan` cell's width deficit goes to its last spanned column, and text
  inside a cell follows the chip's align state (engine Default resolves to
  left in column 1 and right in later columns; explicit values override).
  This covers long single-chip rows (e.g. a CPU name inflating column 1)
  and sections wider than two columns.
- Chip cell minimum widths honour `value_reserve` (default 4 characters,
  per-column override disables the default), mirroring the engine.
- Every chip is drawn as a visible rectangle ("piece") in the editor, sized
  to its table cell (column width in aligned sections, measured width
  elsewhere), so chip width/height, gaps, invisible spacers, and padding are
  legible at a glance. Chip rectangles are editor-only and never appear in
  exported preview images.
- The hover floating tag additionally shows the hovered chip's rendered
  `W × H` dimensions.
- Alignment semantics of the engine are treated as empirically derived and
  revisable: the approximation is validated against live PasCube previews
  and refined when a theme diverges, instead of attempting to replicate the
  engine's full table algorithm in this change.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `mangohud-next-config-and-ui`: the WYSIWYG canvas requirement gains
  table-style two-column label→value alignment, editor-visible chip
  rectangles, and dimensions in the hover tag.

## Impact

- `mangohud_next_designer_canvas.pas`: section/chip measurement and painting
  (column widths for eligible sections, chip rectangle rendering, hover tag
  content). Hitboxes already derive from the same chip rects.
- No model, YAML export, inspector, or theme file changes: `align`,
  `colspan`, and `value_reserve` keep round-tripping as today.
- Preview PNG export must stay rectangle-free (it renders with overlays
  off); anchored-window measurement and existing tests must keep passing.
