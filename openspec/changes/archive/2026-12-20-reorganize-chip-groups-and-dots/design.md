# Design

## Context

See `proposal.md` for motivation. Current state:

- Categories are plain strings on catalog records
  (`TMhChipCatalogItem.Category` in `mangohud_next_designer_model.pas`);
  the palette groups by them and collapses by hardcoded name list in the
  Designer constructor (`FPaletteCollapsed`).
- Palette iteration is grouped by category in first-appearance order
  (`BuildPaletteCategoryOrder`, from `discover-mangohud-next-metrics`),
  which also forces any trailing "Uncategorized" group last. Built-in
  first-appearance happens to match the desired order today except that
  Engine & Display items are interleaved inside the Performance block of
  the catalog array.
- Dots come from `PaletteDotColorOf` (`mangohud_next_ui.pas`): key-prefix
  rules (VRAM/GTT purple, `GPU.*`/role-gpu green, `CPU.*` blue, `RAM.*`
  pink, `ENGINE_NAME` red, else slate; divider/spacer/graph use their own
  default colour). Fixed colours in both themes by design.
- This change's spec delta extends the requirement text as already
  modified by the in-flight `discover-mangohud-next-metrics` change, so
  the two deltas compose in either archive order.

## Goals / Non-Goals

**Goals:**

- Engine-context chips get their own group; CPU identity chips join
  CPU & RAM; palette order becomes an explicit canonical list.
- Dots encode the (new) group for every chip, including Performance and
  the data widgets, using only existing Stock/token colours.

**Non-Goals:**

- Changing chip defaults, sample colours, YAML emission, canvas
  rendering, or any persisted format (layouts store kind + metric key).
- Renaming existing groups, adding a Memory group, or splitting data
  widgets into their own group.
- i18n of category names (they are currently hardcoded English).

## Decisions

### Category moves are string-only in the catalog

Move by changing `Category` on exactly eight items:
`engine_name`, `vulkan_driver`, `refresh_fps`, `hdr`, `anti_lag`,
`resolution` → `Engine & Display`; `cpu_name`, `cpu_governor` →
`CPU & RAM`. Catalog array order is left untouched: within-group order
follows array order, which for Engine & Display yields Engine, Vulkan
Driver, Refresh FPS, HDR, Anti-Lag, Resolution — acceptable, and avoids
churn in a 60-entry literal. (Alternative considered: physically
regrouping the array — rejected as diff noise with no behavioural gain,
since palette order comes from the canonical list below, not array
position.)

### Canonical group order is an explicit list

`BuildPaletteCategoryOrder` returns: `Performance`, `GPU`,
`CPU & RAM`, `Engine & Display`, `System & Extras`,
`Widgets & Layout`, `Uncategorized` (discovery items whose inference
yielded no category; normally absent), followed by any other unknown
categories in first-appearance order. This replaces pure
first-appearance ordering, which would place Engine & Display second
(its first item sits inside the Performance block). Collapsed-by-default
is every group except Performance (`GPU`, `CPU & RAM`,
`Engine & Display`, `System & Extras`, `Widgets & Layout`,
`Uncategorized`).

### Dot colour resolution order

`PaletteDotColorOf` reworks to, in order:

1. Memory subfamily by key (`GPU.VRAM*`, `GPU.GTT_USED`,
   `GPU.PROCESS_VRAM_USED`) → purple `ad64c1` (unchanged; checked before
   GPU so VRAM keeps its distinct dot inside the GPU group).
2. Data-widget kinds (`mckGraph`, `mckProgress`, `mckExec`) → cyan
   `22d3ee`. Layout widgets (`mckText`, `mckIcon`, `mckDivider`,
   `mckSpacer`) → slate `94a3b8` (icon loses its role-green by design).
3. By category for known groups: Performance → red `eb5b5b`;
   Engine & Display → amber `d97706`; GPU → green `2e9762`;
   CPU & RAM → key family split (CPU keys blue `2e97cb`, RAM keys pink
   `c26693`, other bare CPU-group keys blue); System & Extras → slate.
4. Fallback for `Uncategorized` and unknown categories: metric-key
   prefix rules as today (`GPU.` green, `CPU.`/`CPU_` blue, `RAM.` pink,
   `ENGINE_NAME` red, else slate).

Category-based rules use `Item.Category`; pending items carry their
inferred category from birth and take step 3 like built-ins. For
`Uncategorized` the category is intentionally meaningless for colour,
hence step 4.

### Search behaviour follows categories

Category text is searchable today; after the move, searching
"performance" no longer matches Engine (still found via title/key), and
"engine" finds the group header. Accepted as intended taxonomy.

## Risks / Trade-offs

- [Users' muscle memory: Engine/Vulkan Driver leave the default-expanded
  Performance group] → Engine & Display also starts expanded; net
  palette height when fully expanded is unchanged.
- [Canonical list drifts from catalog if a future item introduces a new
  category] → Unknown categories append in first-appearance order; no
  crash, just unprioritised placement until the list is updated.
- [Dot for Icon changes green → slate] → Intended (layout primitive, no
  data); called out in spec scenario.
- [Two in-flight changes modify the same requirement] → This delta is
  based on the discovery change's modified text (including its
  discovered-items sentence, updated for born-in-category grouping), so
  either archive order preserves both behaviours.

## Migration Plan

Palette-local only; no data migration. Rollback = revert category
strings and dot function; layouts/YAML are unaffected either way.

## Open Questions

- None blocking. Whether data widgets later get their own group is a
  deliberate non-goal for now.
