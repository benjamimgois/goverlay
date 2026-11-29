# Tasks

## 1. Shared Config Parsing & `bgmod` Wrapper/Hook Runtime (`bgmod.lpr`, `bgmod-uninstaller.lpr`)

- [x] 1.1 Implement raw-section `bgmod.conf` line reader (`ReadRawConfigSection`) and trailing `=1`/`=0` parser (`ParseToggleCommandLine`) in `bgmod.lpr` so `[Wrappers]`, `[PreLaunch]`, and `[PostLaunch]` preserve exact entry order and embedded `=` characters (e.g., `systemd-inhibit --what=idle:sleep=1`), and verify compilation with `lazbuild`.
- [x] 1.2 Add `kde-inhibit`, `systemd-inhibit`, `obs-gamecapture`, `strangle`, and `game-performance` to `IsKnownWrapper` in both `bgmod.lpr` and `bgmod-uninstaller.lpr`, and verify existing launcher resolution behavior compiles cleanly.
- [x] 1.3 Capture the original `bgmod` process environment before `[Env]` / `LD_PRELOAD` / layer injection in `bgmod.lpr`, implement `RunLaunchHookCommands` using `/bin/sh -c` with `fpSetPGid(0, 0)`, `</dev/null`, stdout/stderr capture to `bgmod.log`, and a 15-second timeout (`SIGTERM` then `SIGKILL` to `-pid`), and verify non-blocking failure/timeout handling with a test harness or dry-run invocation.
- [x] 1.4 Integrate `[PreLaunch]` sequential execution before `fpFork` and `[PostLaunch]` sequential execution immediately after `fpWaitPid(GamePid, ...)` returns (covering normal exit, crash, and signals) in `bgmod.lpr`, and verify execution order and exit-code preservation via `bgmod.log` inspection.
- [x] 1.5 Implement ordered `[Wrappers]` splitting via `SplitCommandLineArgs`, executable validation (`fpAccess(..., X_OK)` / `FileSearch` in `PATH`) that logs a warning and skips missing binaries, and prepend valid wrapper tokens before `game-performance` and the game command in `ArgsStrings` in `bgmod.lpr`, verifying final `ArgsStrings` order in `bgmod.log`.

## 2. Config Persistence & Predefined Catalog (`tweaks_md3.pas`, `overlayunit.pas`)

- [x] 2.1 Add `TWEAK_CAT_PRELAUNCH`, `TWEAK_CAT_WRAPPERS`, and `TWEAK_CAT_POSTLAUNCH` constants, `TweakCategoryName` mappings, predefined NVIDIA Digital Vibrance hooks (`nvibrant 0 360` / `nvibrant 0 0`), and the always-visible `PREDEFINED_WRAPPERS` table (`gamemoderun`, `game-performance`, `kde-inhibit --notifications --colorCorrect --screenSaver`, `systemd-inhibit --what=idle:sleep`, `prime-run`) while hiding `#gamemode`/`game-performance` in `TWEAK_ROWS`, verifying compilation.
- [x] 2.2 Implement raw-section read and write helpers in `tweaks_md3.pas` for `[Wrappers]`, `[CustomWrappers]`, `[PreLaunch]`, `[CustomPreLaunch]`, `[PostLaunch]`, and `[CustomPostLaunch]`, migrating legacy `[Config] gamemode=1` and `[Env] game-performance` into Wrapper Commands on load, executing writes after `Ini.Free` in `SaveTweaksConfig`, and loading Global/Per-Game catalog inheritance, verifying round-trip save/load with embedded `=` flags.

## 3. Unified Launch-Lifecycle UI (`tweaks_md3.pas`, `overlayunit.pas`)

- [x] 3.1 Rename `launchArgsTabSheet` caption to `Launch options` and update `FArgsPaintBox` layout, paint, hit-testing, and scroll calculations in `tweaks_md3.pas` to render all 4 launch-lifecycle cards in order (`Pre-Launch Commands`, `Wrapper Commands`, `Launch Arguments`, `Post-Launch Commands`) with inline `+` header buttons per card and contextual Info Chip banner.
- [x] 3.2 Implement `↑` / `↓` reorder button rendering and click handling for `Pre-Launch Commands`, `Wrapper Commands`, and `Post-Launch Commands` rows (swapping rows in `FTweaksGrid`, invalidating `FArgsPaintBox`, and triggering `TriggerAutoSave`), plus `×` delete handling for custom/local entries while suppressing `×` on inherited `[Global]` items, and verify visually and functionally in GOverlay.
- [x] 3.3 Wire inline `+` dialog prompts per card (accepting arbitrary non-empty wrapper/hook command strings, keeping `-`/`+` validation for Launch Arguments and floating `+ Add` fallback), and verify adding entries in both Global and Per-Game profiles.

## 4. Automated Tests & End-to-End Verification

- [x] 4.1 Add unit/integration tests in `tests/` covering raw-section parsing/writing with embedded `=` and ordering, wrapper executable skip behavior, `ArgsStrings` order before `game-performance`, and pre/post-launch hook execution around game exit/crash, and verify all tests pass.
- [x] 4.2 Add GUI/persistence test cases in `tests/gui/gui_test_cases.pas` verifying the 4 cards on `launchArgsTabSheet`, inline `+` addition, `↑`/`↓` reordering persistence in `bgmod.conf`, and `[Global]` catalog inheritance/deletion guard, and run the full build and test suite to confirm zero regressions.
