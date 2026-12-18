# Design

## Context

See proposal.md (approved HTML simulation reviewed by the user; mockup discarded). Current state:

- Three color sources diverge: theme tokens (`themeunit.pas:17-21` navy), Designer ApplyTheme slate (`mangohud_next_ui.pas`, `RGBToColor(15,23,42)`/`(24,34,56)`), and canvas-hardcoded colors (`mangohud_next_designer_canvas.pas` outer bg/viewport/grid pen — the grid pen is a fixed dark color, wrong on the light theme).
- Qt stylesheet infrastructure exists and is proven: `StyleInputControl` (radius 4, custom chevrons, cyan focus — `themeunit.pas:866`), `StyleBitBtnTheme` (radius 6, hover/pressed, palette sync — `:957`), modern scrollbars (`:397`). The Designer never calls the input/button stylers today and relies on the main form's global dark QSS (`overlayunit.pas:5224-5249`), which is why light theme is only partially honored.
- Segmented precedent: `StyleSegmentedFormatBtn` + `SetSegmentedPillGlyph` render a two-option pill on a *single* button (`themeunit.pas:1032-1187`) — not directly reusable for 4-option groups; zoom/segment active state is bold-only today.
- Canvas paint already measures everything the dimension label needs (`MeasureDesignerWindow/Section` results in render loop) and draws overlays in one place (`RenderDocToCanvas`); grid is lines in a nested loop easily swapped to dots. `FZoomScale` is private with only `ZoomFit` exposed; wheel zoom (`canvas` PaintBoxMouseWheel) does not notify the UI, causing Fit/100% bold desync.
- Swatch pattern exists: Chip color pairs `TColorButton` + hex edit two-way (`ChipColorBtnChanged` writes hex; sync sets `ButtonColor` from parsed hex). Section BG/accent and Chip BG have hex only.
- Advanced disclosure: per-level `TCheckBox` + panel, visibility applied in `ApplyAdvancedVisibility`, persisted as `DesignerAdvancedVisible`.

Constraints: public APIs asserted by GUI tests (`CanvasCtrl.ZoomFit`, `SetPercentZoom`, `HandleKeyDown`, tab-sheet properties, `PresetBrowseThemesBtn.Visible`) must keep working; both themes tested by existing theme asserts; no model/persistence changes.

## Goals / Non-Goals

**Goals:**
- One token source for Designer surfaces/controls/canvas in dark+light; Designer controls adopt the existing stylers (radius, hover, focus) instead of native defaults.
- Canvas: dot grid, single accent selection at all levels, `W × H` label on window/section selection, zoom % indicator always in sync (including wheel).
- Inspector: filled-pill segments, swatch+hex on every color field, Advanced as collapsible section headers with identical persistence semantics.

**Non-Goals:**
- No structural/interaction changes: no Layers tree, multi-select, resize handles, floating toolbar, copy/duplicate shortcuts (future change candidates).
- No Figma literal palette (`#1E1E1E`/`#0D99FF`): Goverlay navy/cyan identity stays; only finish quality (radius, spacing, states) moves.
- No panel shadows/blur (no infrastructure; repaint cost in scrollboxes), no control-class replacements.

## Decisions

**D1 — Token unification at the theme layer, consumed everywhere.**
Introduce/extend a single Designer token set in `themeunit` (background, panel, border, text, muted text, accent, grid-dot, selection) parameterized by dark/light, replacing the three hardcoded sites (Designer ApplyTheme slate constants, canvas literals, ad-hoc label colors). Canvas receives tokens via existing `SetTheme` (extend it to push a token record or per-color setters). Alternative considered: per-file constants copied — rejected, that is today's bug.

**D2 — Apply existing stylers to Designer controls at build + `ApplyTheme`.**
Call `StyleInputControl` on Designer edits/spins/combos and `StyleBitBtnTheme` on toolbar/palette/quick-action/segment buttons when built and on every theme switch, adding `:focus` to the button QSS so keyboard focus is visible. Scope is Designer controls only; the global form QSS stays for other tabs. Risk: double-styling conflicts with the global QSS — per-widget stylesheet wins in Qt, which is the intent; verify no control becomes illegible in light theme.

**D3 — Segmented pills via painted container + flat buttons.**
Segment container panels (level selector, Fit/100%) get owner-paint rounded background (existing `RoundRect` pattern from `SubCardPaint`, `overlayunit.pas:9694-9708`); buttons inside render flat (QSS radius 0/transparent) and the active one gets the accent fill. The 2-option single-button glyph helper is not reusable for 4 options — noted as alternative rejected. Active-state sync moves to one `UpdateSegmentStates` called from selection sync and zoom changes.

**D4 — Canvas paint: dots, one accent, dimension label.**
Replace line-grid loop with dots at the same step (theme-aware dot color from D1 tokens). Window outline becomes solid accent like chip/section (removing the yellow dashed special case). Dimension label: small filled accent rect + dark text above the selected window/section rect, using measured `WinW/WinH`/`SecW/SecH` already computed in the render loop; skip when it would overflow the viewport top (place inside/below instead).

**D5 — Zoom state exposed + change event.**
Canvas exposes `ZoomScale` read access and fires `OnZoomChanged` from wheel, `SetFitZoom`, and `SetPercentZoom`. UI subscribes to update Fit/100% pills and the zoom % label (footer or canvas-corner pill from the approved simulation). Purely additive API; GUI-test-used members unchanged.

**D6 — Swatches by replicating the Chip color pattern.**
Add `TColorButton` beside Section BG, Section accent color (inside Advanced), and Chip BG edits; reuse the existing two-way sync shape (color-changed → write hex through the normal inspector change path incl. undo coalescing; inspector sync → set `ButtonColor` from parsed hex, invalid hex leaves swatch unchanged).

**D7 — Advanced headers replace checkboxes, same state.**
Swap each per-level `TCheckBox` for a header row (chevron label button + divider) toggling the same advanced panel visibility and the same `DesignerAdvancedVisible` persistence; `ApplyAdvancedVisibility` contract unchanged. Group heights already keyed off panel visibility.

## Risks / Trade-offs

- [QSS double-application with global form stylesheet] → Style per-widget at build/theme-switch only for Designer controls; visually verify both themes before/after.
- [Owner-paint containers repaint cost] → Containers are small/static (segment bars); canvas already repaints fully per invalidation, dots are cheaper than lines.
- [Dimension label overlaps HUD content at top edge] → Clamp label inside selection bounds when near viewport top.
- [Styler calls before widget handles exist / headless tests] → Apply after parenting (handles created lazily in Qt — existing styler call sites already guard this pattern in Presets tab; mirror them).
- [Light theme regressions from previously-dark-hardcoded spots] → Token pass audits every literal found in the three files; light-theme screenshot check is a task, not an assumption.
