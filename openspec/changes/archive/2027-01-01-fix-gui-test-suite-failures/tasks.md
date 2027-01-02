# Tasks

## 1. Triage and Shared Isolation

- [x] 1.1 Run each failing GUI test individually and record deterministic failures versus tests that fail only in the full suite; verify the classification against the full-run log.
- [x] 1.2 Add or reuse a shared GUI test cleanup helper for baseline state (active game/profile, `FRuntimeProfile`, theme, `FNavActive`/tab visibility, master toggles, `FLoadingConfig`, clipboard) and wrap mutating tests in `try/finally`; verify a deliberately failing test does not alter the result of the following test.

## 2. Fix Deterministic Failures

- [x] 2.1 Update stale expectations for intentional UI changes (removed Software Status cards, layout bounds, license captions, HelixSR credit, first-run card count, experimental tweak count) using current helper/layout APIs where possible; verify each affected test passes with `--test=<name>`.
- [x] 2.2 Align master-toggle tests with intended ON/OFF behavior for MangoHud, vkSumi, and Tweaks (seed config where required and assert both transitions); verify affected tests pass individually.
- [x] 2.3 Investigate and fix confirmed product/test regressions in driver/reflex enablement, tweaks copy action, dock/preview pill visibility, profile pill promotion, missing dependency banners, and uninstaller cleanup; verify each affected test passes individually.
- [x] 2.4 Re-run the complete deterministic failure set with `--test=<name>` and confirm every previously failing test passes in isolation.

## 3. Eliminate Order Dependence and Stabilize Full Suite

- [x] 3.1 Identify tests that mutate shared state without restoring it; add cleanup and fix cascading failures so tests that pass alone also pass in the full suite.
- [x] 3.2 Diagnose and fix any full-suite stall or timeout (blocking modal, timer, thread, or unbounded work) so `make test-gui` exits with zero failures and zero errors in bounded time.
- [ ] 3.3 Run `make test-gui` twice consecutively and confirm both runs pass with identical test counts; run `make test` (tzguard, logic, GUI) and confirm all layers pass.

## Workflow follow-up

- Archive the change after implementation and repeated full-suite verification succeed.
