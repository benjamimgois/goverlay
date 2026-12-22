# Tasks

## 1. Engine Detection, Constants, and Global Persistence

- [x] 1.1 Add MangoHud Next constants (`DEP_MANGOHUD_NEXT`, `DEP_MANGOHUD_NEXT_RUNTIME`, `MANGOHUD_NEXT_CONFIG_FILE = 'MangoHud.yml'`, `MANGOHUD_NEXT_STATE_FILE = 'mangohud-next.conf'`) in `constants.pas` and path helpers in `configmanager.pas` (`GetMangoHudNextYamlPath` respecting `$XDG_CONFIG_HOME/MangoHud/MangoHud.yml` fallback `~/.config/MangoHud/MangoHud.yml`, and `GetMangoHudNextStatePath` in `TConfigManager.GetGoverlayFolder`), plus unit tests in `tests/logic/logic_test_cases.pas` verifying XDG path resolution.
- [x] 1.2 Add `IsMangoHudNextAvailable` and `DEP_MANGOHUD_NEXT` / `DEP_MANGOHUD_NEXT_RUNTIME` checks in `goverlay_system.pas` (native `mangohud-next` binary or `MangoHud-next.*.json` implicit layer; Flatpak `libMangoHud-next.so` / `MangoHud-next.*.json`), and verify `make test-logic` passes.
- [x] 1.3 Add `MangoHudEngine` (`mheClassic`, `mheNext`) global persistence in `goverlay.conf` (`[General] MangoHudEngine`) with first-run auto-detection (`mheNext` if `IsMangoHudNextAvailable`, else `mheClassic`) and add logic tests covering persisted vs first-run auto-detection behavior.

## 2. Engine Selector Pill and Header Coordination

- [x] 2.1 Create `mangohud_engine_pill.pas` implementing `TMangoHudEnginePill` (`Next | Classic` segmented pill, `Tag = 9999`, Dark/Light theme support, `RefreshTheme`, `Reposition` relative to `FGameProfilePill` or top-right margin when `FGameProfilePill` is hidden) and register it in `goverlay.lpi`.
- [x] 2.2 Extend `profile_pill.pas` with a `LockedToGlobal` (or `NextOnly`) state/tooltip so `TGameProfilePill` locks `Custom` clicks and displays an explanatory tooltip when MangoHud `Next` is active, without affecting other tool tabs or `Classic` mode.
- [x] 2.3 Wire `FMangoHudEnginePill` in `overlayunit.pas` (creation, `FormResize`, `themeMenuItemClick`, visibility scoped to MangoHud nav section, switching sub-tab visibility between Classic tabs and Next tabs, and `TGameProfilePill` lock/unlock) and add GUI tests in `tests/gui/gui_test_cases.pas` verifying pill positioning, theme refresh, tab switching, and profile-pill lock.

## 3. MangoHud Next Config Model and YAML Compiler (Strategy A)

- [x] 3.1 Create `mangohud_next_config.pas` defining `TMangoHudNextConfig` (options: `font`, `font_size`, `fps_limit`, `output`, `no_display`, `cpu_sensor`, `remember_focus`, `blacklist`; table/window layout: `position`, `background`, `padding`, `col_gap`, `row_gap`, `trim_background`, `debug_cell_boxes`, group colors, icon-vs-text labels; GPU/CPU/RAM/Performance/System metric toggles; `CustomYaml` flag; `ActivePreset`) and register it in `goverlay.lpi`.
- [x] 3.2 Implement `LoadState`/`SaveState` (`mangohud-next.conf`), preset loaders (*Default*, *FPS Only*, *Minimal Horizontal*, *Detailed*, *Multi-Window*), YAML compiler (`GenerateYaml`), and `WriteYamlFile` (respecting `CustomYaml=1` and preserving pre-existing `MangoHud.yml` on first run if `mangohud-next.conf` does not exist yet).
- [x] 3.3 Add unit tests in `tests/logic/logic_test_cases.pas` verifying `mangohud-next.conf` round-trip, YAML generation for single-window (`hud_table`) and multi-window (`hud.windows`) presets, `options` (`output`, `fps_limit`, `blacklist`, `cpu_sensor`), and `CustomYaml=1` preservation; verify `env -u MANGOHUD make test-logic` passes.

## 4. MangoHud Next 6-Tab Modular UI

- [x] 4.1 Create `mangohud_next_ui.pas` (`TMangoHudNextUiHelper`) and register in `goverlay.lpi`, creating the 6 Next `TTabSheet`s inside `goverlayPageControl` (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `YAML`) styled with `themeunit` Dark/Light cards and `TToggleSwitch`.
- [x] 4.2 Implement the Next `Presets`, `Visual`, `Performance`, `Metrics`, and `Extras` tabs bound to `TMangoHudNextConfig` with autosave/Save support and a live `Toggle HUD` button invoking `mangohud-next toggle_hud` (via D-Bus `io.mangohud.socket`).
- [x] 4.3 Implement the Next `YAML` tab with live YAML preview, `Custom YAML` toggle, `Apply YAML`, `Reset to Default`, and `Open in External Editor` actions.
- [x] 4.4 Add GUI tests in `tests/gui/gui_test_cases.pas` verifying Next preset clicks, toggle updates regenerating `MangoHud.yml`, `Custom YAML` preservation, and theme switching; verify GUI tests pass under `QT_QPA_PLATFORM=offscreen`.

## 5. Preview, Dependency Banners, `bgmod`, and Global Enable

- [x] 5.1 Update `Tgoverlayform.GetMangoHudLaunchEnv` in `overlayunit.pas` to emit `MANGOHUD_NEXT=1 DISABLE_MANGOHUD=1 ` (when `Next` & enabled), `GetMangoHudConfigEnvPrefix + 'MANGOHUD=1 DISABLE_MANGOHUD_NEXT=1 '` (when `Classic` & enabled), and `'MANGOHUD=0 DISABLE_MANGOHUD=1 DISABLE_MANGOHUD_NEXT=1 '` (when disabled); restart any running preview cube on engine pill switch and skip restart on Next config save to leverage hot-reload.
- [x] 5.2 Update `UpdateToolMissingDependencyBanners` in `overlayunit.pas` to check the active MangoHud engine's dependency (`DEP_MANGOHUD` / `DEP_MANGOHUD_RUNTIME` vs `DEP_MANGOHUD_NEXT` / `DEP_MANGOHUD_NEXT_RUNTIME`) and deactivate/reactivate the active engine's controls and Save button accordingly.
- [x] 5.3 Update `overlay_config.pas`, `sidebar_nav.pas`, and `overlayunit.pas` Global Enable (`/etc/environment`) to write `GOVERLAY_MANGOHUD_BACKEND=classic|next` in `bgmod.conf` and toggle `MANGOHUD_NEXT=1` vs `MANGOHUD=1` cleanly in `/etc/environment`.
- [x] 5.4 Update `bgmod.lpr` (and rebuild `data/bgmod/bgmod` if applicable) to read `GOVERLAY_MANGOHUD_BACKEND` (defaulting to `classic`) and, for `next`, export `MANGOHUD_NEXT=1`, `DISABLE_MANGOHUD=1`, and append `libMangoHud-next.so` to `LD_PRELOAD` (skipping `DISABLE_LD_PRELOAD` exclusions) without exporting `MANGOHUD=1` or `MANGOHUD_CONFIGFILE`.

## 6. Integration Verification

- [x] 6.1 Run full build and validation suite (`make goverlay`, `make tests`, `env -u MANGOHUD make test-logic`, and `env -u MANGOHUD QT_QPA_PLATFORM=offscreen ./tests/gui/gui_tests -a --format=plain`) and confirm zero compile errors and all new/existing tests pass.
