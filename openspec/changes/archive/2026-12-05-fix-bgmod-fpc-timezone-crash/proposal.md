# Proposal

## Why

Issue #501: with Goverlay 2.0.0, games launched through `bgmod` abort immediately on some
Steam/Linux setups with `Runtime error 216` (SIGSEGV) or `Runtime error 203` (out of memory),
producing no Goverlay log and leaving the game directory untouched.

Root cause (verified against the exact release binary): Free Pascal 3.2.2's `Unix` unit parses
the system timezone file during **unit initialization**, before `bgmod`'s `begin` block, in
`UNIX_$$_GETLOCALTIMEZONE`. The parser does not validate the `TZif` magic, does not bound-check
the `isdst` byte it reads from the file, and writes it as an index into the two-entry `TZNAME`
array. Under Steam, `pressure-vessel` rewrites the timezone environment (`TZDIR`, generated
`/etc/timezone`, `/usr/share/zoneinfo/localtime`); on an affected host that resolution yields a
file FPC cannot parse, so the out-of-bounds write faults (216) or the corrupted adjacent globals
lead to a later allocation failure (203). Because it happens during unit initialization, the
top-level exception handler and `/tmp/bgmod.log` breadcrumbs added in `85488d6` cannot run, and
`-gl` line info does not help. The failure is nondeterministic per launch, so the RC1-works / RC2-fails
comparison in the issue is not a real regression.

## What Changes

- **Add a pre-RTL timezone guard unit** compiled into `bgmod`, `bgmod-uninstaller`, and
  `bgmod-splash`, listed before any unit that pulls in `SysUtils`/`Unix`, so it runs before
  `Unix.InitLocalTime`.
- The guard **resolves and validates** the effective timezone source (`TZ`, `TZDIR`,
  `/etc/timezone`, `/etc/localtime`): accepts it only when it is a well-formed `TZif` file
  (magic, sane counts, `isdst` in `{0,1}`), and otherwise points the process at a known-good
  fallback (system `UTC` zone file, then an embedded minimal `UTC` `TZif` written to a temp path).
  No new packaged or per-game data file is introduced.
- The guard records its decision (source path, accepted/fallback) to `/tmp/bgmod.log` before
  main, so a sanitized startup is still diagnosable.
- `bgmod` **restores the original `TZ`/`TZDIR`** in the environment it passes to the game, so the
  guard never changes the game's timezone.
- No behavior change for users whose timezone file FPC already parses correctly: local time in
  logs is preserved by pointing at the validated real file when it is safe.

## Capabilities

### New Capabilities
- `bgmod-timezone-safety`: bgmod-family wrappers must start regardless of the host/Steam-runtime
  timezone file, validate the timezone source before the FPC RTL parses it, fall back safely, and
  keep the game's own timezone environment unchanged.

### Modified Capabilities
- `centralized-tools-logging`: add pre-main (unit-initialization) diagnostics for the timezone
  guard, and state that the existing top-level handler only covers failures raised after main
  starts.

## Impact

- New unit `tzguard.pas` (libc `setenv`/`unsetenv` + `BaseUnix`/`ctypes` only; no `SysUtils`).
- `bgmod.lpr` (uses clause order; restore `TZ`/`TZDIR` in `OrigEnvStrings` before `execvpe`).
- `bgmod-uninstaller.lpr` and `bgmod_splash_src/bgmod_splash.lpr` (same guard).
- `tests/logic` (guard validation cases) and a manual Steam-runtime reproduction procedure.
- No change to the wrapper binary sync lists or AppImage/Flatpak/deb/rpm payloads.
