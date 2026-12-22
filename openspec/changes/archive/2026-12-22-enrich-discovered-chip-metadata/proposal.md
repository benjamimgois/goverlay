# Proposal

## Why

The 20 metrics currently discovered at runtime from `mangohud-server get_metrics` appear in the Designer palette with generic `"Discovered in installed mangohud-server (<KEY>)"` descriptions, bare sectionless titles (such as `"Freq"` and `"Total"`), and generic or title-echoing sample previews (such as `"Focused"`, `"Focused Seats"`, `"42 MHz"`, and `"12.4 GiB"`). Any future unknown metric discovered from newer `mangohud-server` builds also hits the same generic fallback path.

## What Changes

- Promote the 20 currently-discovered upstream `mangohud-server` metrics into `BUILT_IN_CHIP_CATALOG` and `MockSampleTextForChip` in `mangohud_next_designer_model.pas` with curated titles, descriptions, realistic sample values, roles, precisions, and units:
  - **Performance (12):** `APP_FRAMETIME`, `APP_FRAMETIME_MIN`, `APP_FRAMETIME_MAX`, `APP_FRAMETIMES`, `HUD_FRAMETIME`, `HUD_FRAMETIME_MIN`, `HUD_FRAMETIME_MAX`, `HUD_FRAMETIMES`, `REFRESH_FRAMETIME`, `REFRESH_FRAMETIME_MIN`, `REFRESH_FRAMETIME_MAX`, `REFRESH_FRAMETIMES`
  - **Engine & Display (2):** `FOCUSED`, `FOCUSED_SEATS`
  - **GPU (2):** `GPU.VRAM_TOTAL`, `GPU.PROCESS_GTT_USED`
  - **CPU & RAM (2):** `CPU.CORE_FREQ`, `RAM.TOTAL`
  - **System & Extras (2):** `MEDIA_ALBUM`, `MEDIA_ARTIST`
- Improve fallback synthesis for future unknown discovered metrics in `mangohud_next_discovery.pas` and `mangohud_next_designer_model.pas`:
  - Prefix sectionless bare titles with their section context when needed (e.g. `RAM.TOTAL` -> `"RAM Total"`, `CPU_CORE.FREQ` -> `"CPU Core Freq"`).
  - Generate an informative fallback description that includes section/category, metric type, unit (when present), and full `MetricKey`.
  - Generate unit- and type-aware sample values in `MockSampleTextForChip` (plausible samples by unit such as `MHz`, `GiB`, `ms`, `%`, `W`, `°C`, `RPM`, `mV`, `Hz`, `FPS`, and type-aware samples for unitless numeric/string/graph metrics instead of echoing the chip title).

## Capabilities

### New Capabilities

<!-- None -->

### Modified Capabilities

- `mangohud-next-metric-discovery`: Enrich discovered metric presentation with section-aware title humanization, informative fallback descriptions carrying section/type/unit metadata, unit/type-aware mock sample synthesis, and built-in catalog promotion of the 20 known upstream metrics.

## Impact

- `mangohud_next_designer_model.pas`: `BUILT_IN_CHIP_CATALOG` entries and `MockSampleTextForChip` mappings/fallback synthesis.
- `mangohud_next_discovery.pas`: `DiscoveredMetricToCatalogItem` title and description synthesis.
- `tests/logic/logic_test_cases.pas`, `tests/gui/gui_test_cases.pas`, `tests/logic/fixtures/get_metrics_sample.json`: Update discovery tests that used `MEDIA_ALBUM` / `APP_FRAMETIMES` as synthetic unknown metrics and add coverage for the enriched metadata and fallback synthesis.
