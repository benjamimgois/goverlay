# Proposal

## Why

Metric discovery currently reverse-engineers the installed `mangohud-server`
binary (fingerprint + printable-token scan anchored on known catalog names,
with category/YAML-reference inference from string clusters). Upstream now
ships the authoritative equivalent: `mangohud-next get_metrics` returns a
JSON schema of every metric (64 leaves in the reference output), structured
by source/section (`system.GPU`, `system.CPU`, `system.CPU_CORE`,
`system.RAM`, `system.GLOBAL`, `client.GLOBAL`, `client.GPU`) with each
metric's `type` (`int`/`float`/`string`/`float[]`/`uint64`) and default
`unit`. That replaces heuristic inference with deterministic mapping, gives
discovered chips correct precision/unit defaults, and identifies graph
series (`float[]`) the scan cannot detect. The D-Bus service
(`io.mangohud.socket`) auto-activates `mangohud-server --stop-on-idle`, so
the call also works with no HUD running, preserving today's
startup-discovery behavior. Builds older than the upstream feature (e.g.
the currently installed `v0.8.5-rc1-68`) lack the command, so the existing
binary scan stays as fallback during the transition. The same upstream
update adds a per-cell `border` option (`border: top`, or a list such as
`border: [top, bottom, left, right]`, with `border_color` and
`border_thickness`), which the Designer cannot yet express — today's chip
model only has a right-side separator, so this change also adds per-cell
borders to the model, canvas and Inspector.

## What Changes

- Add a new primary discovery source: run `mangohud-next get_metrics`
  (asynchronously, never blocking startup), parse the JSON, and map each
  leaf to the existing `TMhDiscoveredMetric` pipeline (same persisted
  seen/pending/popup state machine, same catalog injection, same
  never-auto-insert guarantee).
- Deterministic mapping from the JSON structure:
  - YAML reference / `MetricKey`: `system.GPU.*` and `client.GPU.*` →
    `GPU.KEY` (`[GPU, i, KEY]`); `system.CPU.*` → `CPU.KEY`;
    `system.RAM.*` → `RAM.KEY`; both `GLOBAL` sections → bare `KEY`;
    `system.CPU_CORE.*` → `CPU.CORE_*` (extends
    `MetricKeyToYamlValue` with a `CPU.CORE_FREQ` → `[CPU, core, FREQ]`
    branch alongside the existing `CORE_LOAD`).
  - Palette category by section (GPU→`GPU`, CPU/CPU_CORE/RAM→`CPU & RAM`,
    `system.GLOBAL`→`System & Extras`, `client.GPU`→`GPU`); `client.GLOBAL`
    is mixed, so non-built-in keys there default by type (numeric/`float[]`
    →`Performance`, `string`→`Engine & Display`) and remain findable via
    palette search.
  - Items whose normalized `MetricKey` already exists in the built-in
    catalog are not re-offered as discovered (built-in curated
    title/color/precision/format wins, as today).
- Carry each metric's `type` and `unit` through discovery into the catalog
  item: `int`/`uint64` → precision 0, `float` → numeric precision,
  `string` → non-numeric (precision -1), and default `unit` becomes the
  chip's custom unit; `float[]` series are offered as graph-kind chips.
- Fingerprint becomes source-tagged: hash of the canonical metric list for
  the `get_metrics` source, binary fingerprint for the scan fallback.
  Discovered ids keep the existing `disc:<section>:<key>` derivation so
  the persisted seen set survives the source switch.
- Fallback ordering: try `get_metrics` first; on any failure (command
  missing, non-zero exit, invalid/empty JSON — i.e. older server builds)
  run the existing binary scan exactly as today. Silent degradation is
  preserved: if both sources yield nothing, the built-in catalog is used
  as-is with no banner/error.
- No changes to popup/seen lifecycle, palette presentation, or persisted
  layout formats for existing chips. The binary scan remains in the tree
  as fallback and is a removal candidate once `get_metrics` is in all
  supported server builds.
- Add per-cell borders to the Designer: each chip gains border-edge
  selection (top/bottom/left/right, any combination), `border_color` and
  `border_thickness`, persisted in the layout document, drawn on canvas,
  edited in the Chip Inspector, and emitted to `MangoHud.yml`
  (`border: top` for a single edge, `border: [top, bottom, ...]` list for
  several) only when at least one edge is set — layouts without borders
  compile byte-for-byte as before. Existing right-side separator settings
  (`separator_right` char/line) remain independent and unchanged.

## Capabilities

### New Capabilities

<!-- None. Discovery gains a new source feeding the existing capability. -->

### Modified Capabilities

- `mangohud-next-config-and-ui`: Designer chip model/canvas/Inspector gain
  per-cell border edges with color/thickness, emitted to YAML only when set
  (existing separator and scale behavior preserved).
- `mangohud-next-metric-discovery`: the fingerprint-gated scan and
  anchored-extraction requirements gain a primary `get_metrics` source
  (deterministic section→reference/category mapping, type/unit carry-over,
  JSON-hash fingerprint) with the binary scan demoted to fallback for
  builds without the command; persisted-state, popup, never-auto-insert,
  downgrade and seen-lifecycle requirements are unchanged in behavior
  (their "scan" wording is generalized to whichever source ran).

## Impact

- Code: `mangohud_next_designer_model.pas` (chip border fields,
  layout-JSON round-trip, YAML emission beside `separator_*`),
  `mangohud_next_designer_canvas.pas` (edge drawing inside chip rects),
  `mangohud_next_ui.pas` (Chip Inspector border controls);
  `mangohud_next_discovery.pas` (new `get_metrics` runner/parser,
  `TMhDiscoveredMetric` gains type/unit, source-tagged fingerprint,
  section→category/MetricKey mapping, dedup against built-in catalog by
  normalized `MetricKey`), `mangohud_next_designer_model.pas`
  (`MetricKeyToYamlValue` `CPU.CORE_FREQ` branch;
  `DiscoveredMetricToCatalogItem` precision/unit/graph handling).
  Invocation reuses the existing async discovery thread; no changes to
  `TMhDiscoveryState` lifecycle or palette/UI code paths beyond the
  catalog items produced.
- Specs: deltas in `mangohud-next-metric-discovery` (new source) and
  `mangohud-next-config-and-ui` (per-cell border). The upstream reference
  JSON (user-provided sample, 64 metrics) becomes the parser test fixture.
- Compatibility: seen/pending state persists across the source switch via
  stable `disc:` ids; layouts containing previously discovered chips are
  untouched (existing downgrade rule). Older server builds keep today's
  scan behavior byte-for-byte.
- Tests: logic/unit tests for the JSON parser + mapping (fixture = the
  reference `get_metrics` output, incl. `float[]`, `uint64`, missing
  `unit`, `CPU_CORE` mapping, built-in dedup); GUI discovery tests
  repointed to feed the parser instead of a fake binary where they
  asserted scan-specific behavior.
- Known limitation at capture time: the locally installed server build
  (`v0.8.5-rc1-68-gaa232a5a`) predates `get_metrics`, so end-to-end
  verification against a live server waits for an upstream build carrying
  the command; parser/mapping verification uses the captured reference
  output.
