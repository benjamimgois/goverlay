# Design

## Context

See `proposal.md` — Why. The GUI suite creates a single `Tgoverlayform` in `tests/gui/gui_tests.lpr` and runs all registered tests against it in one process with an offscreen Qt6 platform and an isolated temporary `$HOME` (tests/common/test_isolation.pas).

Initial triage at HEAD (2027-01-01) found:

- ~28 tests fail even when run individually via `./tests/gui/gui_tests --test=<name>`:
  - Stale expectations after removal of legacy Software Status cards and UI polish (e.g., `LsfgAssistantBtn` visibility, `StatusCard` widths, `FOsOptionsCard` height bounds, license button caption, first-run card count, experimental tweak count, HelixSR credit labels).
  - Defaults/disabled-state mismatches after master-toggle work (`SyncMangoHudMasterToggle`, `SyncVkSumiMasterToggle`, `SyncTweaksMasterToggle`), e.g., vkSumi enabled flag defaults, `IsVkSumiActive`, `FVsEnabledCB` when config is missing.
  - Interaction/state assumptions in driver switching, dock/preview pill visibility, profile pill promotion, and tweaks copy action.
- Additional tests pass individually but fail in a full run because a preceding failing test aborts before restoring shared state (active game, config files, tab visibility, modals, toggles).
- The full run with a 150s timeout had not completed, and one earlier full run appeared to stall after several minutes.

## Goals / Non-Goals

**Goals:**
- Make every GUI test pass both alone and in any full-suite order.
- Eliminate cross-test state leakage, including on assertion failure.
- Ensure the full suite completes in bounded time with zero failures/errors.
- Keep test intent: update expectations only when behavior change was intentional; fix production code for genuine regressions.

**Non-Goals:**
- Redesigning UI features beyond fixing confirmed regressions.
- Replacing the fpcunit/Qt6 offscreen test architecture.
- Changing Hub Apply styling behavior (handled by `fix-hub-apply-accent-after-nav`).

## Decisions

### Decision: Triage each failure standalone before editing
Run each failing test individually (`--test=<name>`) to separate deterministic failures from order-dependent contamination. Fix deterministic failures first; then rerun the full suite to expose remaining leakage. Rationale: a single failing test aborts before its cleanup and creates many false secondary failures, so fixing it first reduces noise.

### Decision: Update stale expectations vs. fix product code based on intent
For each deterministic failure, inspect the relevant production change and scenario:
- Update test expectation when the UI change is deliberate and covered by user-facing behavior (e.g., removed status cards, new labels/counts, new master-toggle disabled states).
- Fix production code when the behavior violates the intended requirement (e.g., driver/reflex enablement, copy action, uninstaller cleanup, dock visibility if required).
- Prefer querying layout/state from the form or helper APIs over hard-coded pixel coordinates/top offsets where layout changes are expected, to reduce future breakage.

### Decision: Make cleanup unconditional with `try/finally`
Audit tests that mutate global/shared state (`FActiveGameName`, `FActiveGamePath`, `FRuntimeProfile`, `CurrentTheme`, config files, tool master toggles, `FNavActive`/tab visibility, clipboard, Inline edit grid, `FLoadingConfig`) and ensure restoration happens in `finally`, not after assertions. Add a shared helper where repeated cleanup is needed.

### Decision: Bound full-suite runtime and uncover stalls
Run the full suite with deterministic per-test progress output captured to a log file and a timeout wrapper; identify any test that stalls (e.g., waiting on a modal, timer, background thread, or disabled cleanup). Fix blocking waits in tests (pump messages explicitly, close dialogs, terminate/wait threads) so the suite completes reliably.

### Decision: Keep regression coverage for Hub Apply accent
The new `TestHubApplyAccentPersistsAcrossNavigation` from `fix-hub-apply-accent-after-nav` stays part of the GUI suite and must pass in both isolated and full runs.

## Risks / Trade-offs

- [Updating many tests to new master-toggle semantics could hide a genuine default-state regression] → Verify intended defaults from product requirements and test both ON and OFF transitions; do not simply invert assertions.
- [Shared cleanup helper could mask accidental state mutations] → Keep per-test restoration where the test owns the state; use the shared helper only for common baseline invariants.
- [Removing hard-coded layout coordinates could reduce assertion specificity] → Assert relative layout/visibility and control bounds via helper APIs, keeping pixel-bound checks only where the visual contract requires them.
- [Full suite remains slow] → Keep per-test work scoped; avoid real sleeps/network; run headless in bounded time.
