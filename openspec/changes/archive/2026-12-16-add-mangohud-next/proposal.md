# Proposal

## Why

Goverlay 2.2 introduces support for `mangohud-next`, the next-generation client/server rewrite of MangoHud that replaces flat `MangoHud.conf` key-value files with a YAML configuration (`$XDG_CONFIG_HOME/MangoHud/MangoHud.yml`), a persistent D-Bus server (`io.mangohud.socket`) with live file-watch hot-reload, and a `MANGOHUD_NEXT=1` runtime layer. Because `MangoHud.conf` (Classic) and `MangoHud.yml` (Next) have incompatible formats, options, and launch mechanisms—and Classic will remain in maintenance mode—Goverlay needs a clean global engine switch and a dedicated first-step ("Degrau 1") Next configuration experience without disrupting existing Classic setups.

## What Changes

- **Global MangoHud Engine Selector Pill (`Next | Classic`)**:
  - Add a compact custom-drawn segmented pill (`TMangoHudEnginePill`) positioned immediately to the left of `TGameProfilePill` (`Global | Custom`) in `goverlayPanel`'s top-right header whenever the MangoHud section is active, adapting to Dark and Light themes.
  - Auto-detect the initial engine on first run (`next` if `mangohud-next` / `libMangoHud-next.so` is installed, otherwise `classic`) and persist the global choice in `goverlay.conf` (`[General] MangoHudEngine`).
  - Switch the MangoHud sub-tab bar cleanly between the existing 6 Classic tabs (unchanged, maintenance mode) and the new 6 Next tabs, without mutating `MangoHud.conf`.
  - Lock `TGameProfilePill` to Global mode (with explanatory tooltip) on MangoHud tabs while `Next` is active, because upstream `mangohud-next` currently reads a single global `MangoHud.yml` without `MANGOHUD_CONFIGFILE` per-game override support.
- **MangoHud Next Step-1 ("Degrau 1") Configuration & UI**:
  - Adopt **Strategy A** persistence: store structured Next UI state in Goverlay's config folder (`mangohud-next.conf`) and compile it into `$XDG_CONFIG_HOME/MangoHud/MangoHud.yml` (fallback `~/.config/MangoHud/MangoHud.yml`), plus an opt-in **Custom YAML** manual mode on the `YAML` tab that preserves hand-edited `MangoHud.yml` files across saves.
  - Provide a 6-tab Next UI mirroring Classic's structure (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `YAML`) covering curated presets (*Default*, *FPS Only*, *Minimal Horizontal*, *Detailed*, *Multi-Window*), `options:` (`font`, `font_size`, `fps_limit`, `output`, `no_display`, `cpu_sensor`, `remember_focus`, `blacklist`), `hud.windows` / `hud_table` styling, metric toggles (`GPU`, `CPU`, `RAM`, `FPS`/frametimes/graphs, system & shell-backed metrics), and live D-Bus `toggle_hud` control.
- **Engine-Aware Runtime, Preview, Dependencies & Launchers**:
  - Update dependency detection (`goverlay_system.pas`, `constants.pas`) and `UpdateToolMissingDependencyBanners` to check Classic (`mangohud` / Classic Flatpak runtime) or Next (`mangohud-next` / `libMangoHud-next.so` / `MangoHud-next.<arch>.json`) according to the active engine.
  - Update PasCube/vkcube preview launching (`GetMangoHudLaunchEnv`) with mutual layer suppression (`MANGOHUD_NEXT=1 DISABLE_MANGOHUD=1` vs `MANGOHUD=1 DISABLE_MANGOHUD_NEXT=1`), restarting any running preview cube on engine switch and leveraging Next's automatic `MangoHud.yml` hot-reload on save.
  - Update `bgmod.lpr`, `bgmod.conf` generation (`GOVERLAY_MANGOHUD_BACKEND=classic|next`), and Global Enable (`/etc/environment`) to honor the active MangoHud engine (including `LD_PRELOAD` for OpenGL clients under Next).

### Non-Goals (Deferred Beyond v2.2)

- Free-form visual drag-and-drop table/row/cell/multi-window builder ("Degrau 2").
- Per-game `MangoHud.yml` profiles (deferred until upstream `mangohud-next` supports `MANGOHUD_CONFIGFILE` or equivalent).
- Merging Classic-only PR #505 hardware sensor additions into MangoHud Next.

## Capabilities

### New Capabilities
- `mangohud-engine-selector`: Global `Next | Classic` segmented pill selector, first-run auto-detection, persistence in `goverlay.conf`, tab-set switching, Global-only `TGameProfilePill` lock in Next mode, and engine-aware preview/Global-Enable/mutual-suppression behavior.
- `mangohud-next-config-and-ui`: Strategy A structured `mangohud-next.conf` state and YAML compiler to `MangoHud.yml`, opt-in Custom YAML manual mode, Classic-aligned 6-tab Next UI (`Presets`, `Visual`, `Performance`, `Metrics`, `Extras`, `YAML`), live D-Bus `toggle_hud`, and hot-reload preview.

### Modified Capabilities
- `missing-dependency-warning-banners`: Engine-aware MangoHud missing dependency detection and warning banner guidance for `mangohud-next` vs Classic `mangohud`.
- `unified-bgmod-launcher`: `bgmod.conf` `GOVERLAY_MANGOHUD_BACKEND=classic|next` propagation with mutual `DISABLE_MANGOHUD` / `DISABLE_MANGOHUD_NEXT` suppression, OpenGL `LD_PRELOAD` support for Next, and Global-only `TGameProfilePill` behavior on MangoHud tabs when Next is active.

## Impact

- **New units**: `mangohud_engine_pill.pas`, `mangohud_next_config.pas`, `mangohud_next_ui.pas`
- **Modified units**: `constants.pas`, `configmanager.pas`, `goverlay_system.pas`, `profile_pill.pas`, `overlayunit.pas`, `overlay_config.pas`, `sidebar_nav.pas`, `bgmod.lpr`, `goverlay.lpi`
- **Tests**: `tests/logic/logic_test_cases.pas`, `tests/gui/gui_test_cases.pas`
- **Upstream reference**: `flightlessmango/MangoHud` (`mangohud-next/README.md`, `mangohud-next/server/README.md`, `mangohud-next/server/config.h`, `bin/mangohud.in`)
