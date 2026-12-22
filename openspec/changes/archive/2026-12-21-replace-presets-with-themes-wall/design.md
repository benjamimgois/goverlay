# Design

## Context

See `proposal.md` for motivation. Current state, from
`mangohud_next_ui.pas` and the gallery dialog unit:

- `BuildPresetsTab` (line 720) builds layout cards (100+i), color cards
  (200+i) and the active-theme strip card (300) whose click opens the
  modal via `BrowseThemesBtnClick` (line 6179) →
  `TMangoHudNextThemesDialog.CreateWithRegistry(...)`; the dialog returns
  `tdaApply`/`tdaEditYaml`, applied through `SelectTheme` (line 3921) /
  `EditThemeInYaml` (line 3958).
- Neither card row modifies the selected theme: `SelectPreset` (line 3883)
  sets `ActiveTheme := ''` and loads a preset document; `SelectColorTheme`
  (line 3900) only repaints the Designer document, which a YAML-only
  theme's compiled `hud:` ignores.
- Theme discovery (`FThemeRegistry`, `ReloadThemes`), category metadata,
  search/filter logic and `preview.png` loading already live in the dialog
  + registry — the mural reuses them in page form instead of inventing new
  ones.
- Activation already lives in the side panel (global enable in
  `overlay_utils.pas`, driven from `overlayunit.pas`); Designer/Settings
  are top subtabs. Both earlier drafts added duplicate/tour-guide controls
  for things already one glance away — rejected in review.

Constraints: no persisted-format changes; Theme Mode composition,
discovery precedence, autosave and Designer editing are spec-locked and
unchanged; `SelectTheme`/`EditThemeInYaml` remain the only write paths.

## Goals / Non-Goals

**Goals:**

- First subtab = one job: browse themes as a categorized preview wall and
  pick one. Everything on it either shows a theme or chooses it.
- Promote the gallery from modal to page, deleting the strip card and the
  `Browse All` round-trip.
- Keep every existing mechanism (registry, previews, search/filter
  semantics, apply/YAML/folder actions) — new work is presentation and
  relocation, not new behavior.

**Non-Goals:**

- No quick-parameter mirrors, no activation toggle, no in-page shortcuts
  to Designer/Settings (subtabs are already at the top).
- No new theme metadata: categories come from the existing
  gallery/registry classification (`Horizontal`, `Vertical`, `Minimal`,
  `User`).
- No changes to theme file formats, discovery, or compilation.

## Decisions

### 1. The tab is the gallery: mural replaces Presets tab + strip + modal

`CreateTab('Presets', 0)` becomes `CreateTab('Themes', 0)`;
`BuildPresetsTab` is replaced by a mural builder inside the same scroll
box: toolbar row (search field, category chips, `Open User Themes
Folder` button), then category sections, each a responsive card grid.
`BrowseThemesBtnClick` and `TMangoHudNextThemesDialog` are retired once
their logic (search matching incl. `Stock` aliases, category assignment,
preview loading, `tdaApply`/`tdaEditYaml` dispatch) is absorbed.

Alternatives considered:

- *Quick Setup screen (theme card + quick params + Designer link)*
  (previous draft) — rejected in review: tour-guide buttons duplicate the
  top subtabs, and quick params duplicate Settings; the tab still carried
  controls unrelated to its one job.
- *Keep Presets tab, improve the strip* — rejected: the strip+modal is two
  surfaces for one job; with only 8 bundled themes the mural fits on one
  screen and the modal's raison d'être (space) disappears.
- *Fourth tab, keep Presets* — rejected: two theme-selection surfaces.

### 2. Grouped sections when unfiltered; flat narrowing when searching/filtering

With `All` + empty search, cards render grouped under category headers in
canonical order (Horizontal, Vertical, Minimal, User; `Stock` pinned as
the first card before the sections, as today in the gallery). Selecting a
category chip or typing a query hides non-matching sections/cards (AND
semantics, as the dialog does today) and shows a no-results state when
nothing matches. The pinned `Stock` card obeys the existing alias rules
(`stock`, `default`, `mangohud`, `flightlessmango`) under search.

Alternative rejected: filter-chips-only flat grid — grouping is what makes
a growing user-theme library scannable, and the category data already
exists.

### 3. Click applies immediately; secondary actions stay secondary

Card click = `SelectTheme(id)` (or Builder reset for `Stock`), relying on
the existing debounced autosave and Undo stack push — the same path the
dialog's Apply used, minus the modal's confirm step. This matches the
Designer autosave model ("no separate Apply step", existing spec) and the
layout/color cards' old click-to-apply feel.

Alternatives considered:

- *Select-then-Apply button per detail pane* (dialog model) — rejected:
  that ceremony existed because a modal must return a result; a tab has
  no modal boundary.
- *Double-click to apply, single to select* — rejected: undiscoverable.

Per-card `Edit in YAML` (small text/icon button on the card footer,
tooltip-labelled) preserves `EditThemeInYaml` semantics; the toolbar
`Open User Themes Folder` preserves the dialog's folder action. Neither
competes with click-to-apply.

### 4. Layouts/Colors rows are deleted here; actions relocate to Designer

Starter layout (was `SelectPreset` via layout cards) and apply-palette
(was `SelectColorTheme` via color cards) move into Designer's palette
header area as document operations with honest verbs. In Designer the
starter layout replacing the document (and clearing the theme) is the
expected reading, and the palette repaint is immediately visible on canvas
— the two traps that made the rows harmful on a selection screen.
The preset templates themselves (`mnp*`) are untouched code.

### 5. Responsive grid from the existing resize reflow

Cards lay out in columns computed from the scroll-box width in the same
resize handler style as the current preset wrapper (`PresetCardPaint`
family), minimum card width keeping previews legible at minimum window
size; sections stack vertically and the page scrolls. Preview bitmaps load
from the registry's existing preview paths (placeholder when absent).

## Risks / Trade-offs

- [Loss of the modal's detail pane (big preview + description)] →
  Mitigate: mural cards are larger than the dialog list rows (real
  previews full-bleed on the card); description/metadata live on the card
  footer. If a detail view proves missed, a card click already shows the
  theme live in Designer.
- [Accidental theme switch by misclick] → Mitigate: `SelectTheme` pushes
  an Undo step and autosave is debounced/reversible in Designer; the
  active card highlight updates instantly, making the change obvious.
- [Many user themes degrade unfiltered scan] → Mitigate: search + chips
  are always visible at the top; grouped sections hide when filtered.
- [Retiring `TMangoHudNextThemesDialog` breaks external references] →
  Mitigate: grep shows the dialog is only constructed in
  `BrowseThemesBtnClick`; GUI tests referencing the modal are repointed
  to the mural in the same change.
- [Caption-only breaking change (`Presets` → `Themes`)] → Mitigate:
  internal tab index/tag (900+0) unchanged; translations regenerated.

## Migration Plan

1. Land mural + relocation + dialog retirement; no config migration, no
   feature flag (revert = revert the commit; saved state valid either way).
2. Regenerate `.po`/`.pot` for renamed/new strings.
3. Repoint GUI tests from the modal to the mural; run full GUI suite.
4. Rollback: revert the change — persisted state and user themes are
   untouched by design.

## Open Questions

- Card footer density (author/source line vs. category tag vs. both) —
  presentation detail for apply; previews must stay the dominant element.
- Whether the `User` section shows an inline "open folder" affordance in
  addition to the toolbar button — deferrable; toolbar action is the spec'd
  path.
