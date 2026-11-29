# Design

## Context

`bgmod` acts as a supervisor around the launched game (`fpFork` → `execvpe` → `fpWaitPid` in `bgmod.lpr`). Today:
- Environment variables (`[Env]` / `[CustomVariables]`) are exported before `fpFork`, and `game-performance` (read from `[Env]`) is hardcoded at `ArgsStrings[0]`.
- Launch arguments (`[Args]` / `[CustomArguments]`) are split via quote-aware `SplitCommandLineArgs` and injected after the game executable (`FindGameArgInsertPos`).
- In `tweaks_md3.pas`, the Tweaks module already separates environment variables (`EnvVars` sub-tab) from launch arguments (`Arguments` sub-tab on `launchArgsTabSheet` / `FArgsPaintBox`), backed by `FTweaksGrid` and `SaveTweaksConfig` / `LoadTweaksFromFGMod`.

This design extends both `bgmod.lpr` and `tweaks_md3.pas`/`overlayunit.pas` to support ordered prefix wrappers (#465) and one-shot pre/post-launch command hooks (#464) using a shared configuration and UI pattern.

## Goals / Non-Goals

**Goals:**
- Support ordered, toggleable wrapper commands (`[Wrappers]` / `[CustomWrappers]`) and pre/post-launch hooks (`[PreLaunch]` / `[CustomPreLaunch]`, `[PostLaunch]` / `[CustomPostLaunch]`) in `bgmod.conf`.
- Preserve entry ordering and safely handle embedded `=` characters inside command arguments (e.g., `systemd-inhibit --what=idle:sleep=1`).
- Keep `bgmod` resilient when a wrapper binary is missing or a pre/post hook fails or hangs.
- Evolve `launchArgsTabSheet` into a unified 4-card launch-lifecycle view (`Pre-Launch Commands`, `Wrapper Commands`, `Launch Arguments`, `Post-Launch Commands`) with per-card `+` add and `↑`/`↓` reorder actions.

**Non-Goals:**
- Dedicated Gamescope configurator UI or special `--` Gamescope argument builder (issue #263).
- Hiding predefined wrappers when the binary is absent on the host (all predefined entries remain visible, consistent with `PREDEFINED_ARGS` and `TWEAK_ROWS`, with `gamemoderun` dimmed and guarded when `gamemode` is missing).
- Keeping `gamemode` and `game-performance` duplicated in EnvVars Performance (both rows are hidden in `TWEAK_ROWS` and migrated to `Wrapper Commands` on load).

## Decisions

### 1. Option B Config Format with Raw-Section Read/Write
We use `[Wrappers]`, `[CustomWrappers]`, `[PreLaunch]`, `[CustomPreLaunch]`, `[PostLaunch]`, and `[CustomPostLaunch]` with `command=1` / `command=0` entries, matching `[Args]` / `[CustomArguments]`.

However, Free Pascal's `TIniFile` splits keys at the **first** `=`, which would corrupt or collide entries such as `systemd-inhibit --what=idle:sleep=1`.
- **Choice**: Implement raw-section read/write helpers in both `bgmod.lpr` and `tweaks_md3.pas` for these six sections, bypassing `TIniFile.ReadSectionValues`/`WriteString` for them.
- **Parsing rule**: Inspect the trimmed line from the right; if it ends with `=1` or `=0`, strip that 2-character suffix to obtain `(Command, Enabled)`. Otherwise treat the whole line as `(Command, Enabled=True)` for hand-edited configs.
- **Writing rule**: Replace only the target section's body in the `bgmod.conf` line list (preserving all other `[Config]`, `[Env]`, `[Args]`, etc. sections untouched) and emit entries in exact UI/list order.
- **Alternative rejected**: Indexed keys (`0=cmd`) — cleaner for `TIniFile`, but inconsistent with `[Args]` and less readable for manual editing.

### 2. Command Execution Semantics & Lifecycle Order
```text
1. Capture original environment (EnvP / environ before game [Env] & LD_PRELOAD injection)
2. Run enabled [PreLaunch] commands sequentially via /bin/sh -c "<cmd>" (timeout 15s, clean env)
3. Build ArgsStrings:
     [valid enabled Wrappers...] + [game-performance if enabled] + [ParamStr..Exe] + [Args] + [Rest]
4. fpFork → child runs execvpe(Args[0], Args, EnvArgs)
5. Parent waits via fpWaitPid(GamePid, ...) until exit or signal
6. Run enabled [PostLaunch] commands sequentially via /bin/sh -c "<cmd>" (timeout 15s, clean env)
7. Halt with game exit status (or 128 + signal)
```

- **Pre/Post shell execution (`/bin/sh -c`)**: Chosen over direct `execvpe` so user hooks can use shell expansions (`$HOME/...`, `~/...`), pipelines, or chained commands (`&&`).
- **Clean environment for Pre/Post**: Hooks run using `bgmod`'s initial environment rather than the game's `EnvArgs`, preventing game-only `LD_PRELOAD` (e.g., MangoHud, vkBasalt, OptiScaler) or Proton variables from interfering with host utilities like `nvibrant`.
- **Process group & timeout**: Each hook child calls `fpSetPGid(0, 0)` before `fpExecl('/bin/sh', ...)`. The parent polls `fpWaitPid(..., WNOHANG)` up to 15 seconds, redirecting stdout/stderr into `bgmod.log` and logging the exit code. On timeout, `bgmod` signals `-HookPid` with `SIGTERM`, waits briefly, then `SIGKILL` if still alive, and continues without blocking game launch or exit.
- **Wrapper validation**: Before prepending a wrapper to `ArgsStrings`, `bgmod` splits it with `SplitCommandLineArgs` and verifies the first token is executable (`fpAccess(..., X_OK) = 0` when containing `/`, or `FileSearch(Token, GetEnvironmentVariable('PATH')) <> ''`). Missing wrappers log a warning and are skipped so the game still launches.
- **`IsKnownWrapper` updates**: Add `kde-inhibit`, `systemd-inhibit`, `obs-gamecapture`, `strangle`, and `game-performance` to `IsKnownWrapper` in `bgmod.lpr` and `bgmod-uninstaller.lpr` so launcher-resolution heuristics ignore them if also passed on the incoming command line.
- **Independence from `GOverlayTweaks`**: Like `[Args]`, `[Wrappers]`, `[PreLaunch]`, and `[PostLaunch]` apply whenever enabled in the active `bgmod.conf`, independent of `GOverlayTweaks` (whereas `game-performance` keeps its existing `GOverlayTweaks` check).

### 3. Predefined Wrappers and Launch Hooks
Always visible in `Wrapper Commands` (matching `PREDEFINED_ARGS`):
- `gamemoderun` — `Use Feral Gamemode set of optimisations`
- `game-performance` — `[cachyos] Sets CPU governor to performance`
- `kde-inhibit --notifications --colorCorrect --screenSaver` — `[KDE] Inhibit notifications, night color and screensaver`
- `systemd-inhibit --what=idle:sleep` — `[systemd] Prevent system idle and sleep while playing`
- `prime-run` — `[NVIDIA] Offload rendering to discrete NVIDIA GPU (PRIME)`

Always visible in `Pre-Launch Commands` and `Post-Launch Commands`:
- Pre-Launch: `nvibrant 0 360` — `[NVIDIA] Increase Digital Vibrance`
- Post-Launch: `nvibrant 0 0` — `[NVIDIA] Reset Digital Vibrance`

Legacy `[Config] gamemode=1` and `[Env] game-performance` entries are automatically migrated into `Wrapper Commands` on load (clearing the hidden legacy checkboxes so subsequent saves persist cleanly in `[Wrappers]`), and `bgmod.lpr` deduplicates `game-performance` if already present in `ActiveWrapperTokens`.

### 4. UI Evolution on `launchArgsTabSheet` (`tweaks_md3.pas`)
- Rename `launchArgsTabSheet.Caption` from `'Arguments'` to `'Launch options'`.
- Add categories `TWEAK_CAT_PRELAUNCH`, `TWEAK_CAT_WRAPPERS`, `TWEAK_CAT_POSTLAUNCH` alongside `TWEAK_CAT_ARGS` in `FTweaksGrid`.
- Render 4 cards in execution order inside `FArgsPaintBox`:
  1. `Pre-Launch Commands` (ordered 1-column list, inline `+` in card header, `↑`/`↓` reorder, `×` on local/global custom entries)
  2. `Wrapper Commands` (ordered 1-column list, predefined entries + custom entries, inline `+` in card header, `↑`/`↓` reorder, `×` on custom entries)
  3. `Launch Arguments` (existing predefined + custom launch arguments, inline `+` in card header; global/local badges & deletion guard preserved)
  4. `Post-Launch Commands` (ordered 1-column list, inline `+` in card header, `↑`/`↓` reorder, `×` on local/global custom entries)
- Keep the contextual Info Chip banner communicating Global catalog persistence vs Per-Game inheritance, and allow the floating `+ Add` button (when on the Arguments/Launch sub-tab) to stay compatible or route to Launch Arguments if invoked directly, while each card's inline `+` targets that specific card directly.
- Reordering `↑` / `↓` swaps adjacent rows of the same category in `FTweaksGrid`, invalidates `FArgsPaintBox`, and calls `TriggerAutoSave`.

## Risks / Trade-offs

- **[Risk] `TIniFile` overwriting raw sections during `SaveTweaksConfig`:** `SaveTweaksConfig` uses `TIniFile` for `[Env]` and `[Args]`, then releases `Ini.Free` before post-processing.
  → **Mitigation:** Perform all raw-section writes for `[Wrappers]`, `[CustomWrappers]`, `[PreLaunch]`, `[CustomPreLaunch]`, `[PostLaunch]`, and `[CustomPostLaunch]` *after* `Ini.Free` (alongside the existing `game-performance` post-processing step), and never call `Ini.WriteString`/`EraseSection` on those six sections.
- **[Risk] Flatpak Steam sandbox blocking host binaries in `bgmod`:** Commands configured on the host (e.g., `kde-inhibit`) may not exist inside Flatpak Steam's container `PATH`.
  → **Mitigation:** Skipping missing wrapper binaries with a clear warning in `bgmod.log` prevents hard launch failures, and documenting sandbox execution context in UI hints/logs makes diagnosis obvious.
- **[Risk] Hanging pre-launch or post-launch command:** A blocking command like `sleep` or an interactive prompt could freeze game startup or Steam teardown.
  → **Mitigation:** `/bin/sh -c ... </dev/null` with `fpSetPGid` and a 15-second timeout guarantees non-interactive termination and bounded wait time.
