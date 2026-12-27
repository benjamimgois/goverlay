# Delta Spec: mangohud-next-config-and-ui

## ADDED Requirements

### Requirement: Bundled Afterburner vertical theme
GOverlay SHALL bundle a vertical MangoHud Next theme at `data/mangohud-next/themes/vertical-afterburner/` named `Afterburner` with `category: "vertical"`, `author: "Goverlay"`, `theme.json`, `layout.json`, `theme.yml`, and `preview.png`. It SHALL use a fully transparent background (`00000000`), component-colored rows (`GPU` `#FF8000`, `MEM` `#FF4081`, `CPU` `#00D4FF`, `RAM` `#FFD600`, `ENGINE_NAME` + `FPS` + `FRAMETIME` `#FF9800`), and a slim orange `FRAMETIMES` graph below.

#### Scenario: Theme discovery in Vertical section
- **WHEN** `TMangoHudNextThemeRegistry` scans `data/mangohud-next/themes/`
- **THEN** it loads `vertical-afterburner` with `Name = 'Afterburner'`, `Category = 'vertical'`, `IsEditable = True`, and a valid `PreviewPath` pointing to `preview.png`, appearing in the Vertical section of the Themes mural.

#### Scenario: Designer loading and YAML compilation
- **WHEN** the user selects `vertical-afterburner`
- **THEN** the Designer loads its `layout.json` and compiles a valid `MangoHud.yml` with top-level `windows:` containing transparent background (`00000000`), aligned `GPU`/`MEM`/`CPU`/`RAM`/`ENGINE_NAME`+`FPS`+`FRAMETIME` rows, and a `FRAMETIMES` graph.

### Requirement: Bundled GreenAPP vertical theme
GOverlay SHALL bundle a vertical MangoHud Next theme at `data/mangohud-next/themes/vertical-greenapp/` named `GreenAPP` with `category: "vertical"`, `author: "Goverlay"`, `theme.json`, `layout.json`, `theme.yml`, and `preview.png`. It SHALL use a compact matte dark card (`111315DB`), a `#76B900` top accent strip, and a 2-column key/value stack (`FPS`, `FRAMETIME`, divider, `GPU` load, `GPU TEMP`, `GPU POWER`, `CPU` load) with muted `#A0A6AD` labels and `#FFFFFF` values.

#### Scenario: Theme discovery in Vertical section
- **WHEN** `TMangoHudNextThemeRegistry` scans `data/mangohud-next/themes/`
- **THEN** it loads `vertical-greenapp` with `Name = 'GreenAPP'`, `Category = 'vertical'`, `IsEditable = True`, and a valid `PreviewPath` pointing to `preview.png`, appearing in the Vertical section of the Themes mural.

#### Scenario: Designer loading and YAML compilation
- **WHEN** the user selects `vertical-greenapp`
- **THEN** the Designer loads its `layout.json` and compiles a valid `MangoHud.yml` with top-level `windows:` containing the `#76B900` top accent strip and the compact 2-column `FPS`, `FRAMETIME`, `GPU`, and `CPU` readout stack.

### Requirement: Bundled RedAdrenalin vertical theme
GOverlay SHALL bundle a vertical MangoHud Next theme at `data/mangohud-next/themes/vertical-redadrenalin/` named `RedAdrenalin` with `category: "vertical"`, `author: "Goverlay"`, `theme.json`, `layout.json`, `theme.yml`, and `preview.png`. It SHALL use a dark technical 2-column grid (`141416E0`), a bold `#ED1C24` top header (`PERFORMANCE` + `ENGINE_NAME`), an `FPS` / `FRAMETIME` split row, a red `FRAMETIMES` graph, and a 2x3 metric grid (`GPU UTIL`, `TEMP`, `GPU PWR`, `VRAM`, `CPU UTIL`, `RAM`) separated by `#2B2B30` dividers.

#### Scenario: Theme discovery in Vertical section
- **WHEN** `TMangoHudNextThemeRegistry` scans `data/mangohud-next/themes/`
- **THEN** it loads `vertical-redadrenalin` with `Name = 'RedAdrenalin'`, `Category = 'vertical'`, `IsEditable = True`, and a valid `PreviewPath` pointing to `preview.png`, appearing in the Vertical section of the Themes mural.

#### Scenario: Designer loading and YAML compilation
- **WHEN** the user selects `vertical-redadrenalin`
- **THEN** the Designer loads its `layout.json` and compiles a valid `MangoHud.yml` with top-level `windows:` containing the `#ED1C24` header strip, `FPS`/`FRAMETIME` split row, red `FRAMETIMES` graph, and the 2x3 metric grid with `#2B2B30` dividers.

### Requirement: Bundled Redmond Bar vertical theme
GOverlay SHALL bundle a vertical MangoHud Next theme at `data/mangohud-next/themes/vertical-redmond-bar/` named `Redmond Bar` with `category: "vertical"`, `author: "Goverlay"`, `theme.json`, `layout.json`, `theme.yml`, and `preview.png`. It SHALL use a dark graphite vertical card (`1F1F1FDB`) with a `PERFORMANCE` header, `#333333` dividers, four standardized `#2ECC71` progress-bar rows (`CPU`, `GPU`, `VRAM`, `RAM`), a bottom `FPS` hero readout, and a green `FRAMETIMES` graph.

#### Scenario: Theme discovery in Vertical section
- **WHEN** `TMangoHudNextThemeRegistry` scans `data/mangohud-next/themes/`
- **THEN** it loads `vertical-redmond-bar` with `Name = 'Redmond Bar'`, `Category = 'vertical'`, `IsEditable = True`, and a valid `PreviewPath` pointing to `preview.png`, appearing in the Vertical section of the Themes mural.

#### Scenario: Designer loading and YAML compilation
- **WHEN** the user selects `vertical-redmond-bar`
- **THEN** the Designer loads its `layout.json` and compiles a valid `MangoHud.yml` with top-level `windows:` containing the `PERFORMANCE` header, `#2ECC71` progress bars for `CPU`, `GPU`, `VRAM`, and `RAM`, bottom `FPS` hero readout, and green `FRAMETIMES` graph.
