# Tasks

## 1. Promote Known Upstream Metrics to Built-in Catalog

- [x] 1.1 Add the 20 upstream `mangohud-server` metrics (`APP_FRAMETIME`, `APP_FRAMETIME_MIN`, `APP_FRAMETIME_MAX`, `APP_FRAMETIMES`, `HUD_FRAMETIME`, `HUD_FRAMETIME_MIN`, `HUD_FRAMETIME_MAX`, `HUD_FRAMETIMES`, `REFRESH_FRAMETIME`, `REFRESH_FRAMETIME_MIN`, `REFRESH_FRAMETIME_MAX`, `REFRESH_FRAMETIMES`, `FOCUSED`, `FOCUSED_SEATS`, `GPU.VRAM_TOTAL`, `GPU.PROCESS_GTT_USED`, `CPU.CORE_FREQ`, `RAM.TOTAL`, `MEDIA_ALBUM`, `MEDIA_ARTIST`) to `BUILT_IN_CHIP_CATALOG` in `mangohud_next_designer_model.pas` with curated titles, descriptions, roles/colors, precisions, and units; verify via `logic_tests` that all 20 resolve via `FindChipCatalogItem` and are excluded from `mangohud-next` discovery dedup.
- [x] 1.2 Add explicit mock sample entries for those 20 metrics in `MockSampleTextForChip` in `mangohud_next_designer_model.pas` (including distinct `mckGraph` labels for `APP_FRAMETIMES`, `HUD_FRAMETIMES`, `REFRESH_FRAMETIMES`); verify via `logic_tests` that `MockSampleTextForCatalogItem` returns the curated sample (not the title) for every promoted chip.

## 2. Enrich Discovery Fallback Metadata & Sample Synthesis

- [x] 2.1 Update title humanization in `mangohud_next_discovery.pas` to prefix section context when the bare key omits it (e.g., `RAM.TOTAL` -> `"RAM Total"`, `CPU_CORE.FREQ` -> `"CPU Core Freq"`), and enrich `DiscoveredMetricToCatalogItem`'s `Description` with category/section, metric type, unit (when present), and full `MetricKey`; verify with unit tests in `tests/logic/logic_test_cases.pas`.
- [x] 2.2 Update `MockSampleTextForChip` in `mangohud_next_designer_model.pas` so unknown discovered metrics synthesize plausible unit-aware samples (`MHz`, `GiB`, `ms`, `%`, `W`, `°C`, `RPM`, `mV`, `Hz`, `FPS`) and type-aware unitless samples (numeric/string/graph) instead of echoing `DisplayLabel`; verify with unit tests in `tests/logic/logic_test_cases.pas`.

## 3. Update Discovery Tests & Verify Integration

- [x] 3.1 Update synthetic unknown metric keys in `tests/logic/logic_test_cases.pas`, `tests/gui/gui_test_cases.pas`, and `tests/logic/fixtures/get_metrics_sample.json` where `MEDIA_ALBUM` / `APP_FRAMETIMES` were used as stand-ins for unknown metrics, and run `make test-logic` and `make test-gui` (`--ws=qt6`) to confirm all tests pass.
- [x] 3.2 Build `goverlay` (`lazbuild --ws=qt6 goverlay.lpi`) and verify zero compilation errors.
