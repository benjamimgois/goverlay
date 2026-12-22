# Design

## Context

See [proposal.md](proposal.md) for motivation and scope, and the capability specs under `specs/` for behavioral contracts.

In Goverlay's current codebase:
- `goverlayPanel` hosts `goverlayPageControl` with 6 Classic MangoHud `TTabSheet`s (`presetTabSheet`, `visualTabSheet`, `performanceTabSheet`, `metricsTabSheet`, `extrasTabSheet`, `benchmarksTabSheet`) managed by `TMangoHudUiHelper` (`mangohud_ui.pas`) and `Tgoverlayform` (`overlayunit.pas`).
- `TGameProfilePill` (`profile_pill.pas`, `168x28px`, `Tag = 9999`) floats in the top-right header of `goverlayPanel` (`Top = 2`, `Right = 10`).
- `bgmod.lpr` reads `bgmod.conf` (`[Config]` and `[Env]`), exporting `MANGOHUD=1` and `MANGOHUD_CONFIGFILE` when `GOVERLAY_MANGOHUD=1`.
- Upstream `mangohud-next` (`flightlessmango/MangoHud/mangohud-next`) is a client/server rewrite: a D-Bus-activated server (`io.mangohud.socket`) watches `$XDG_CONFIG_HOME/MangoHud/MangoHud.yml` (fallback `~/.config/MangoHud/MangoHud.yml`) for hot-reload, while clients activate via `MANGOHUD_NEXT=1` (Vulkan implicit layer `MangoHud-next.<arch>.json`, plus `LD_PRELOAD=libMangoHud-next.so` for OpenGL/mixed apps) and can suppress Classic via `DISABLE_MANGOHUD=1`.

## Goals / Non-Goals

**Goals:**
- Provide a clean global `Next | Classic` engine switch (`TMangoHudEnginePill`) without breaking or altering existing `MangoHud.conf` Classic workflows.
- Deliver a complete Step-1 ("Degrau 1") Next configuration experience using Strategy A (`mangohud-next.conf` -> compiled `MangoHud.yml`) plus opt-in Custom YAML editing.
- Ensure mutual layer suppression (`DISABLE_MANGOHUD=1` / `DISABLE_MANGOHUD_NEXT=1`) across PasCube/vkcube previews, `bgmod.lpr`, and `/etc/environment` Global Enable so Classic and Next never render a double HUD.

**Non-Goals:**
- Free-form visual drag-and-drop table/row/cell editor ("Degrau 2") — planned for a later milestone.
- Per-game `MangoHud.yml` overrides — deferred until upstream `mangohud-next` supports `MANGOHUD_CONFIGFILE` or per-client configs.

## Decisions

### 1. Segmented Engine Pill Placement & Component (`mangohud_engine_pill.pas`)
- **Decision**: Implement `TMangoHudEnginePill` in a dedicated unit `mangohud_engine_pill.pas` (mirroring `TGameProfilePill` in `profile_pill.pas`: `Tag = 9999`, `28px` height, `6px` corner radius, custom `TPaintBox` rendering, Dark/Light palette via `themeunit`). Anchor it in `goverlayPanel`'s top-right header immediately to the left of `FGameProfilePill` with an `8px` gap (`~136px` wide), or at `Right = 10` when `FGameProfilePill` is hidden.
- **Alternatives considered**:
  - *Dedicated module header bar above `goverlayPageControl`*: Cleaner at narrow widths, but requires re-anchoring `goverlayPageControl` and adjusting all tab reflows. Deferred for a future UI pass per user decision.
  - *Sidebar sub-control*: Breaks when the sidebar collapses to `60px` (`NAV_W_COLLAPSED` in `sidebar_nav.pas`).

### 2. First-Run Auto-Detection & Global Persistence (`configmanager.pas`, `goverlay_system.pas`)
- **Decision**: Persist `MangoHudEngine=classic|next` under `[General]` in `goverlay.conf` (`TConfigManager.GetGoverlayConfigFile`). On startup, if `MangoHudEngine` is absent from `goverlay.conf`, run `TSystemDetector` / `IsMangoHudNextInstalled`: select `mheNext` if `mangohud-next` is in `$PATH` (native) or `libMangoHud-next.so` / `MangoHud-next.*.json` is found in Flatpak/system layer paths; otherwise select `mheClassic`. Persist the resolved default immediately.
- **Alternatives considered**: Always defaulting to `Next` or always to `Classic` — auto-detection avoids broken out-of-the-box previews on distros that have not yet packaged `mangohud-next`, while automatically adopting `Next` where installed.

### 3. Strategy A Persistence & YAML Compiler (`mangohud_next_config.pas`)
- **Decision**: Store structured Next settings in `~/.config/goverlay/mangohud-next.conf` (via `TIniFile` / key-value sections `[Options]`, `[Layout]`, `[Metrics]`, `[Extras]`, `[Meta]`) and compile them deterministically into `$XDG_CONFIG_HOME/MangoHud/MangoHud.yml` (fallback `~/.config/MangoHud/MangoHud.yml`). Include a `[Meta] CustomYaml=0|1` flag: when `1`, `WriteYamlFile` is bypassed on UI saves/tab switches so hand-edited YAML on the `YAML` tab is never clobbered.
- **Why Strategy A over full YAML parsing**: Free Pascal lacks a built-in YAML parser, and `mangohud-next` allows arbitrary nested tables, `format` strings, `exec` cells, and `hud.windows` arrays. Compiling from structured state guarantees valid YAML output, clean round-tripping for Step-1 controls, and zero data loss for power users via `CustomYaml=1`.

### 4. Classic-Aligned 6-Tab Next UI (`mangohud_next_ui.pas`)
- **Decision**: Create `TMangoHudNextUiHelper` owning 6 `TTabSheet`s in `goverlayPageControl` (`nextPresetTabSheet`, `nextVisualTabSheet`, `nextPerformanceTabSheet`, `nextMetricsTabSheet`, `nextExtrasTabSheet`, `nextYamlTabSheet`) toggled cleanly against the 6 Classic tabs in `mangohudLabelClick` and engine-pill switches.
  - **Presets**: Card grid (*Default* matching `server/config.h` `HudYaml`, *FPS Only*, *Minimal Horizontal*, *Detailed*, *Multi-Window*).
  - **Visual**: `output` (`app` / `layer` / `inject`), `font` (`default` or path), `font_size`, `position` `[X, Y]`, `background`, `trim_background`, `padding`, `col_gap`, `row_gap`, `debug_cell_boxes`, group hex colors (`RRGGBB`/`RRGGBBAA`), icon-vs-text labels (`ICONS.md` names), and live `Toggle HUD` button (`mangohud-next toggle_hud` / `busctl`).
  - **Performance**: `fps_limit`, `FPS`, `FRAMETIME`, `FRAMETIME_MIN`, `FRAMETIME_MAX`, `FRAMETIMES` graph, `APP_*` / `HUD_*` / `REFRESH_*` frame stats, `FRAME_COUNT`, `HDR`, `ANTI_LAG`.
  - **Metrics**: `[GPU, 0, *]` (`NAME`, `LOAD`, `TEMP`, `JUNCTION_TEMP`, `CORE_CLOCK`, `POWER`, `POWER_LIMIT`, `VOLTAGE`, `FAN_SPEED`, `VRAM_USED`, `VRAM_TOTAL`, `GTT_USED`, `VRAM_CLOCK`, `VRAM_TEMP`, `PROCESS_LOAD`, `PROCESS_VRAM_USED`), `[CPU, *]` (`LOAD`, `MAX_LOAD`, `FREQ`, `TEMP`, `POWER`, `UNCORE_POWER`, per-core `[CPU, N, LOAD/FREQ]`), `[RAM, *]` (`USED`, `TOTAL`, `SWAP_USED`, `TEMP`), `cpu_sensor` hwmon string.
  - **Extras**: `ENGINE_NAME`, `VULKAN_DRIVER`, `RESOLUTION`, `OS_NAME`, `KERNEL`, `DESKTOP_SESSION`, `ARCH`, `CLIENT_EXE`, `CPU_NAME`, `CPU_GOVERNOR`, `POWER_PROFILE`, `WINE_VERSION`, `WINESYNC`, `GAMEMODE`, `VKBASALT`, `MEDIA_TITLE`/`ARTIST`/`ALBUM`, `remember_focus`, `no_display`, `blacklist` editor, and custom `exec` command cell.
  - **YAML**: Read-only or editable `TMemo` showing `~/.config/MangoHud/MangoHud.yml`, `Custom YAML` toggle, `Apply YAML`, `Reset to Default`, and `Open in External Editor`.

### 5. Runtime, Preview, `bgmod.lpr`, and Global Enable Integration
- **Preview (`overlayunit.pas`)**:
  - `GetMangoHudLaunchEnv` checks `FMangoHudEngine`:
    - Disabled: `MANGOHUD=0 DISABLE_MANGOHUD=1 DISABLE_MANGOHUD_NEXT=1 `
    - Enabled + `mheClassic`: `GetMangoHudConfigEnvPrefix + 'MANGOHUD=1 DISABLE_MANGOHUD_NEXT=1 '`
    - Enabled + `mheNext`: `'MANGOHUD_NEXT=1 DISABLE_MANGOHUD=1 '`
  - When `mheNext` is active and a preview cube is already running, saving `MangoHud.yml` relies on `mangohud-next` server's automatic file-watch hot-reload without restarting the cube. Switching the engine pill while a preview cube is running terminates and relaunches the cube with the new engine env.
- **`bgmod.lpr` & `overlay_config.pas`**:
  - Write `GOVERLAY_MANGOHUD_BACKEND=classic|next` into `[Config]` of `bgmod.conf` (default `classic` when absent for full backward compatibility).
  - In `bgmod.lpr`, when `GOVERLAY_MANGOHUD=1` and `GOVERLAY_MANGOHUD_BACKEND=next`: export `MANGOHUD_NEXT=1` and `DISABLE_MANGOHUD=1` (omitting `MANGOHUD=1` and `MANGOHUD_CONFIGFILE`), and append `libMangoHud-next.so` to `LD_PRELOAD` (mirroring `bin/mangohud.in`, skipping executables in `DISABLE_LD_PRELOAD` such as `cs2.sh`, `RiseOfTheTombRaider.sh`) so OpenGL games also load `mangohud-next`.
- **Global Enable (`overlayunit.pas`, `sidebar_nav.pas`)**:
  - `/etc/environment` management writes `MANGOHUD_NEXT=1` (and strips `MANGOHUD=1`) in `Next` mode, or `MANGOHUD=1` (and strips `MANGOHUD_NEXT=1`) in `Classic` mode.

### 6. Dependency Detection (`constants.pas`, `goverlay_system.pas`)
- **Decision**: Add `DEP_MANGOHUD_NEXT = 'mangohud-next'` and `DEP_MANGOHUD_NEXT_RUNTIME = 'MangoHud Next runtime'`. Native check verifies `IsCommandAvailable('mangohud-next')` or `MangoHud-next.*.json` in standard Vulkan implicit layer dirs; Flatpak check looks for `libMangoHud-next.so` / `MangoHud-next.x86_64.json` in extension/user layer paths. `UpdateToolMissingDependencyBanners` evaluates only the active engine's dependency when on the MangoHud section.

## Risks / Trade-offs

- **Header width crowding at minimum window width (`1045px`)** → Keep `TMangoHudEnginePill` compact (`~136px`) and adjust `Reposition` so both pills sit cleanly at top-right; revisit dedicated module header bar in a future release if translations still crowd `PasPlot` / `YAML`.
- **Upstream `mangohud-next` is under active development** (YAML keys or metric names may evolve) → Strategy A + opt-in `Custom YAML` mode lets users immediately use any new upstream YAML feature without waiting for a Goverlay release.
- **No per-game `MangoHud.yml` in upstream `mangohud-next`** → Lock `TGameProfilePill` to Global on MangoHud tabs while `Next` is active with an explicit tooltip, avoiding silent user confusion; ready to unlock once upstream adds `MANGOHUD_CONFIGFILE` equivalent.
- **OpenGL `LD_PRELOAD` path differences across distros** → Use bare `libMangoHud-next.so` (matching `bin/mangohud.in`'s multi-arch dynamic linker behavior) unless an explicit path is required, and honor the `DISABLE_LD_PRELOAD` exclusion list.

## Migration Plan

- Existing users upgrading to Goverlay 2.2 without `mangohud-next` installed auto-detect `Classic` on first launch and experience zero changes to their `MangoHud.conf` or per-game profiles.
- Users with `mangohud-next` installed auto-detect `Next`, generate an initial `MangoHud.yml` only upon explicit save/preset action (never clobbering an existing `MangoHud.yml` silently on startup—if `MangoHud.yml` already exists and `mangohud-next.conf` does not, initialize `CustomYaml=1` or prompt/preserve on first load), and can switch back to `Classic` in 1 click at any time.
