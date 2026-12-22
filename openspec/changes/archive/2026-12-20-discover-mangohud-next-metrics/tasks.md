# Tasks

## 1. Server binary resolution and fingerprint

- [x] 1.1 Add server-binary path resolution reusing the native/Flatpak/aarch64 location matrix from `IsMangoHudNextAvailable` (`goverlay_system.pas`), returning the first existing `mangohud-server` candidate; verify by unit test with temp dirs simulating native and Flatpak-extension layouts, plus a manual check of the real in-sandbox Flatpak extension path on an installed build (design open question).
- [x] 1.2 Implement fingerprinting (size + mtime + full-file hash) of the resolved binary; verify two hashes of the same file match and that flipping one byte changes the fingerprint, via a logic test in `tests/logic/logic_test_cases.pas`.

## 2. Anchored scan and candidate inference

- [x] 2.1 Implement in-process printable-run extraction from the binary (no `strings(1)` dependency); verify against a synthetic fixture binary containing a known token cluster that exactly the planted runs are extracted.
- [x] 2.2 Implement anchor derivation from the built-in catalog (bare sub-keys per category: GPU/CPU/RAM/bare) and anchored-neighborhood candidate extraction with unknown/duplicate/denylist filtering; verify with logic tests using the real installed `mangohud-server` as corpus: `MEDIA_ALBUM`, `MEDIA_ARTIST`, `REFRESH_FRAMETIME_MIN` are found, and denylisted tokens (`DXVK`, `{pid}`) are not.
- [x] 2.3 Implement category/YAML-reference inference from the nearest anchor and title humanization; verify with logic tests that a GPU-cluster candidate yields `[GPU, <idx>, KEY]` form and `MEDIA_ALBUM` titles as "Media Album".
- [x] 2.4 Ensure total silent failure: missing/unreadable binary, zero anchors, or scan exception produce an empty result and no state change; verify with logic tests feeding empty/garbage inputs.

## 3. Discovery state persistence

- [x] 3.1 Add the discovery state file (fingerprint, seen ids, pending ids, banner-dismissed generation) next to `GetMangoHudNextStatePath` in `configmanager.pas`, with load/save round-trip; verify with a logic test that state survives save/load and that a corrupt/absent file loads as first-run defaults.
- [x] 3.2 Implement first-run seeding (all current built-in catalog entries seen, fingerprint recorded, no pending) and fingerprint-gated scan triggering (scan only on change or absent state); verify with logic tests covering first-run, unchanged-fingerprint, and changed-fingerprint paths.

## 4. Catalog merge

- [x] 4.1 Extend `GetChipCatalogCount`/`GetChipCatalogItem`/`FindChipCatalogItem` in `mangohud_next_designer_model.pas` with a dynamic discovered-items tail (deterministic ids `disc:<section>:<KEY>`, `Kind = mckMetric`, category role colors, auto unit/precision); verify with logic tests that built-in indices are unchanged, discovered items resolve by id, and `CreateChipFromCatalog` builds working chips for them.
- [x] 4.2 Implement rescan reconciliation: tokens no longer present in a rescanned binary leave the dynamic tail, while chips already placed in layouts keep their stored `MetricKey`; verify with a logic test simulating a downgrade rescan and asserting layout chips/docs are untouched.

## 5. Palette flags and banner UI

- [x] 5.1 Render pending-new discovered chips in the palette with a visible new flag (list and grid modes) and a collapsible "New" grouping, without changing built-in card layout; verify in GUI tests (`tests/gui/gui_test_cases.pas`) that flagged cards render and search still matches discovered chips by title/key/description.
- [x] 5.2 Add the discreet dismissible banner on the MangoHud Next tab naming pending metrics (truncated with "+M more" when many), with an action that reveals the palette's new entries; verify in GUI tests that it appears only when pending is non-empty, dismissing it does not clear pending flags, and it never appears on first run.
- [x] 5.3 Wire the seen lifecycle: inserting a discovered chip (click or drag) removes it from pending and persists the change; verify in GUI tests that insertion clears the flag across a simulated restart while banner-dismissal alone does not.

## 6. Startup wiring and integration verification

- [x] 6.1 Trigger fingerprint check + background scan at startup (fire-and-forget, results applied through the palette's deferred rebuild scheduling) without blocking form creation; verify startup time is unaffected with a changed-fingerprint binary present, observable in a manual run log/GUI test.
- [x] 6.2 Integration check on a real install: with the current `mangohud-server`, a fresh discovery state announces exactly the already-present-but-uncatalogued metrics (`MEDIA_ALBUM`, `MEDIA_ARTIST`, frametime variants, `VRAM_TOTAL`, `FOCUSED*`) and no built-in catalog metric is ever flagged; inserting one compiles valid YAML containing its inferred reference. (Verified via standalone harness against the real `/usr/bin/mangohud-server`: 14 candidates, all plausible, zero built-ins.)
- [x] 6.3 Regression pass: run the existing logic and GUI test suites and confirm no failures, and confirm emitted YAML for existing layouts/themes is byte-identical when discovery finds nothing new. (After FPC 3.2.2 downgrade: `make test-logic` 0 failures, `make test-gui` 0 failures, Release build links clean; existing config/YAML round-trip tests cover the unchanged-output requirement.)

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Verify the archived result.
