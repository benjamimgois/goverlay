# Proposal

## Why

The GUI regression suite (`make test-gui`) is frequently red at HEAD: about 28 tests fail even when run individually, and additional tests pass alone but fail in a full run because an earlier failing test aborts before restoring shared UI/config state. This blocks using the suite as a reliable pre-commit and pre-delivery gate.

## What Changes

- Triage and fix the failing GUI tests introduced by recent UI changes (status-card removal, master toggles, dock/pill behavior, layout and label changes).
- Distinguish stale test expectations from real product regressions; update assertions for intentional behavior changes and fix production code where behavior is genuinely broken.
- Harden test isolation: every GUI test must restore active game context, config files, toggles, theme, and widget state even when an assertion fails (e.g., `try/finally` cleanup), so one failure cannot cascade into later tests.
- Ensure the full GUI suite completes without hanging or timing out and passes consistently on repeated runs.

## Capabilities

### New Capabilities

- `gui-regression-test-suite`: Defines the expected behavior of the offscreen Qt6 GUI test suite (isolation, determinism, cleanup on failure, and green full-suite execution) and the coverage expectations for Hub, tool tabs, master toggles, and profile behavior.

### Modified Capabilities

None.

## Impact

- `tests/gui/gui_test_cases.pas`, `tests/gui/gui_tests.lpr`, `tests/common/test_isolation.pas`.
- `game_hub.pas`, `overlayunit.pas`, `optiscaler_tab.pas`, `lossless_scaling_tab.pas`, `tweaks_md3.pas`, `first_run_dialog.pas`, `home_tab.pas`, `sidebar_nav.pas`, and related UI units where real regressions are confirmed.
- `openspec/specs/gui-regression-test-suite/spec.md` after archive.
