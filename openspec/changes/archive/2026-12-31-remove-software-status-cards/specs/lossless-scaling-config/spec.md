# Spec Delta

## MODIFIED Requirements

### Requirement: Unified Software Status Card
The system SHALL hide the bottom `Software Status` card (`FLsStatusCard`, `Visible := False`) on the Frame Interpolation tab (leaving passive version/status reporting for `MAKO`, `lsfg-vk`, and `AFMF` centralized on the **Home** tab), and SHALL present library path/helper controls contextually inside each active method's card: `Lossless.dll` path, Browse button, and `lsfg-vk Assistant` for `lsfg-vk`; `Lossless.dll` path, Browse button, and Wayland note for `MAKO` (preserving optional-DLL semantics when using `mako-fg` without `ls1` scaling); and no DLL/Assistant controls for `AFMF`. All runtime update indicators on Home SHALL enforce `CompareVersions > 0`.

#### Scenario: Viewing software status
- **WHEN** user views the Frame Interpolation tab
- **THEN** `FLsStatusCard` is hidden, reclaiming its vertical height for the active method's configuration cards, while passive component versions and update checks remain accessible on the **Home** tab.

#### Scenario: Viewing software status with lsfg-vk selected
- **WHEN** user views the Frame Interpolation tab with interpolation method set to `lsfg-vk`
- **THEN** the `Frame Generation` card displays the `Lossless.dll`/`lsfg-vk.dll` path edit, Browse button, and `lsfg-vk Assistant` button inline.

#### Scenario: Viewing software status with MAKO selected
- **WHEN** user views the Frame Interpolation tab with interpolation method set to `MAKO`
- **THEN** the `Frame Generation` card displays the `Lossless.dll` path edit, Browse button, and the inline Wayland note (`Wayland envvar is disabled with MAKO`), without the `lsfg-vk Assistant` button.

#### Scenario: Viewing software status with MAKO FG selected and no Lossless.dll
- **WHEN** user views the Frame Interpolation tab with MAKO selected, `frame_generation_model = "mako-fg"`, and `scaling_method` not requiring `ls1`
- **THEN** the inline DLL row indicates `Lossless.dll` is optional (needed only for LSFG models or LS1 scaling) rather than blocking frame generation.

#### Scenario: Viewing software status with LSFG model or LS1 scaling selected
- **WHEN** user selects `LSFG Quality`, `LSFG Performance`, or `ls1`/`ls1-performance` scaling under MAKO without a valid `Lossless.dll`
- **THEN** the inline DLL row highlights `Lossless.dll` as required/missing with the Browse button.

#### Scenario: Update check evaluates remote version older or equal to local
- **WHEN** an update check completes for any runtime component (`MAKO`, `lsfg-vk`, or `AFMF`) and remote version is less than or equal to local
- **THEN** system SHALL NOT display an update arrow (`→`) in the Home status row, SHALL NOT show "Install update", and SHALL keep the status label clean.
