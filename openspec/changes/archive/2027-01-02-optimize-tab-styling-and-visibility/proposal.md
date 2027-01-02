# Proposal

## Why

Phase 1 removed full-application reflows and duplicate tab setup in Steam Game Mode, but tab switches still reapply Qt stylesheets and card theme colors on every visit and update tab visibility one page at a time. On raster-rendered Game Mode these repeated style repolishes and intermediate page-control layouts remain visible as navigation latency.

## What Changes

- Add a theme revision counter and cache per-tab theme application so repeated tab shows with an unchanged theme skip QSS/theme repolish work.
- Reapply cached tab theming immediately when the application theme changes.
- Batch sidebar tab visibility/page selection changes inside a single update-disabled/alignment-disabled region so intermediate page-control layouts/repaints are coalesced.
- Add GUI regression tests proving cached theme application skips repeated work, invalidates on theme change, and preserves final tab visibility sets across sidebar sections.

## Capabilities

### New Capabilities
- None.

### Modified Capabilities
- `ui-interaction-performance`: Adds requirements for cached per-tab theme styling and batched sidebar visibility updates.

## Impact

Affected code: `themeunit.pas`, `mangohud_ui.pas`, `vkbasalt_tab.pas`, `reshade_tab.pas`, `overlayunit.pas`, and `tests/gui/gui_test_cases.pas`. No config format, gamepad mapping, or tool behavior changes.
