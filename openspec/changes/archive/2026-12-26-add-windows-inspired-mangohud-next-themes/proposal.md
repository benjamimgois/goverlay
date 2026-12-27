# Proposal: Add Windows-Inspired MangoHud Next Themes

## Why

MangoHud Next currently ships four vertical themes (*Next Telemetry*, *Neon Rail*, *Minimal Stack*, and *PASrace*) compared to six horizontal themes. Users migrating from Windows monitoring tools look for familiar, high-readability vertical overlay aesthetics (transparent component-colored text, compact green-accented card, crimson 2-column grid, and graphite progress-bar card) built with native `mangohud-next` primitives and trademark-free names.

## What Changes

- Bundle four new vertical themes under `data/mangohud-next/themes/`, each with `theme.json`, `layout.json` (Designer-editable), `theme.yml` (native MangoHud Next YAML), and `preview.png`:
  - `vertical-afterburner/` — **Afterburner** (transparent classic component-colored telemetry with slim orange frametime graph)
  - `vertical-greenapp/` — **GreenAPP** (compact matte dark card with `#76B900` top accent strip and 2-column key/value stack)
  - `vertical-redadrenalin/` — **RedAdrenalin** (dark technical 2-column grid with `#ED1C24` header strip, frametime graph, and 2x3 metric grid)
  - `vertical-redmond-bar/` — **Redmond Bar** (dark graphite vertical card with `#2ECC71` progress bars, FPS hero readout, and frametime graph)
- Update bundled theme tests in `tests/logic/logic_test_cases.pas` and `tests/gui/gui_test_cases.pas` to cover all four new vertical theme IDs.

## Capabilities

### Modified Capabilities
- `mangohud-next-config-and-ui`: Add four bundled vertical themes (`vertical-afterburner`, `vertical-greenapp`, `vertical-redadrenalin`, `vertical-redmond-bar`) to the built-in MangoHud Next theme set.

## Impact

- New bundled asset directories:
  - `data/mangohud-next/themes/vertical-afterburner/`
  - `data/mangohud-next/themes/vertical-greenapp/`
  - `data/mangohud-next/themes/vertical-redadrenalin/`
  - `data/mangohud-next/themes/vertical-redmond-bar/`
- Test coverage updates: `tests/logic/logic_test_cases.pas`, `tests/gui/gui_test_cases.pas`
- Existing `Makefile` packaging (`cp -r data/mangohud-next/*`) and `TMangoHudNextThemeRegistry` discovery pick up the new folders automatically with no Pascal UI/config logic changes or breaking changes.
