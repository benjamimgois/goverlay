## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Curated built-in coverage for known upstream metrics

The built-in chip catalog SHALL include curated entries (title, description, realistic mock sample, role/color, precision, and unit) for all 20 upstream `mangohud-server` metrics currently surfaced in runtime discovery (covering `APP_FRAMETIME*`, `HUD_FRAMETIME*`, `REFRESH_FRAMETIME*`, `FOCUSED`, `FOCUSED_SEATS`, `GPU.VRAM_TOTAL`, `GPU.PROCESS_GTT_USED`, `CPU.CORE_FREQ`, `RAM.TOTAL`, `MEDIA_ALBUM`, and `MEDIA_ARTIST`), so built-in dedup excludes them from pending-new discovery.

#### Scenario: Promoted upstream metrics render curated metadata

- **WHEN** GOverlay runs against a `mangohud-server` exposing those 20 metrics
- **THEN** each appears in its canonical category with its curated description and realistic mock sample, and none are flagged as discovered/pending-new
