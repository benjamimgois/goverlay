# Tasks: Add Windows-Inspired MangoHud Next Themes

## 1. Afterburner (`vertical-afterburner`)

- [x] 1.1 Create `data/mangohud-next/themes/vertical-afterburner/theme.json` with `name: "Afterburner"`, `author: "Goverlay"`, `category: "vertical"`, `layout: "layout.json"`, `yaml: "theme.yml"`, and `preview: "preview.png"`; verify valid JSON.
- [x] 1.2 Create `data/mangohud-next/themes/vertical-afterburner/layout.json` and `theme.yml` with fully transparent background (`00000000`), component-colored rows (`GPU` `#FF8000`, `MEM` `#FF4081`, `CPU` `#00D4FF`, `RAM` `#FFD600`, `ENGINE_NAME` + `FPS` + `FRAMETIME` `#FF9800`), and slim orange `FRAMETIMES` graph; verify valid JSON/YAML syntax.
- [x] 1.3 Generate `data/mangohud-next/themes/vertical-afterburner/preview.png` matching the transparent classic layout; verify image file exists and is non-empty.

## 2. GreenAPP (`vertical-greenapp`)

- [x] 2.1 Create `data/mangohud-next/themes/vertical-greenapp/theme.json` with `name: "GreenAPP"`, `author: "Goverlay"`, `category: "vertical"`, `layout: "layout.json"`, `yaml: "theme.yml"`, and `preview: "preview.png"`; verify valid JSON.
- [x] 2.2 Create `data/mangohud-next/themes/vertical-greenapp/layout.json` and `theme.yml` with matte dark card (`111315DB`), `#76B900` top accent strip, divider, and compact 2-column key/value stack (`FPS`, `FRAMETIME`, `GPU` load, `GPU TEMP`, `GPU POWER`, `CPU` load); verify valid JSON/YAML syntax.
- [x] 2.3 Generate `data/mangohud-next/themes/vertical-greenapp/preview.png` matching the compact green-accented layout; verify image file exists and is non-empty.

## 3. RedAdrenalin (`vertical-redadrenalin`)

- [x] 3.1 Create `data/mangohud-next/themes/vertical-redadrenalin/theme.json` with `name: "RedAdrenalin"`, `author: "Goverlay"`, `category: "vertical"`, `layout: "layout.json"`, `yaml: "theme.yml"`, and `preview: "preview.png"`; verify valid JSON.
- [x] 3.2 Create `data/mangohud-next/themes/vertical-redadrenalin/layout.json` and `theme.yml` with dark charcoal card (`141416E0`), `#ED1C24` top header (`PERFORMANCE` + `ENGINE_NAME`), `FPS`/`FRAMETIME` split row, red `FRAMETIMES` graph, and 2x3 metric grid (`GPU UTIL`, `TEMP`, `GPU PWR`, `VRAM`, `CPU UTIL`, `RAM`) with `#2B2B30` dividers; verify valid JSON/YAML syntax.
- [x] 3.3 Generate `data/mangohud-next/themes/vertical-redadrenalin/preview.png` matching the crimson 2-column grid layout; verify image file exists and is non-empty.

## 4. Redmond Bar (`vertical-redmond-bar`)

- [x] 4.1 Create `data/mangohud-next/themes/vertical-redmond-bar/theme.json` with `name: "Redmond Bar"`, `author: "Goverlay"`, `category: "vertical"`, `layout: "layout.json"`, `yaml: "theme.yml"`, and `preview: "preview.png"`; verify valid JSON.
- [x] 4.2 Create `data/mangohud-next/themes/vertical-redmond-bar/layout.json` and `theme.yml` with dark graphite card (`1F1F1FDB`), `PERFORMANCE` header, `#333333` dividers, four `#2ECC71` progress-bar rows (`CPU`, `GPU`, `VRAM`, `RAM`), bottom `FPS` hero readout, and green `FRAMETIMES` graph; verify valid JSON/YAML syntax.
- [x] 4.3 Generate `data/mangohud-next/themes/vertical-redmond-bar/preview.png` matching the graphite progress-bar layout; verify image file exists and is non-empty.

## 5. Tests & Verification

- [x] 5.1 Update bundled theme discovery and YAML compilation tests in `tests/logic/logic_test_cases.pas` and `tests/gui/gui_test_cases.pas` to include `vertical-afterburner`, `vertical-greenapp`, `vertical-redadrenalin`, and `vertical-redmond-bar`, and verify all four appear in the Vertical section with `IsEditable = True`.
- [x] 5.2 Validate all new `theme.json`, `layout.json`, and `theme.yml` files, build `goverlay`, and run the relevant logic and GUI test suites to verify all assertions pass.
