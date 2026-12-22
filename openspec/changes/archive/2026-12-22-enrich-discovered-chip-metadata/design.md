# Design

## Context

`mangohud_next_discovery.pas` (`DiscoveredMetricToCatalogItem`) currently sets every discovered chip's `Description` to `'Discovered in installed mangohud-server (' + AMetric.BareKey + ')'`, humanizes `Title` from `BareKey` alone (dropping section context such as `RAM.` or `CPU_CORE.`), and `MockSampleTextForChip` in `mangohud_next_designer_model.pas` only handles the original ~50 built-in keys before falling back to `'12.4 <unit>'` / `'42 <unit>'` or echoing `DisplayLabel`. See `proposal.md` for motivation.

## Goals / Non-Goals

**Goals:**
- Give all 20 currently-discovered `mangohud-server` metrics first-class catalog entries in `BUILT_IN_CHIP_CATALOG` and `MockSampleTextForChip` so they show curated descriptions, clear titles, and realistic examples.
- Make the discovery fallback path produce section-aware titles, informative descriptions (with section/category, type, unit, and `MetricKey`), and unit/type-aware sample previews for any future unknown metrics.

**Non-Goals:**
- Changing `mangohud-server get_metrics` upstream JSON schema.
- Auto-inserting discovered chips into user layouts.
- Changing persisted `mangohud-next-discovery.json` file format.

## Decisions

### 1. Promote all 20 known metrics to `BUILT_IN_CHIP_CATALOG`

Built-in dedup in `mangohud_next_discovery.pas` already excludes any `get_metrics` leaf whose normalized `MetricKey` matches an entry in `BUILT_IN_CHIP_CATALOG`. Promoting the 20 metrics directly into `BUILT_IN_CHIP_CATALOG` and `MockSampleTextForChip` (in `mangohud_next_designer_model.pas`) gives them curated metadata with zero changes to the discovery state machine:

| Id | Title | Category | Kind | MetricKey | Role / Color | Prec / Unit | Sample |
|---|---|---|---|---|---|---|---|
| `app_frametime` | `App Frametime` | `Performance` | `mckMetric` | `APP_FRAMETIME` | `text` / `ffffff` | `2` / `ms` | `6.8 ms` |
| `app_frametime_min` | `App FT Min` | `Performance` | `mckMetric` | `APP_FRAMETIME_MIN` | `text` / `94a3b8` | `1` / `ms` | `MIN 5.6 ms` |
| `app_frametime_max` | `App FT Max` | `Performance` | `mckMetric` | `APP_FRAMETIME_MAX` | `text` / `94a3b8` | `1` / `ms` | `MAX 8.9 ms` |
| `app_frametimes` | `App Frametimes` | `Performance` | `mckGraph` | `APP_FRAMETIMES` | `text` / `ffffff` | `-1` / `ms` | `APP FRAMETIMES` |
| `hud_frametime` | `HUD Frametime` | `Performance` | `mckMetric` | `HUD_FRAMETIME` | `text` / `ffffff` | `2` / `ms` | `0.4 ms` |
| `hud_frametime_min` | `HUD FT Min` | `Performance` | `mckMetric` | `HUD_FRAMETIME_MIN` | `text` / `94a3b8` | `1` / `ms` | `MIN 0.2 ms` |
| `hud_frametime_max` | `HUD FT Max` | `Performance` | `mckMetric` | `HUD_FRAMETIME_MAX` | `text` / `94a3b8` | `1` / `ms` | `MAX 0.8 ms` |
| `hud_frametimes` | `HUD Frametimes` | `Performance` | `mckGraph` | `HUD_FRAMETIMES` | `text` / `ffffff` | `-1` / `ms` | `HUD FRAMETIMES` |
| `refresh_frametime` | `Refresh Frametime` | `Performance` | `mckMetric` | `REFRESH_FRAMETIME` | `text` / `ffffff` | `2` / `ms` | `6.9 ms` |
| `refresh_frametime_min` | `Refresh FT Min` | `Performance` | `mckMetric` | `REFRESH_FRAMETIME_MIN` | `text` / `94a3b8` | `1` / `ms` | `MIN 6.7 ms` |
| `refresh_frametime_max` | `Refresh FT Max` | `Performance` | `mckMetric` | `REFRESH_FRAMETIME_MAX` | `text` / `94a3b8` | `1` / `ms` | `MAX 7.2 ms` |
| `refresh_frametimes` | `Refresh Frametimes` | `Performance` | `mckGraph` | `REFRESH_FRAMETIMES` | `text` / `ffffff` | `-1` / `ms` | `REFRESH FRAMETIMES` |
| `focused` | `Window Focused` | `Engine & Display` | `mckMetric` | `FOCUSED` | `text` / `ffffff` | `-1` / `` | `Yes` |
| `focused_seats` | `Focused Seats` | `Engine & Display` | `mckMetric` | `FOCUSED_SEATS` | `text` / `ffffff` | `-1` / `` | `seat0` |
| `vram_total` | `VRAM Total` | `GPU` | `mckMetric` | `GPU.VRAM_TOTAL` | `vram` / `ad64c1` | `1` / `GiB` | `16.0 GiB` |
| `proc_gtt` | `Process GTT` | `GPU` | `mckMetric` | `GPU.PROCESS_GTT_USED` | `vram` / `ad64c1` | `1` / `GiB` | `0.3 GiB` |
| `cpu_core_freq` | `CPU Core Freq` | `CPU & RAM` | `mckMetric` | `CPU.CORE_FREQ` | `cpu` / `2e97cb` | `0` / `MHz` | `4650 MHz` |
| `ram_total` | `RAM Total` | `CPU & RAM` | `mckMetric` | `RAM.TOTAL` | `ram` / `c26693` | `1` / `GiB` | `32.0 GiB` |
| `media_album` | `Media Album` | `System & Extras` | `mckMetric` | `MEDIA_ALBUM` | `text` / `ffffff` | `-1` / `` | `Album Name` |
| `media_artist` | `Media Artist` | `System & Extras` | `mckMetric` | `MEDIA_ARTIST` | `text` / `ffffff` | `-1` / `` | `Artist Name` |

*Alternative considered:* Keeping them only in `mangohud-next-discovery.json` with a lookup table in `mangohud_next_discovery.pas`. Rejected because these 20 metrics are already shipped in upstream `mangohud-server`, should not appear as pending-new `✦` noise, and belong in the curated catalog alongside `VRAM Used`, `Frametime`, and `Media Title`.

### 2. Section-aware title & informative fallback description in `mangohud_next_discovery.pas`

- **Title**: When `Section` is `GPU`, `CPU`, `RAM`, or `CPU_CORE`, prefix the humanized `BareKey` with `'GPU '`, `'CPU '`, `'RAM '`, or `'CPU Core '` if the humanized title does not already start with that prefix (e.g., `RAM.TOTAL` -> `'RAM Total'`, `CPU_CORE.FREQ` -> `'CPU Core Freq'`, while `GPU.VRAM_TOTAL` stays `'VRAM Total'` if VRAM is kept, or `'GPU ...'` otherwise).
- **Description**: Format `DiscoveredMetricToCatalogItem`'s `Result.Description` using available metadata instead of only `BareKey`:
  - Include `Category` (or `Section`), `MetricKey`, `MetricType` (when non-empty), and `MetricUnit` (when non-empty), e.g.:
    `'<Category> metric (<MetricKey>, <type> in <unit>)'` or `'<Category> metric (<MetricKey>, <type>)'` when unitless, falling back to `'<Category> metric (<MetricKey>)'` on the binary-scan path where type/unit are absent.

### 3. Unit- and type-aware sample synthesis in `MockSampleTextForChip`

In `mangohud_next_designer_model.pas`:
- For `mckGraph` with `MetricKey <> ''`, return `StringReplace(UpperCase(AChip.MetricKey), '_', ' ', [rfReplaceAll])` (instead of always `'FRAMETIMES'`).
- For unknown `mckMetric` with `CustomUnit <> ''`, map common units to realistic sample values (`MHz` -> `'2400 MHz'`, `GiB`/`GB` -> `'8.0 GiB'`, `MiB`/`MB` -> `'512 MiB'`, `ms` -> `'6.9 ms'`, `%` -> `'45%'`, `W` -> `'125 W'`, `°C`/`C` -> `'62 °C'`, `RPM` -> `'1500 RPM'`, `mV` -> `'1050 mV'`, `Hz` -> `'144 Hz'`, `FPS` -> `'120 FPS'`) before falling back to formatted `12.4 <unit>` / `42 <unit>`.
- For unitless unknown `mckMetric`, return `'42'` when `Precision = 0`, `'12.4'` when `Precision > 0`, and `'sample'` (or a concise non-title placeholder) when `Precision < 0` (`string`), instead of echoing `AChip.DisplayLabel`.

## Risks / Trade-offs

- **[Existing discovery tests use `MEDIA_ALBUM` / `APP_FRAMETIMES` as synthetic unknown metrics]** → Update those test fixtures in `tests/logic/logic_test_cases.pas`, `tests/gui/gui_test_cases.pas`, and `tests/logic/fixtures/get_metrics_sample.json` to use synthetic unknown keys (e.g. `SYNTHETIC_ALBUM`, `SYNTHETIC_FRAMETIMES`) so discovery behavior remains thoroughly tested.
- **[Persisted `mangohud-next-discovery.json` on user machines]** → No migration needed: `ApplyDiscoveredItemsToCatalog` / `ReconcileDiscoveryState` already filters out metrics present in `BUILT_IN_CHIP_CATALOG` on the next scan.
