## MODIFIED Requirements

### Requirement: Presets tab Themes strip and active theme promotion
The MangoHud Next `Presets` tab SHALL be scrollable when viewport height is constrained and SHALL display a `Themes` section below `Color Theme` with a header, an active-theme card, and a `Browse All (<count>)` action reflecting the total gallery count (including `Stock`). When no YAML theme is active (`ActiveTheme` is empty and Custom YAML mode is disabled), the active-theme card SHALL display the built-in `Stock` theme with its real preview image (`data/mangohud-next/stock-preview.png`), `Active` badge, original creator metadata (`by flightlessmango (MangoHud) · Built-in`), a concise description noting Layouts & Color Theme customization, and no `Clear` button. When a YAML theme is active, the card SHALL display that theme with its preview, metadata, `Active` badge, and a `Clear` action to return to `Stock`. When Custom YAML mode is enabled, the card SHALL display the Custom YAML override notice.

#### Scenario: Active non-featured theme is promoted to slot 0
- **WHEN** the user applies a theme that is not among the first three featured themes and views the `Presets` tab
- **THEN** GOverlay displays the active theme in the `Themes` card slot with the active selection highlight, preview, metadata, and `Clear` button

#### Scenario: Builder Mode displays built-in Stock theme card
- **WHEN** no YAML theme is active and Custom YAML mode is disabled on the MangoHud Next `Presets` tab
- **THEN** the `Themes` card displays `Stock` with its `stock-preview.png` preview, `Active` badge, `by flightlessmango (MangoHud) · Built-in` metadata, no `Clear` button, and `Browse All (<count>)` including `Stock`, while `Layouts` and `Color Theme` remain active

### Requirement: Master-Detail Theme Gallery dialog
Activating `Browse All` on the `Presets` tab SHALL open a Theme Gallery modal dialog with text search, category filter controls (`All`, `Horizontal`, `Vertical`, `Minimal`, `User`), a scrollable theme list, and a detail pane showing an aspect-fit preview, metadata, and `Apply Theme`, `Edit in YAML`, and `Open User Themes Folder` actions. The gallery SHALL include the built-in `Stock` entry pinned at the top of the list (visible under `All` and matching queries such as `stock`, `default`, `mangohud`, or `flightlessmango`), marked active and pre-selected when no YAML theme is active and Custom YAML mode is disabled. Selecting `Stock` and clicking `Apply Theme` SHALL clear the active YAML theme selection to return to Builder Mode (preserving the active Layout and Color Theme), and clicking `Edit in YAML` on `Stock` SHALL write the current Builder Mode YAML, enable Custom YAML mode, and switch to the `YAML` tab.

#### Scenario: Filtering and searching themes in the gallery
- **WHEN** the user enters a search query or selects a category filter in the Theme Gallery dialog
- **THEN** the theme list updates to show only themes matching both the search text and the selected category

#### Scenario: Converting an active or gallery theme to manual YAML editing
- **WHEN** the user clicks `Edit in YAML` for a theme in the Theme Gallery dialog
- **THEN** GOverlay writes the composed YAML (`options:` plus the theme's `hud:`, or the current Builder Mode YAML when `Stock` is selected), enables Custom YAML mode, closes the gallery, and switches to the `YAML` tab displaying that YAML

#### Scenario: Applying Stock from the gallery returns to Builder Mode
- **WHEN** a YAML theme is active, the user opens `Browse All`, selects `Stock`, and clicks `Apply Theme`
- **THEN** GOverlay clears the active YAML theme selection, returns to Builder Mode preserving the active Layout and Color Theme, hides Theme Mode banners, and updates the `Presets` card to `Stock`

#### Scenario: Opening the user themes folder
- **WHEN** the user clicks `Open User Themes Folder` in the Theme Gallery dialog
- **THEN** GOverlay ensures `<GoverlayConfigDir>/mangohud-next/themes/` exists on disk and opens it in the system file manager

## ADDED Requirements

### Requirement: Classic-aligned MangoHud Next color themes with hardware vendor detection
`ApplyColorTheme` SHALL align MangoHud Next's four `Color Theme` presets (`Next Stock`, `Goverlay`, `Simple White`, `Old Afterburner`) with Classic GOverlay's palettes, including dynamic GPU and CPU hardware vendor detection for `Goverlay`.

#### Scenario: Next Stock palette matches upstream defaults
- **WHEN** the user selects `Next Stock`
- **THEN** GOverlay sets `GpuColor = '2e9762'`, `CpuColor = '2e97cb'`, `VramColor = 'ad64c1'`, `RamColor = 'c26693'`, `EngineColor = 'eb5b5b'`, and `TextColor = 'ffffff'`

#### Scenario: Goverlay palette detects GPU and CPU vendors
- **WHEN** the user selects `Goverlay`
- **THEN** GOverlay sets `EngineColor = 'c0c0c0'` and `TextColor = 'c0c0c0'`, sets `GpuColor` and `VramColor` by GPU vendor (AMD `f1003b`, NVIDIA `75b800`, Intel `01c6fe`, unknown `30bef0`), and sets `CpuColor` and `RamColor` by `/proc/cpuinfo` `vendor_id` (`AuthenticAMD` `fa8000`, `GenuineIntel` `0055ff`, unknown `30bef0`)

#### Scenario: Simple White and Old Afterburner palettes match Classic
- **WHEN** the user selects `Simple White` or `Old Afterburner`
- **THEN** `Simple White` sets all six colors (`GpuColor`, `CpuColor`, `VramColor`, `RamColor`, `EngineColor`, `TextColor`) to `'ffffff'`, and `Old Afterburner` sets all six colors to `'ff00ff'`

### Requirement: TextColor propagation to metric value cells in compiled YAML
`GenerateYaml` SHALL emit `color: "<TextColor>"` on metric `{value: ...}`, `{format: ...}`, and `{exec: ...}` cells when `TextColor` differs from `'ffffff'`, across vertical, horizontal, and multi-window layouts, while leaving `{graph: FRAMETIMES, colspan: 3}` without a `color:` key.

#### Scenario: Non-white TextColor styles metric values in generated YAML
- **WHEN** `Old Afterburner` (`TextColor = 'ff00ff'`), `Goverlay` (`TextColor = 'c0c0c0'`), or a custom non-white `TextColor` is active and `GenerateYaml` compiles `MangoHud.yml`
- **THEN** generated `{value: ...}`, `{format: ...}`, and `{exec: ...}` cells include `color: "<TextColor>"` across vertical, horizontal, and multi-window layouts

#### Scenario: Frametime graph cell omits unsupported color key
- **WHEN** `ShowFrametimeGraph` is enabled and `TextColor` is non-white
- **THEN** `GenerateYaml` emits `{graph: FRAMETIMES, colspan: 3}` without adding a `color:` attribute
