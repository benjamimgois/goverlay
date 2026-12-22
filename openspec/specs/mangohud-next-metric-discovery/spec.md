# mangohud-next-metric-discovery Specification

## Purpose

Detects metrics added by newer MangoHud Next server builds by inspecting the
installed `mangohud-server` binary at runtime, so newly available metrics
reach the Designer palette without a GOverlay release carrying a catalog
update.

## Requirements

### Requirement: Fingerprint-gated discovery scan

GOverlay SHALL run metric discovery asynchronously at startup, never blocking
startup, and SHALL run it only when the installed server's recorded
source-tagged fingerprint changed or none is recorded: the fingerprint is a
hash of the `get_metrics` response when that source answered, otherwise the
`mangohud-server` binary fingerprint. Discovery SHALL try `get_metrics`
first and SHALL use the binary scan only as fallback.

#### Scenario: Server binary unchanged

- **WHEN** GOverlay starts and the recorded source-tagged fingerprint matches
  the current `get_metrics` response (or, on the fallback path, the installed
  `mangohud-server` binary)
- **THEN** no scan runs and no discovery UI is shown

#### Scenario: Server binary changed

- **WHEN** GOverlay starts and the current source fingerprint differs from
  the recorded one (or none is recorded)
- **THEN** a discovery scan runs in the background and startup is not delayed

### Requirement: Anchored candidate extraction

When the `get_metrics` source is unavailable, the fallback scan SHALL extract
candidate metric names from the `mangohud-server` binary string table only
from the neighborhoods of already-known catalog metric names (anchors), and
SHALL reject candidates already present in the built-in catalog, exact
duplicates, and tokens on the known-junk denylist. Candidates outside
anchored neighborhoods SHALL NOT be reported.

#### Scenario: New metric adjacent to known metrics

- **WHEN** the server binary contains an unknown uppercase metric token in
  the same string cluster as known catalog metric tokens
- **THEN** the token is reported as a discovered metric candidate

#### Scenario: Junk token near a cluster

- **WHEN** a token near a cluster matches the denylist (e.g. engine/vendor
  identifiers or format placeholders rather than metric names)
- **THEN** the token is not reported as a discovered metric

### Requirement: Category and reference inference

Metrics from `get_metrics` SHALL be presented with a section-aware human-readable title, an informative fallback description carrying section/category, type, unit (when present), and full metric key, a palette category mapped from their JSON section, and a YAML value reference (`GPU.KEY`, `CPU.KEY`, `RAM.KEY`, bare key for GLOBAL, and `CPU.CORE_*` under `system.CPU_CORE`). Fallback binary-scan items keep anchored-cluster inference. Items land in their mapped category, or "Uncategorized" if none.

#### Scenario: New GPU metric discovered

- **WHEN** a new metric appears under the GPU section of the `get_metrics`
  response (or in the GPU anchor cluster on the fallback path)
- **THEN** its chip compiles to a `[GPU, <index>, KEY]` value reference
  under the GPU category

#### Scenario: Title humanization

- **WHEN** a discovered metric such as `MEDIA_ALBUM` or `RAM.TOTAL` is presented
- **THEN** its title is section-aware (e.g., `"Media Album"`, `"RAM Total"`) and its description includes its section/category, type, unit (if present), and full metric key

### Requirement: Persisted discovery state

Discovered metric ids, the pending-new set, and the source-tagged server
fingerprint SHALL be persisted alongside the MangoHud Next state. On the
first run after this feature exists, all then-current catalog entries SHALL
be seeded as seen so nothing is announced as new. A server that is absent,
unreachable via `get_metrics`, or unscannable SHALL NOT advance the seen
state.

#### Scenario: First run after the feature ships

- **WHEN** GOverlay starts for the first time with discovery state absent
- **THEN** no banner is shown and existing catalog metrics are not flagged
  as new

#### Scenario: Server not installed

- **WHEN** no `mangohud-server` binary exists at any known location and
  `mangohud-next get_metrics` is unavailable
- **THEN** discovery state is left unchanged and the built-in catalog is
  used as-is

### Requirement: Popup announcement of new metrics

When the pending-new set is non-empty at startup or becomes non-empty after
a scan, GOverlay SHALL show a popup listing every pending-new metric by
title and inferred category, with an action that reveals the palette.
The popup SHALL be shown at most once per session;
closing it SHALL NOT mark items seen.

#### Scenario: New metrics discovered

- **WHEN** a scan finds metrics not in the seen set
- **THEN** a popup lists all of them and their palette cards appear flagged
  in their inferred categories

#### Scenario: Popup closed but chips unseen

- **WHEN** the user closes the popup without using the new chips
- **THEN** the chips remain pending-new in the palette on later runs

### Requirement: Discovered chips never auto-insert

Discovery SHALL only add entries to the palette catalog. It SHALL NOT
modify the user's Designer document, layouts, themes, or emitted YAML;
a discovered metric enters a layout only when the user inserts its chip.

#### Scenario: Discovery with an existing layout

- **WHEN** new metrics are discovered while a user layout exists
- **THEN** the layout and its compiled YAML are byte-for-byte unchanged
  until the user inserts a discovered chip

### Requirement: Silent degradation when unscannable

If `get_metrics` is unavailable, fails, or returns invalid/empty output,
discovery SHALL fall back to the binary scan; if the scan also cannot locate
anchor metric names (missing server, different architecture/layout, or
upstream no longer storing literal metric names), discovery SHALL disable
itself silently: no banner, no error, and the built-in catalog remains fully
functional.

#### Scenario: Anchors not found

- **WHEN** `get_metrics` is unavailable and the scan cannot locate the known
  anchor tokens in the binary
- **THEN** GOverlay records nothing, shows nothing, and the palette keeps
  using the built-in catalog

### Requirement: Server downgrade keeps user chips

When a later server build no longer contains a previously discovered
metric, the metric SHALL disappear from the palette's new/discovered
offering, but chips already placed in user layouts SHALL be left untouched.

#### Scenario: Discovered metric removed upstream

- **WHEN** a rescanned server binary no longer contains a discovered token
- **THEN** it is no longer offered as new in the palette, and any user chip
  already using it remains in the layout unchanged

### Requirement: Seen lifecycle

A discovered metric SHALL stop being flagged as new when the user inserts
its chip into the canvas. Dismissing the banner alone SHALL NOT mark it
seen.

#### Scenario: First insertion clears the new flag

- **WHEN** the user drags or clicks a flagged-new discovered chip onto the
  canvas
- **THEN** that chip is no longer flagged as new in subsequent sessions

### Requirement: get_metrics section mapping and built-in dedup

The `get_metrics` source SHALL map each JSON leaf by its section to a
MetricKey (`GPU.*`→`GPU.KEY`, `CPU.*`→`CPU.KEY`, `RAM.*`→`RAM.KEY`,
GLOBAL sections→bare key, `CPU_CORE.*`→`CPU.CORE_*`) and a palette category
by section, and SHALL NOT re-offer leaves whose normalized MetricKey
already exists in the built-in catalog.

#### Scenario: Known metric is not re-offered as discovered

- **WHEN** `get_metrics` returns a leaf whose MetricKey exists in the
  built-in catalog (e.g. `GPU.TEMP`)
- **THEN** no discovered duplicate is added and the built-in entry keeps
  its curated title, color, precision and format

#### Scenario: Per-core metric maps to indexed CPU reference

- **WHEN** `get_metrics` returns `system.CPU_CORE.LOAD` (or `FREQ`)
- **THEN** the discovered chip compiles to `[CPU, <core>, LOAD]` (or
  `FREQ`) and appears under the CPU & RAM category

### Requirement: Type and unit carry-over to discovered chips

Each `get_metrics` leaf's `type` and `unit` SHALL carry into its discovered catalog item: `int`/`uint64` and numeric types yield numeric precision defaults, `string` yields a non-numeric item, a present `unit` becomes the chip's default custom unit, `float[]` leaves SHALL be offered as graph-kind chips, and preview sampling SHALL synthesize plausible unit- and type-aware sample values instead of echoing the chip title.

#### Scenario: Numeric metric with unit

- **WHEN** `get_metrics` returns a `float` leaf with unit `W` that is not in
  the built-in catalog
- **THEN** its discovered chip shows numeric formatting with `W` as its
  default unit and previews a plausible wattage sample (e.g., `125 W`)

#### Scenario: Unitless or string metric sample synthesis

- **WHEN** `get_metrics` returns a unitless `string` or numeric leaf that is not in the built-in catalog
- **THEN** its palette and canvas preview displays a plausible type-aware sample value rather than repeating the chip's title

#### Scenario: Series metric becomes a graph chip

- **WHEN** `get_metrics` returns a `float[]` leaf (e.g. a frametimes series)
- **THEN** the discovered palette entry inserts as a graph chip bound to
  that metric, not as a scalar value chip

### Requirement: Source precedence with silent fallback

Discovery SHALL prefer `get_metrics` whenever it exits successfully with
valid non-empty JSON, and SHALL run the binary scan only when the command is
missing, fails, or returns invalid/empty output; the seen/pending state
machine SHALL then reconcile identically regardless of which source
produced the current metric set.

#### Scenario: Older server build falls back to binary scan

- **WHEN** the installed `mangohud-next` has no `get_metrics` command (or it
  fails) and the server binary changed
- **THEN** the anchored binary scan runs exactly as before and its results
  populate the same pending-new state

#### Scenario: Source switch preserves seen state

- **WHEN** discovery previously ran via the binary scan and a later run
  answers via `get_metrics` with overlapping metrics
- **THEN** already-seen metrics are not re-announced as new, because
  discovered ids keep the stable `disc:<section>:<key>` derivation across
  sources

### Requirement: Curated built-in coverage for known upstream metrics

The built-in chip catalog SHALL include curated entries (title, description, realistic mock sample, role/color, precision, and unit) for all 20 upstream `mangohud-server` metrics currently surfaced in runtime discovery (covering `APP_FRAMETIME*`, `HUD_FRAMETIME*`, `REFRESH_FRAMETIME*`, `FOCUSED`, `FOCUSED_SEATS`, `GPU.VRAM_TOTAL`, `GPU.PROCESS_GTT_USED`, `CPU.CORE_FREQ`, `RAM.TOTAL`, `MEDIA_ALBUM`, and `MEDIA_ARTIST`), so built-in dedup excludes them from pending-new discovery.

#### Scenario: Promoted upstream metrics render curated metadata

- **WHEN** GOverlay runs against a `mangohud-server` exposing those 20 metrics
- **THEN** each appears in its canonical category with its curated description and realistic mock sample, and none are flagged as discovered/pending-new
