# gui-regression-test-suite Specification

## Purpose

Defines the reliability contract of Goverlay's offscreen GUI regression test suite so it can serve as a trustworthy pre-commit and pre-delivery gate.

## Requirements

### Requirement: GUI Tests Restore Shared State After Completion
Every GUI test SHALL restore the shared application state it mutates (active game context, profile paths, config files, tool toggles, theme, dock/pill visibility, and pending timers) before it finishes, including when an assertion fails, so that no test leaves state that changes the outcome of later tests.

#### Scenario: Earlier test fails before cleanup
- **WHEN** a GUI test fails an assertion after changing active game context, config files, or UI toggles
- **THEN** its cleanup restores the pre-test state so subsequent tests in the same process are not affected by the failure.

#### Scenario: Full suite order independence
- **WHEN** any GUI test that passes when run alone is executed as part of the full suite
- **THEN** it produces the same pass result as when run alone.

### Requirement: GUI Suite Passes Completely and Deterministically
The full GUI suite (`make test-gui`) SHALL complete without timing out or hanging and SHALL report zero failures and zero errors on a clean repository checkout, repeatably across consecutive runs.

#### Scenario: Full GUI suite run
- **WHEN** a developer runs `make test-gui` on a clean checkout
- **THEN** the suite builds, runs every registered GUI test in bounded time, and exits successfully with zero failures and zero errors.

#### Scenario: Repeated suite run stability
- **WHEN** the full GUI suite is run twice consecutively
- **THEN** both runs exit successfully with the same passing test count.

### Requirement: GUI Tests Assert Current Intended UI Behavior
GUI tests SHALL reflect the intended behavior of the current UI, including master-toggle defaults and disabled-state rules, removal of legacy status cards, dock and preview-pill visibility, layout dimension constraints, and user-facing labels and counts. When a test fails because behavior intentionally changed, the test SHALL be updated to assert the new behavior; when the product behavior is wrong, the production code SHALL be fixed instead.

#### Scenario: Intentional UI change updates test
- **WHEN** a recent UI change intentionally alters a label, count, layout dimension, or control enabled state
- **THEN** the corresponding GUI assertion is updated to verify the new intended behavior rather than the obsolete expectation.

#### Scenario: Real regression is fixed in product code
- **WHEN** a failing GUI test exposes behavior that violates the intended user-facing requirement
- **THEN** the production code is corrected and the existing assertion passes unchanged where it still describes the requirement.
