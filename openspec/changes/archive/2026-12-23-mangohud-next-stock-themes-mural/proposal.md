# Proposal

## Why

The pinned full-width `Stock` hero card (`FMuralStockPanel`) at the top of the MangoHud Next `Themes` mural wastes vertical space with a mostly empty row, carries an outdated description referencing removed `Layouts & Color Theme above` controls, and keeps the classic MangoHud layouts (`Basic`, `Full`, `Basic Horizontal`, `FPS Only`) hidden behind legacy `TMangoHudNextPreset` code rather than accessible, editable mural themes. Additionally, switching mural category filters currently destroys and recreates cards instantaneously without visual continuity.

## What Changes

- Remove the pinned `Stock` hero banner (`FMuralStockPanel`) and synthetic `__stock__` special-case card from the `Themes` mural.
- Ship 4 real bundled Stock themes under `data/mangohud-next/themes/` (each with `theme.json`, `layout.json`, `theme.yml`, `preview.png`, category `"stock"`, editable in Designer):
  - `stock-basic` (**Basic** — default HUD, serving as migration alias for empty `ActiveTheme` or legacy `'__stock__'`).
  - `stock-full` (**Full** — detailed GPU/VRAM/CPU/RAM/frametime telemetry matching legacy `mnpDetailed`).
  - `stock-horizontal` (**Basic Horizontal** — compact horizontal bar matching legacy `mnpMinimalHorizontal`, also tagged `"horizontal"` and `"minimal"`).
  - `stock-fps-only` (**FPS Only** — minimal FPS + frametime counter matching legacy `mnpFpsOnly`, also tagged `"minimal"`).
- Reorder mural sections to: **Stock** → **User** (shown only when user themes exist) → **Vertical** → **Horizontal**.
- Update toolbar filter chips to `All | Stock | Vertical | Horizontal | Minimal | User` (where `Minimal` filters by tag across themes such as `FPS Only`, `Minimal Stack`, `Compact Ribbon`).
- Keep mural card widgets alive across filter/search changes (rebuilding only on registry reload) and animate filter transitions smoothly at 60fps (`TTimer` 16ms + `GetTickCount64` easing): outgoing cards shrink/hide cleanly (~90ms ease-in), staying cards slide smoothly (`Left`, `Top`) to their new grid positions, and entering cards slide up (`+16px -> 0`) with a subtle stagger (~15ms/card, ~180ms ease-out cubic). Under `GOVERLAY_TEST=1`, snap immediately to final positions for deterministic tests.

## Capabilities

### New Capabilities
<!-- None; all changes extend/modify the existing mangohud-next-config-and-ui capability -->

### Modified Capabilities
- `mangohud-next-config-and-ui`: Replace the pinned `Stock` hero card with 4 bundled editable Stock layout themes in a `Stock` section, reorder mural sections (`Stock` → `User` → `Vertical` → `Horizontal`), add `Stock` filter chip, and animate mural filter/search transitions at 60fps.

## Impact

- Bundled themes: `data/mangohud-next/themes/stock-basic/`, `stock-full/`, `stock-horizontal/`, `stock-fps-only/` (and removal/deprecation of standalone `stock-preview.png` if no longer referenced).
- Pascal units: `mangohud_next_themes.pas`, `mangohud_next_config.pas`, `mangohud_next_ui.pas`.
- Localization: `languages/*.po` (new/updated strings such as the `Stock` filter/section label if needed).
- Tests: `tests/logic/logic_test_cases.pas`, `tests/gui/gui_test_cases.pas`.
