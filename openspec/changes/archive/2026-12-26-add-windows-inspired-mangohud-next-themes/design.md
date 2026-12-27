# Design: Windows-Inspired MangoHud Next Themes

## Context

See `proposal.md` for motivation and scope. `mangohud-next` renders HUDs using flat RGBA fills, borders/accent bars, aligned nested tables, horizontal `progress` bars, and `graph: FRAMETIMES` without blur/glassmorphism or radial gauges. All four selected themes translate cleanly onto these native primitives and reuse the existing drop-in discovery (`TMangoHudNextThemeRegistry`) and `Makefile` asset copy (`data/mangohud-next/*`).

## Goals / Non-Goals

**Goals:**
- Ship four cohesive vertical themes (`vertical-afterburner`, `vertical-greenapp`, `vertical-redadrenalin`, `vertical-redmond-bar`) that feel faithful to familiar Windows monitoring layouts while using descriptive, trademark-free names.
- Provide full Designer editability (`layout.json` + compiled `theme.yml` + `theme.json` + `preview.png`) for every theme.
- Maintain clean coverage in existing logic and GUI theme tests.

**Non-Goals:**
- No real blur/glassmorphism or radial gauge emulation.
- No changes to `TMangoHudNextThemeRegistry`, the Designer model, YAML compiler, or `Makefile`.
- No trademarked product names or logos in metadata.

## Decisions

### 1. Theme Naming & Directory Mapping
| Theme ID | Display Name | Category | Author | Reference Style |
| --- | --- | --- | --- | --- |
| `vertical-afterburner` | `Afterburner` | `vertical` | `Goverlay` | Classic transparent component-colored RTSS readout |
| `vertical-greenapp` | `GreenAPP` | `vertical` | `Goverlay` | Compact matte dark card with green top accent |
| `vertical-redadrenalin` | `RedAdrenalin` | `vertical` | `Goverlay` | Dark 2-column crimson technical grid |
| `vertical-redmond-bar` | `Redmond Bar` | `vertical` | `Goverlay` | Dark graphite card with standardized green bars |

### 2. Visual & Color System + Native Layout Structure

#### `vertical-afterburner` (**Afterburner**)
- **Palette**:
  - Background: `00000000` (fully transparent)
  - `GPU` row: `FF8000`
  - `MEM` (VRAM) row: `FF4081`
  - `CPU` row: `00D4FF`
  - `RAM` row: `FFD600`
  - `ENGINE_NAME` / `FPS` / `FRAMETIME` & `FRAMETIMES` graph: `FF9800`
- **Layout**:
  - Single transparent window (`background: false`, `background_color: 00000000`) anchored top-left.
  - Aligned rows:
    1. `GPU` | `GPU.TEMP` | `GPU.LOAD` | `GPU.CLOCK` | `GPU.POWER`
    2. `MEM` | `GPU.VRAM_USED`
    3. `CPU` | `CPU.TEMP` | `CPU.LOAD` | `CPU.FREQ` | `CPU.POWER`
    4. `RAM` | `RAM.USED`
    5. `ENGINE_NAME` | `FPS` | `FRAMETIME`
    6. Slim `{graph: FRAMETIMES, color: "FF9800"}` spanning full table width.

#### `vertical-greenapp` (**GreenAPP**)
- **Palette**:
  - Card background: `111315DB` (~86% opacity matte dark)
  - Top accent strip: `76B900FF`
  - Divider: `FFFFFF1F` (`1px` horizontal rule)
  - Labels: `A0A6AD`
  - Values: `FFFFFF`
- **Layout**:
  - Top accent bar (`padding: 2`, `background_color: 76B900FF`).
  - Compact 2-column key/value table:
    1. `FPS` | `{value: FPS, precision: 0, unit: false, font_size: 18}`
    2. `FRAMETIME` | `{value: FRAMETIME, precision: 2}`
    3. `1px` horizontal divider
    4. `GPU` | `GPU.LOAD`
    5. `GPU TEMP` | `GPU.TEMP`
    6. `GPU POWER` | `GPU.POWER`
    7. `CPU` | `CPU.LOAD`

#### `vertical-redadrenalin` (**RedAdrenalin**)
- **Palette**:
  - Card background: `141416E0` (~88% opacity dark charcoal)
  - Header background: `ED1C24FF` with `FFFFFF` text
  - Grid/section dividers: `2B2B30`
  - Labels: `A1A1AA`
  - Values: `FFFFFF`
  - Frametime graph: `ED1C24`
- **Layout**:
  - Header strip: `PERFORMANCE` (left) | `ENGINE_NAME` (right).
  - Split metric row: `FPS` (left cell) | `FRAMETIME` (right cell).
  - Full-width red `{graph: FRAMETIMES, color: "ED1C24"}`.
  - 2x3 metric grid separated by `2B2B30` dividers:
    - `GPU UTIL` (`GPU.LOAD`) | `TEMP` (`GPU.TEMP`)
    - `GPU PWR` (`GPU.POWER`) | `VRAM` (`GPU.VRAM_USED`)
    - `CPU UTIL` (`CPU.LOAD`) | `RAM` (`RAM.USED`)

#### `vertical-redmond-bar` (**Redmond Bar**)
- **Palette**:
  - Card background: `1F1F1FDB` (~86% opacity graphite)
  - Dividers & bar tracks: `333333`
  - Progress bars & frametime graph: `2ECC71`
  - Labels: `D1D5DB`
  - Header & primary values: `F3F3F3`
- **Layout**:
  - Header row: `PERFORMANCE`.
  - `1px` `#333333` divider.
  - Four standardized bar rows (`label` | `value` | `progress` bar in `2ECC71` over `333333`):
    1. `CPU` (`CPU.LOAD`)
    2. `GPU` (`GPU.LOAD`)
    3. `VRAM` (`GPU.VRAM_USED` / `GPU.VRAM_TOTAL`)
    4. `RAM` (`RAM.USED` / `RAM.TOTAL`)
  - `1px` `#333333` divider.
  - Hero footer: `FPS` label + large `FPS` value (`20pt`) and `{graph: FRAMETIMES, color: "2ECC71"}`.

### 3. Designer & Preview Integration
- Each folder includes `theme.json`, `layout.json`, `theme.yml`, and `preview.png`.
- `preview.png` files are rendered against dark neutral backgrounds so they fit cleanly in the Themes mural's Vertical section without cropping or distortion.
- `layout.json` is the editable source of truth for Designer, kept in sync with `theme.yml`.

### 4. Test Coverage Plan
- Update bundled theme assertions in `tests/logic/logic_test_cases.pas` and `tests/gui/gui_test_cases.pas` to verify discovery, `Category = 'vertical'`, `IsEditable = True`, valid `PreviewPath`, and YAML compilation for all four IDs.

## Risks / Trade-offs

- **Transparent theme readability on bright scenes** → `vertical-afterburner` intentionally uses `00000000` to stay faithful to the classic style; bright-scene legibility depends on `mangohud-next` font rendering and user choice of theme.
- **No GPU/CPU drop-shadow primitive** → Kept simple and flat; contrast is maintained through saturated component colors (Afterburner) and dark translucent panels (GreenAPP, RedAdrenalin, Redmond Bar).
- **Metric availability across vendors/drivers** → Standard `mangohud-next` metric keys (`GPU.LOAD`, `GPU.TEMP`, `GPU.POWER`, `GPU.CLOCK`, `GPU.VRAM_USED`, `CPU.LOAD`, `CPU.TEMP`, `CPU.FREQ`, `CPU.POWER`, `RAM.USED`, `FPS`, `FRAMETIME`, `FRAMETIMES`, `ENGINE_NAME`) are used consistently with existing bundled themes.
