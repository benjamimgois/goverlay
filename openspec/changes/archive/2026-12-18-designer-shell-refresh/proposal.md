# Proposal

## Why

The beginner-first Designer redesign fixed structure and ordering, but its visual layer still mixes three disconnected palettes (theme tokens, Designer-hardcoded slate, canvas-hardcoded colors), native-looking buttons next to styled inputs, bold-only segmented states, line grid instead of dot grid, and a yellow-dashed window selection outline inconsistent with the cyan used everywhere else. The user approved a visual simulation ("Figma-like shell, Goverlay identity kept"): same layout and vocabulary, cleaner rendering.

Approved simulation: HTML mockup reviewed by the user (toolbar pill segment, dot-grid canvas with dimension label, swatch+hex color fields, collapsible Advanced sections, zoom % pill), produced during exploration and discarded after approval.

## What Changes

- **Unified visual tokens**: one source of truth for Designer colors (dark/light) consumed by theme application, Designer panels/controls, and canvas painting — replacing the current three-way divergence, including the canvas grid pen that is invisible-ish on the light theme.
- **Consistent control styling**: apply the existing Qt stylesheet helpers (`StyleInputControl`, `StyleBitBtnTheme`, focus/hover states) to Designer toolbar, palette, quick-action, segment, and inspector controls in both themes; visible focus ring on buttons.
- **Segmented pills**: inspector level segment (Window/Section/Row/Chip) and zoom Fit/100% become real filled-pill segmented controls (active segment filled accent) instead of bold-only text.
- **Canvas paint refresh**: dot grid replacing the line grid; single accent selection color at every level (window outline changes from yellow dashed to the common accent); selection dimension label (`W × H`) painted for window/section selections; zoom percentage indicator synced with Fit/percent mode and mouse wheel (fixing wheel/button-state desync).
- **Color fields with swatches**: Section background, Section accent color, and Chip background gain a `TColorButton` swatch beside the hex edit (pattern already used for Chip color), two-way synced.
- **Advanced as collapsible sections**: per-level "Advanced" checkbox becomes a section header row (chevron + divider) toggling the same advanced panels and the same persisted setting.

Non-goals: no layout/structure changes (Layers tree, multi-selection, resize handles, floating toolbar, Figma literal palette/theme), no new interactions (duplicate/copy-paste stays a future candidate), no vocabulary changes.

## Capabilities

### New Capabilities
<!-- none -->

### Modified Capabilities
- `mangohud-next-config-and-ui`: Designer gains a unified visual shell — token-driven styling in both themes, segmented pill controls, dot-grid canvas with single-accent selection and dimension label, synced zoom percentage, swatch+hex color fields, and collapsible Advanced sections. Interaction model, document model, and persistence are unchanged.

## Impact

- Code: `themeunit.pas` (token/style helpers), `mangohud_next_ui.pas` (Designer control styling, segmented containers, swatch wiring, Advanced headers, zoom label), `mangohud_next_designer_canvas.pas` (dot grid, selection paint + dimension label, zoom scale exposure/change event), `mangohud_next_config.pas` (no new persisted fields expected; Advanced visibility already persisted).
- Compatibility: both existing themes (dark/light) must render correctly — the canvas grid/selection colors become theme-aware instead of hardcoded. Public canvas/UI APIs used by GUI tests (`ZoomFit`, `HandleKeyDown`, tab-sheet properties) must keep working; a zoom-change notification is additive.
- Tests: GUI-test asserts on moved/renamed controls (Advanced toggles) updated if control types change; visual verification in both themes required.
