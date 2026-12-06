# Tasks

## 1. Timezone guard unit

- [x] 1.1 Create `tzguard.pas` with `uses BaseUnix, ctypes` only (libc `setenv`, `unsetenv`, `open`, `read`, `close`, `readlink`, `stat`, `write`), an `initialization` section, and unit globals holding the original `TZ`/`TZDIR` presence and value. Verify: `fpc -O3 tzguard.pas` compiles and `grep -i sysutils tzguard.pas` returns nothing.
- [x] 1.2 Implement the source resolver (TZ with leading `:`, absolute vs `TZDIR`-relative, `/etc/timezone` first line, `/etc/localtime` symlink target) returning a single absolute candidate path plus its origin. Verify: unit test feeds each origin and asserts the chosen path.
- [x] 1.3 Implement the bounded `TZif` validator: 44-byte header, `TZif` magic, counts bounded by actual file size, and every v1 `isdst` byte equal to `0` or `1`; returns accepted/rejected with a reason. Verify: unit test covers valid v1/v2 files and the fixtures from 3.1.
- [x] 1.4 Implement the fallback chain (system `UTC` files → embedded 51-byte minimal `UTC` `TZif` written to `$TMPDIR/goverlay-utc.tzif` → `TZ=:/nonexistent/goverlay-timezone`) and set `TZ` to the chosen absolute path with `setenv`. Verify: unit test with all system UTC paths stubbed missing still yields a path whose validator passes, and with the embedded write failing yields the nonexistent path.
- [x] 1.5 Emit the pre-main diagnostic line (source path, accepted/rejected, reason, fallback) to `/tmp/bgmod.log` / `/tmp/bgmod-uninstaller.log` using libc `open`/`write` and a hand-built timestamp. Verify: running a guarded probe with a corrupt `TZ` leaves a line in `/tmp/bgmod.log` containing the rejected path and reason.

## 2. Wire the guard into the wrappers

- [x] 2.1 Add `tzguard` as the first entry of the `uses` clause in `bgmod.lpr`, `bgmod-uninstaller.lpr` and `bgmod_splash_src/bgmod_splash.lpr` (before `Classes`/`SysUtils`/`Interfaces`). Verify: `make bgmod bgmod-uninstaller` succeeds and a debug print or test asserts the unit initializes first (e.g. temporary marker line in `/tmp/bgmod.log` appears before any other line).
- [x] 2.2 In `bgmod.lpr`, restore the original `TZ`/`TZDIR` in `OrigEnvStrings` (around line 5199) before the game is forked, removing entries that were originally unset. Verify: launching a probe game with `TZ`/`TZDIR` set in the parent shows the original values in the child's `/proc/self/environ` and no GOverlay-injected value.
- [x] 2.3 Confirm the self-update re-exec path keeps the guard effective (the guard runs again after `execv`). Verify: exercise the self-update branch with a rebuilt master and confirm the second process still logs the accepted/fallback timezone decision and starts normally.

## 3. Automated tests

- [x] 3.1 Add `TZif` fixtures under the logic test data: valid Europe/Moscow-style file, valid `UTC`, bad magic text file, truncated v1 block, and `isdst` values `2` and `200`. Verify: fixtures are committed and referenced by the validator tests.
- [x] 3.2 Add logic test cases for resolver, validator and fallback selection to `tests/logic/logic_test_cases.pas`. Verify: `make test` (or the documented logic test command) passes.
- [x] 3.3 Add a regression test that starts a minimal guarded Pascal probe with `TZ` pointing at each bad fixture and asserts exit code `0`, plus the same probe without the guard asserting the FPC runtime error. Verify: test fails if `tzguard` is removed from the probe's `uses`.

## 4. Integration verification and docs

- [x] 4.1 Reproduce inside the Steam Linux Runtime (`~/.local/share/Steam/steamrt64/pv-runtime/steam-runtime-steamrt/run -- ...`) with `TZ`/`TZDIR` pointed at a bad fixture and confirm the guarded `bgmod` starts and logs the fallback. Verify: command output shows a bgmod startup log line and exit code `0`.
- [x] 4.2 Confirm the normal case is unchanged: with the host zone (`Europe/Moscow` and one `America/*` zone) the guard accepts the source and log timestamps show local time. Verify: timestamp in `bgmod.log` matches `date` for the same zone.
- [x] 4.3 Document the guard, its fallback chain and the `TZ`/`TZDIR` restore behavior in `bgmod`'s README (`data/bgmod/README.md`). Verify: section exists and matches the implemented fallback order.

## Workflow follow-up

- Validate with `openspec validate fix-bgmod-fpc-timezone-crash --strict`.
- After implementation, archive the change and sync the `bgmod-timezone-safety` capability and the `centralized-tools-logging` delta into `openspec/specs/`.
