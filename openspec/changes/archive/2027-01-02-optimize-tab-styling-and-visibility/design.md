# Design

## Context

See `proposal.md`. Phase 1 centralized tab preparation and removed global reflow per switch. Remaining per-switch work includes show handlers calling `UpdateVisualCardTheme`, `UpdatePerfCardTheme`, `UpdateMetricsCardTheme`, `UpdateExtrasCardTheme`, `UpdateVkBasaltTheme`, and `UpdateReShadeTheme`, each of which recursively restyles cards/controls and calls Qt `QWidget_setStyleSheet`; sidebar click handlers also toggle tab visibility flags individually.

## Goals / Non-Goals

**Goals:**
- Skip repeated per-tab theme/QSS application while theme is unchanged.
- Guarantee immediate reapplication when the app theme changes.
- Coalesce tab visibility updates during sidebar section switches.
- Keep existing visual output and tab visibility semantics unchanged.

**Non-Goals:**
- Lazy widget creation or restructuring tab ownership.
- Changing configuration reload policies or gamepad navigation behavior.
- Replacing Qt Widgets styling.

## Decisions

1. **Global theme revision**: Add `GetThemeRevision`/increment in `themeunit.ApplyTheme`. Each theme cache stores `(applied flag, mode, revision)`. If all three match the current theme, skip; `ApplyTheme` increments revision, and direct `CurrentTheme` changes still invalidate via mode mismatch. Cache only complete per-tab theme apply methods; preserve non-theme sync calls in show handlers.
2. **Per-tab cache fields**: Store cache fields separately for Visual, Performance, Metrics, Extras, vkBasalt, and ReShade so applying one tab's theme does not claim another tab is themed.
3. **Batched visibility updates**: Add form helpers that disable alignment and Qt updates on `goverlayPageControl` while sidebar handlers toggle page visibility and select ActivePage, then re-enable in `finally`. Tab-specific preparation still runs once after the batch.
4. **Testing**: Use sentinel control colors/QSS to prove a second unchanged-theme update is skipped and a theme/mode change reapplies; iterate sidebar sections and assert exact visible tab sets and active page.

## Risks / Trade-offs

- **Stale styling after external style changes** → Theme revision increments on `ApplyTheme`, and direct `CurrentTheme` assignments also invalidate by mode mismatch. Dynamic non-theme updates (e.g. format pills) remain outside theme cache where needed.
- **Batched page-control updates hiding required visibility events** → Active page preparation is already centralized by phase 1 and runs after the batch; existing GUI visibility tests plus new section matrix test guard behavior.
