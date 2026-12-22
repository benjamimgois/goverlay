# Design

## Context

See `proposal.md` for motivation. Current state:

- `mangohud_next_discovery.pas` (1057 lines) owns the whole pipeline:
  `TMhDiscoveryThread` (async) → `RunDiscoveryScan` (binary fingerprint gate →
  anchored token scan → reconcile `TMhDiscoveryState` seen/pending/announced
  → persist JSON state file) → `DiscoveredMetricToCatalogItem` →
  `SetDiscoveredChipCatalogItems` in the designer model. The reconcile logic
  (prune vanished pendings, add unseen as pending, save) is embedded in
  `RunDiscoveryScan` around the scan call.
- `TMhDiscoveredMetric` carries Id (`disc:<section>:<key>`), BareKey,
  Section/SectionName, Category, Title, MetricKey, Color, Role — no type or
  unit. `DiscoveredMetricToCatalogItem` therefore defaults every discovered
  chip to precision -1 / `mumAuto`.
- Catalog `MetricKey` forms are dot-prefixed (`GPU.TEMP`, `CPU.LOAD`,
  `RAM.USED`, `GPU.PROCESS_LOAD`) converted by `MetricKeyToYamlValue`
  (`[GPU,i,KEY]`, `[CPU,KEY]` except `CPU.CORE_LOAD`→`[CPU,core,LOAD]`,
  `[RAM,KEY]`, bare otherwise). `CPU.CORE_FREQ` has no branch yet.
- Upstream transport: `mangohud-next` is a shell wrapper whose info commands
  (`get_system`, `get_clients`, `toggle_hud`, …) are D-Bus calls to
  `io.mangohud.socket`; the service file auto-activates
  `mangohud-server --stop-on-idle`, so a call works with no HUD running.
  The reference `get_metrics` output (user-provided, 64 leaves) is
  `{system:{GPU,CPU,CPU_CORE,RAM,GLOBAL}, client:{GLOBAL,GPU}}` with leaf
  `{value:null,type,unit?}`. The locally installed build
  (`v0.8.5-rc1-68-gaa232a5a`) predates the command.

## Goals / Non-Goals

**Goals:**

- Make `get_metrics` the primary discovery source with deterministic
  section→MetricKey/category mapping, reusing the existing
  state/popup/catalog pipeline unchanged.
- Carry `type`/`unit` into discovered chips (precision, custom unit,
  graph kind for `float[]`) instead of today's generic defaults.
- Preserve behavior byte-for-byte on builds without the command (fallback
  scan) and preserve seen state across source switches (stable ids).

**Non-Goals:**

- No live-value polling (`value` is always null in the schema output; this
  change does not add a metrics reader).
- No removal of the binary scan in this change (fallback during
  transition; removal is a later cleanup once supported builds all ship
  `get_metrics`).
- No changes to built-in catalog entries, palette UI, popup, or Designer
  document/YAML formats.

## Decisions

### 1. Invoke the CLI wrapper, not raw D-Bus

Discovery runs `mangohud-next get_metrics` as a subprocess from the existing
background thread, capturing stdout with a bounded wait (server
auto-activation can take a few seconds on first call; timeout generous,
failure = fallback). Reusing the wrapper inherits upstream's D-Bus reply
unescaping and any future transport changes, matching how the wrapper
already exposes `get_system`/`get_clients`.

Alternative rejected: `busctl` D-Bus calls directly — duplicates the
wrapper's string-reply parsing and couples Goverlay to the D-Bus signature
instead of the stable CLI surface upstream committed to.

### 2. One reconcile path, two sources

Extract the reconcile block from `RunDiscoveryScan` into a shared
`ReconcileDiscovered(AState, Found, NewFingerprint)` used by both sources.
`TMhDiscoveryThread.Execute` becomes: try `get_metrics` (run + parse) → if
it yields a non-empty validated metric list, reconcile with a `gm:`-tagged
hash fingerprint (canonical sorted `section.key:type:unit` lines); else fall
through to today's binary scan unchanged. The recorded fingerprint keeps a
single field with a source prefix (`gm:`/`bin:`), so a source switch never
compares equal and always reconciles once, while `disc:<section>:<key>` ids
(SectionName `GLOBAL`→`BARE` to match scan-era ids for extras) keep the
seen set stable.

Alternative rejected: replacing the scan entirely now — the installed base
includes builds without the command (verified locally), and silent
degradation would lose discovery there.

### 3. Deterministic mapping table (no inference on the primary path)

| JSON section | MetricKey | Palette category |
|---|---|---|
| `system.GPU`, `client.GPU` | `GPU.KEY` | `GPU` |
| `system.CPU` | `CPU.KEY` | `CPU & RAM` |
| `system.CPU_CORE` | `CPU.CORE_KEY` | `CPU & RAM` |
| `system.RAM` | `RAM.KEY` | `CPU & RAM` |
| `system.GLOBAL` | bare `KEY` | `System & Extras` |
| `client.GLOBAL` | bare `KEY` | by type: numeric/`float[]`→`Performance`, `string`→`Engine & Display` |

`MetricKeyToYamlValue` gains `CPU.CORE_FREQ`→`[CPU,core,FREQ]` beside the
existing `CORE_LOAD` branch. Dedup compares normalized (uppercase)
MetricKey against the built-in catalog; matches are skipped so curated
entries win. Unknown future sections map generically (raw section as
MetricKey prefix, `Uncategorized`) rather than failing the parse; unknown
types degrade to string-like handling. `float[]` leaves become graph-kind
catalog items (`value: null` is ignored — schema only).

### 4. Type/unit flow into the catalog item

`TMhDiscoveredMetric` gains `MetricType`/`MetricUnit` (persisted in the
state JSON with load-defaults for backward compatibility).
`DiscoveredMetricToCatalogItem`: `int`/`uint64`→precision 0, `float`→1,
`string`→-1, present `unit`→`mumCustom`+`DefaultCustomUnit=unit` (else
`mumAuto`), `float[]`→graph kind. Mock-sample generation falls back to a
type/unit-synthesized sample for keys the curated sample table doesn't
cover.

### 5. Per-cell border rides the existing separator machinery

Upstream also added per-cell borders (`border: top` or
`border: [top, bottom, left, right]`, `border_color`,
`border_thickness`). The chip model gains `BorderEdges` (a set persisted
as layout-JSON `border` list, omitted when empty), `BorderColor` and
`BorderThickness` (default 1, omitted on emission when 1, mirroring
`separator_thickness`), with Clone/ToJson/FromJson support and legacy
layouts loading borderless by default. YAML emission sits beside the
existing `separator_*` keys in `ChipToInlineYaml`: scalar for one edge,
flow list for several, `border_color` sanitized like other colors, and
thickness emitted through the same `ScaledInt(window×section)` scaling
the section separator already uses — so at scale 1.0 and with no edges
selected, compiled YAML is byte-identical to today. Canvas drawing
strokes the selected edges just inside the chip rect (pen width =
effective thickness), distinct from the editor selection outline.
Inspector adds four edge toggles plus a swatch-paired hex color and a
thickness spin to the Chip Appearance category — multi-select toggles,
not the single-choice segmented pattern the separator uses, because edges
combine. `separator_right` (char/line) stays independent: a right border
edge and a char separator can coexist, emitting both key sets.

Alternative rejected: reusing `SeparatorRight` extended to four edges —
its char/line semantics and right-only emission don't fit edge lists, and
overloading it would break existing layouts' YAML.

## Risks / Trade-offs

- [Local server build lacks `get_metrics`] → Fallback scan covers it;
  end-to-end verification against a live new build is deferred until
  upstream ships it here — parser/mapping are verified against the captured
  reference output as a fixture.
- [Server auto-activation latency/failure on first call] → Bounded wait in
  the background thread; any failure silently falls through to the scan,
  so worst case is today's behavior plus one failed subprocess.
- [JSON schema drift (new sections/types)] → Generic mapping for unknown
  sections/types (never a hard parse failure); `validate` still requires
  the top-level object with `system`/`client` maps and ≥1 leaf.
- [`float[]` graph-kind insertion behavior in canvas] → Reuse the existing
  graph-chip insertion path used by built-in graph widgets; GUI test
  inserts a discovered graph chip and compiles YAML before marking done.
- [Seen-state churn if id derivation differs per source] → Mitigated by
  keeping `disc:<section>:<key>` ids (GLOBAL→BARE); at worst, overlap
  misses re-announce once, which the popup/seen lifecycle already handles.

## Migration Plan

1. Land parser + mapping + source precedence behind the existing discovery
   thread; no config/state migration (new record fields optional in the
   state JSON, unknown fields ignored by older builds).
2. Rollback: revert the commit — state files written by the new code load
   in the old code (extra fields ignored), layouts untouched.
3. Follow-up (separate change, when supported builds all ship
   `get_metrics`): delete the binary-scan fallback.

## Open Questions

- Exact exit/stderr behavior of `get_metrics` on a build that has it but no
  reachable server (timeout vs immediate error) — confirm once a new build
  is installed locally; the bounded-wait + fallback design absorbs either.
- Whether upstream will add `category` to leaves later (would simplify the
  mapping table) — generic section mapping already handles additions.
