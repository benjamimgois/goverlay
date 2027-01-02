# Design

## Context

See `proposal.md` — Why. Per-widget Qt styling in the Profile Hub is applied by `TGameHubHelper.ApplyTheme` through `SetQtStyle`, which calls `QWidget_setStyleSheet` directly on the native widget (`game_hub.pas:331-340`, `game_hub.pas:1900-1986`). `InitHub` calls `ApplyTheme` exactly once (`game_hub.pas:1872-1898`).

When the user leaves the Library for any sidebar tool tab, the form sets `gamesTabSheet.TabVisible := False` and later `True` (`overlayunit.pas:6673-6714`, `6835-6867`, etc.). LCL's `TCustomTabControl.AddRemovePageHandle` calls `APage.DestroyHandle` when a page is removed (LCL `customnotebook.inc:715-742`). Re-adding the page recreates native Qt widgets from LCL properties only; styles set directly via `QWidget_setStyleSheet` are not preserved and the widgets fall back to the form-wide `QPushButton` stylesheet (`overlayunit.pas:5873-5898`).

## Goals / Non-Goals

**Goals:**
- Restore the Profile Hub's full custom Qt styling on every Hub display, including the cyan **Apply** accent, after any tab hide/show cycle.
- Keep the fix centralized in the Hub helper so future Hub widgets inherit the same behavior.
- Cover the regression with an automated test that exercises hide/return navigation.

**Non-Goals:**
- Changing the form-wide input stylesheet architecture or migrating other tabs' custom Qt styles.
- Redesigning the Apply button visuals or color palette.
- Changing Hub layout, data loading, or navigation behavior.

## Decisions

### Decision: Reapply `ApplyTheme` on every Hub show

Call `TGameHubHelper.ApplyTheme` whenever the Hub transitions to visible — from both `ShowGameHub` and `ShowGlobalHub` (after `InitHub`, or a single call at the start of `RefreshHub`, which both paths invoke).

Rationale:
- `ApplyTheme` already computes and applies all Hub-specific Qt styles (`HUB_PRIMARY_APPLY_QSS`, row cards, badges, sidebar buttons, colors).
- LCL recreates the native handles on re-entry, so `SetQtStyle` must run after handles exist. `SetQtStyle` calls `HandleNeeded`, so running it in the show path is sufficient.
- No duplicated style lists or per-button special cases.

Alternatives considered:
- Reapply only `HUB_PRIMARY_APPLY_QSS` to the Apply button on show. Rejected: row-card/badge/sidebar Qt styles are lost by the same handle-recreation mechanism; fixing only Apply leaves latent visual regressions.
- Store QSS in LCL properties or hook `CM_SHOWINGCHANGED` / handle re-creation events. Rejected: more invasive, touches LCL lifecycle, and duplicates existing `ApplyTheme` logic.
- Switch Hub widgets to LCL-only properties for colors. Rejected: cannot express rounded cards, hover states, and custom borders currently used.

Preference between `ShowGameHub`/`ShowGlobalHub` and `RefreshHub`: put the `ApplyTheme` call in `RefreshHub` or call it from both show methods. Calling from `RefreshHub` is the smallest surface and also restores styles after the Hub is already visible; note `RefreshHub` runs on toggle changes too, so `ApplyTheme` must remain idempotent and low-cost.

### Decision: Regression test at the GUI layer

Add a GUI test that opens the Game or Global Hub, navigates away to a sidebar tool tab (triggering the tab visibility toggle and handle destruction), returns to the Hub, and asserts that the Apply button's native Qt stylesheet still contains the accent rules (or that the style matches the initial entry). This exercises the actual LCL/Qt failure mode rather than only checking that `ApplyTheme` was called.

## Risks / Trade-offs

- [Calling `ApplyTheme` from `RefreshHub` runs on every tool toggle, not just entry] → `ApplyTheme` only sets colors/styles and invalidates cached hero composition; keep the call lightweight and avoid redundant heavy image work in `RefreshHub`. If profiling shows `InvalidateHeroComposite` is costly on toggles, place `ApplyTheme` in `ShowGameHub`/`ShowGlobalHub` instead so it runs once per entry.
- [Qt styling depends on handles existing at call time] → `SetQtStyle` invokes `HandleNeeded`; ensure the tab is visible (or handles are created) before applying, and verify with the GUI test on re-entry.
- [Future Hub widgets styled outside `ApplyTheme`] → route all new dynamic `SetQtStyle` calls through `ApplyTheme` (or a helper it invokes) so re-entry restores them consistently.
- [Test environment without display] → GUI test suite runs under the existing CI/display setup; document verification steps for local runs.
