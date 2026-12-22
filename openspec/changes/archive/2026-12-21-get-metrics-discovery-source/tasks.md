# Tasks

## 1. get_metrics source (runner + parser)

- [x] 1.1 Add `MetricType`/`MetricUnit` to `TMhDiscoveredMetric` and persist them in the discovery state JSON (load defaults for absent fields); verify old state files still load and round-trip via logic tests
- [x] 1.2 Implement `GetMetrics` runner in `mangohud_next_discovery.pas`: spawn `mangohud-next get_metrics` from the discovery thread with bounded wait, capture stdout, treat missing binary/non-zero exit/timeout/invalid or empty JSON as failure; verify with a stub executable script returning the reference JSON (success) and with exit-1/garbage (failure) in logic tests
- [x] 1.3 Implement the fpjson parser over the reference output: walk `system`/`client` section maps generically, collect leaves (`type`, optional `unit`, ignore `value`), reject documents without the expected top-level structure or with zero leaves; verify parser against the captured 64-leaf fixture (counts per section, spot-checked leaves)

## 2. Deterministic mapping + dedup

- [x] 2.1 Map sections to MetricKey/category per design table (`GPU.*`, `CPU.*`, `RAM.*`, GLOBAL bare, `CPU_CORE.*`→`CPU.CORE_*`, `client.GLOBAL` by type), humanize titles, derive stable `disc:<section>:<key>` ids (GLOBAL→BARE); verify mapping unit tests for each section incl. `CPU_CORE.LOAD/FREQ` and an unknown future section
- [x] 2.2 Dedup against the built-in catalog by normalized MetricKey (built-in wins, no discovered duplicate); verify `GPU.TEMP`/`FPS` from the fixture produce no discovered items while e.g. `CPU.UNCORE_POWER` does
- [x] 2.3 Add `CPU.CORE_FREQ` branch to `MetricKeyToYamlValue` (`[CPU,core,FREQ]`, beside existing `CORE_LOAD`); verify compile-to-YAML for a `CPU.CORE_FREQ` chip in logic/GUI tests

## 3. Catalog conversion (type/unit/graph)

- [x] 3.1 Extend `DiscoveredMetricToCatalogItem`: type→precision (`int`/`uint64`→0, `float`→1, `string`→-1), present unit→`mumCustom`+custom unit (else `mumAuto`), `float[]`→graph kind; verify catalog items from fixture leaves have expected precision/unit/kind in logic tests
- [x] 3.2 Extend mock-sample fallback to synthesize a sample from type+unit for keys the curated sample table doesn't cover; verify a discovered `float`+`W` metric renders a numeric sample with its unit in the palette (GUI test)

## 4. Source precedence + fingerprint + fallback

- [x] 4.1 Extract the reconcile block from `RunDiscoveryScan` into shared `ReconcileDiscovered(AState, Found, NewFingerprint)`; thread flow: try `get_metrics` → reconcile with `gm:`-tagged hash of canonical leaf lines, else existing binary scan with `bin:` fingerprint; verify logic tests for: gm-set seen preserved after bin-scan run and vice versa (stable ids), hash unchanged → no-op
- [x] 4.2 Preserve silent degradation: both sources failing/absent leaves state file unchanged and shows no banner/error; verify with missing-binary and garbage-output stubs (state file byte-identical, built-in catalog intact)
- [x] 4.3 Confirm popup/seen lifecycle unchanged end-to-end (new metrics via get_metrics announce once, insertion marks seen, dismissal doesn't); verify in GUI tests feeding the fixture through the thread's parser entry point

## 5. Tests, fixture, and regression sweep

- [x] 5.1 Add the captured reference `get_metrics` output as a test fixture (tests dir, provenance noted) and parser/mapping logic tests under `tests/logic`; verify `make test-logic` passes
- [x] 5.2 Repoint/extend GUI discovery tests to the get_metrics path (fixture-fed): dedup vs built-in, per-core compile, graph chip insert + YAML, fallback when runner fails; verify `make test-gui` passes (202-test baseline stays green)
- [x] 5.3 Regression proof: for a fixed server binary fixture, fallback scan results (ids/categories/refs) are identical before/after this change, and a build without `get_metrics` behaves exactly as today; verify via the existing scan tests plus a live-binary scan diff, and `openspec validate get-metrics-discovery-source` passing

## 6. Per-cell border (model, YAML, canvas, Inspector)

- [x] 6.1 Add chip border fields (`BorderEdges` set, `BorderColor`, `BorderThickness` default 1) to `TMhChip` with Clone/ToJson/FromJson round-trip (omitted when empty/default; legacy layouts load borderless); verify logic tests for JSON round-trip and legacy-layout default
- [x] 6.2 Emit border keys in `ChipToInlineYaml` beside `separator_*`: scalar for one edge, flow list for several, sanitized `border_color`, `border_thickness` omitted at 1 and scaled via composed window×section scale otherwise; verify YAML unit tests for single edge, multi-edge list, scaled thickness, and no-edge byte-identical output vs pre-change golden
- [x] 6.3 Draw selected border edges on canvas just inside the chip rect with effective thickness (distinct from selection outline), as runtime rendering (visible in editor and exported previews, unlike editor-only chip rects); verify GUI test: chip with top edge renders strokes on canvas and YAML carries the border
- [x] 6.4 Add Chip Inspector border controls (4 edge toggles, swatch-paired hex color, thickness spin) in the Appearance category, two-way synced with the document model and invalid-hex rejection consistent with existing color fields; verify GUI test: toggling edges/color/thickness updates model + canvas, and border+char-separator coexist in compiled YAML
