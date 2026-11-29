# Proposal

## Why

Users running games via `bgmod` currently cannot manage custom wrapper commands (such as `kde-inhibit`, `systemd-inhibit`, `prime-run`, or `obs-gamecapture`, issue #465) or one-shot pre-launch/post-launch commands (such as `nvibrant`, display mode changes, or cleanup scripts, issue #464) inside GOverlay. Today `bgmod` only hard-codes `game-performance` and `gamemoderun`, while `[Args]` appends arguments *after* the game executable—forcing users to duplicate wrappers and shell chains across Steam launch options and leaving non-Steam/Heroic games without per-profile management or reliable post-exit cleanup.

## What Changes

- **Custom and Predefined Wrapper Commands (#465)**:
  - Add `[Wrappers]` and `[CustomWrappers]` sections to `bgmod.conf` (Option B `command=1` / `command=0` format, persisted and parsed via raw-section helpers to preserve order and safely handle `=` inside arguments).
  - Prepend enabled `[Wrappers]` entries in list order before `game-performance` and the game command using quote-aware splitting (`SplitCommandLineArgs`), skipping missing executables with a warning log instead of failing game launch.
  - Update `IsKnownWrapper` in `bgmod` (and `bgmod-uninstaller`) with common wrappers (`kde-inhibit`, `systemd-inhibit`, `obs-gamecapture`, `strangle`, `game-performance`).
  - Provide a curated list of always-visible predefined wrappers (`gamemoderun`, `game-performance`, `kde-inhibit --notifications --colorCorrect --screenSaver`, `systemd-inhibit --what=idle:sleep`, `prime-run`), migrating `#gamemode` and `game-performance` out of the EnvVars Performance card into Wrapper Commands (and omitting `obs-gamecapture` since `OBS_VKCAPTURE=1` is already in EnvVars).
- **Pre-Launch and Post-Launch Hook Commands (#464)**:
  - Add `[PreLaunch]`/`[CustomPreLaunch]` and `[PostLaunch]`/`[CustomPostLaunch]` sections to `bgmod.conf` using the same ordered raw-section `command=1` / `command=0` format, including always-visible predefined NVIDIA Digital Vibrance hooks (`nvibrant 0 360` in Pre-Launch, `nvibrant 0 0` in Post-Launch).
  - Execute enabled `[PreLaunch]` commands sequentially before `fpFork` and enabled `[PostLaunch]` commands sequentially after `fpWaitPid` returns (including crashes and signals).
  - Run hooks via `/bin/sh -c` using the original `bgmod` environment (before game `LD_PRELOAD` / Vulkan layer / `[Env]` injection), isolated in a process group (`fpSetPGid`) with a per-command 15s timeout and `bgmod.log` output/exit-code logging; failures/timeouts do not block game launch.
- **Unified Launch-Lifecycle UI (`tweaks_md3.pas` / `overlayunit.pas`)**:
  - Rename and evolve the existing Tweaks `Arguments` sub-tab (`launchArgsTabSheet`) to **`Launch options`**, hosting all four launch-lifecycle sections in execution order: **Pre-Launch Commands**, **Wrapper Commands**, **Launch Arguments**, and **Post-Launch Commands**.
  - Add inline `+` add buttons per card header, `↑` / `↓` reorder controls for ordered cards (Pre-Launch, Wrappers, Post-Launch), and global-to-game catalog inheritance with `[Global]`/`[Game]` badges and deletion guard.
- **Explicit Non-Goal**:
  - Issue #263 (Gamescope configurator / dedicated Gamescope UI) is explicitly out of scope and will not be implemented.

## Capabilities

### New Capabilities
- `bgmod-launch-wrappers`: Persisting ordered prefix wrapper commands in `bgmod.conf` (`[Wrappers]` / `[CustomWrappers]`), predefined wrapper catalog, executable validation, `IsKnownWrapper` updates, and quote-aware command prefixing before `game-performance` and the game executable in `bgmod`.
- `bgmod-launch-hooks`: Persisting ordered pre-launch and post-launch commands in `bgmod.conf` (`[PreLaunch]` / `[CustomPreLaunch]`, `[PostLaunch]` / `[CustomPostLaunch]`) and executing them sequentially in `bgmod` around `fpFork`/`fpWaitPid` via `/bin/sh -c` with clean host environment, process-group timeout, and log capture.

### Modified Capabilities
- `envvars-tab-card-redesign`: Evolving the Tweaks `Arguments` sub-tab (`launchArgsTabSheet`) to present the four launch-lifecycle cards (Pre-Launch Commands, Wrapper Commands, Launch Arguments, Post-Launch Commands) with per-card inline `+` actions, `↑`/`↓` ordering controls, always-visible predefined wrappers, and global-to-game catalog inheritance.

## Impact

- **`bgmod.lpr` & `bgmod-uninstaller.lpr`**: Raw-section `bgmod.conf` parsing for `[Wrappers]`, `[PreLaunch]`, `[PostLaunch]`; `IsKnownWrapper` additions; executable resolution/skipping for wrappers; `/bin/sh -c` hook runner with `fpSetPGid`, timeout, clean environment capture, and logging; `ArgsStrings` assembly order.
- **`tweaks_md3.pas` & `overlayunit.pas`**: New category constants (`TWEAK_CAT_WRAPPERS`, `TWEAK_CAT_PRELAUNCH`, `TWEAK_CAT_POSTLAUNCH`), predefined wrapper table, raw-section load/save helpers, card rendering for 4 ordered/argument cards in `FArgsPaintBox`, inline `+` header buttons, `↑`/`↓` reorder hitboxes, and per-game inheritance.
- **`tests/`**: Unit/GUI tests covering raw-section persistence with embedded `=`, ordering preservation, wrapper prefixing/skipping, pre/post execution lifecycle, and UI card interactions.
