## MODIFIED Requirements

### Requirement: Sub-tab switching between Classic and Next
Selecting `Classic` or `Next` on the engine pill SHALL switch the MangoHud sub-tab bar between the Classic 6-tab set (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `PasPlot`) and the Next 2-tab set (`Designer`, `Settings`) without modifying `MangoHud.conf` when entering or editing `Next`.

#### Scenario: Switching from Classic to Next
- **WHEN** the user clicks `Next` on the engine pill while viewing MangoHud Classic tabs
- **THEN** Classic sub-tabs are hidden, Next's `Designer` and `Settings` sub-tabs are shown with `Designer` active, and `MangoHud.conf` is left untouched

#### Scenario: Switching from Next to Classic
- **WHEN** the user clicks `Classic` on the engine pill while viewing MangoHud Next tabs
- **THEN** Next sub-tabs are hidden, Classic sub-tabs are shown with `Presets` active, and `MangoHud.conf` is reloaded
