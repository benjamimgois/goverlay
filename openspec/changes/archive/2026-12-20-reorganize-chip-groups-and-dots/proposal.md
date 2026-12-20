# Proposal

## Why

The chip palette's groups mix measurements with context: `Engine`, `Vulkan
Driver`, `Resolution`, `Refresh FPS`, `HDR` and `Anti-Lag` sit in
Performance even though they describe the rendering context, not frame
pacing, while `CPU Model`/`Governor` sit in System & Extras although
`GPU Name` lives in GPU. The role dot only distinguishes hardware families
(GPU/VRAM/CPU/RAM) — every Performance, System and most widget chips share
the same grey dot, so it carries no grouping information for half the
palette.

## What Changes

- New palette group **Engine & Display** receives `Engine`, `Vulkan
  Driver`, `Resolution`, `Refresh FPS`, `HDR` and `Anti-Lag` from
  Performance. Performance then contains only frame-pacing measurements
  (FPS variants, frametime family, frame count).
- `CPU Model` and `Governor` move from System & Extras to CPU & RAM,
  mirroring `GPU Name` in GPU.
- Palette group order becomes canonical: Performance, GPU, CPU & RAM,
  Engine & Display, System & Extras, Widgets & Layout, Uncategorized
  (discovery items whose category inference failed). Every group starts
  collapsed except Performance.
- Role dots become group-coded with fixed Stock colours: Performance
  red (`eb5b5b`), Engine & Display amber (`d97706`), GPU green
  (`2e9762`), VRAM/GTT memory purple (`ad64c1`), CPU blue (`2e97cb`),
  RAM pink (`c26693`), System & Extras slate (`94a3b8`), data widgets
  (graph/progress/exec) cyan (`22d3ee`), layout widgets slate.
- Discovered metrics are born in their inferred category and keep their
  family dot while pending; the accent border + ✦ flag remains the
  pending signal. Sample text colours and chip defaults are unchanged
  (palette-local change only).

## Capabilities

### New Capabilities

<!-- none -->

### Modified Capabilities

- `mangohud-next-config-and-ui`: the searchable chip palette requirement
  gains the new group taxonomy, canonical group order and group-coded
  role dots. (Delta is based on the requirement text as modified by the
  in-flight `discover-mangohud-next-metrics` change, so archiving either
  change first does not lose the other's sentences.)

## Impact

- Affected code: catalog category strings in
  `mangohud_next_designer_model.pas` (moved items only); canonical
  category ordering in `BuildPaletteCategoryOrder`
  (`mangohud_next_ui.pas`, built during `discover-mangohud-next-metrics`);
  dot derivation in `PaletteDotColorOf` (`mangohud_next_ui.pas`).
- No persistence impact: layouts/themes store chips by kind + metric key,
  never by category or catalog index; palette collapse state is in-memory
  with hardcoded defaults.
- Visible side effect (intended): palette grouping/order and dot colours
  change; inserted chips, defaults, YAML output and canvas rendering are
  untouched.
